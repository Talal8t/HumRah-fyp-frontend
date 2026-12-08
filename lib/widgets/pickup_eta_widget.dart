import 'dart:async';

import 'package:flutter/material.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/pickup_eta_service.dart';

import 'package:fyp/theme/app_colors.dart';

class PickupEtaWidget extends StatefulWidget {
  final int rideId;
  final int? bookingId;
  final bool driverMode;
  final bool enabled;

  const PickupEtaWidget({
    super.key,
    required this.rideId,
    this.bookingId,
    this.driverMode = false,
    this.enabled = true,
  });

  @override
  State<PickupEtaWidget> createState() => _PickupEtaWidgetState();
}

class _PickupEtaWidgetState extends State<PickupEtaWidget>
    with
        WidgetsBindingObserver,
        AutomaticKeepAliveClientMixin<PickupEtaWidget> {
  // ==========================================
  // COLORS
  // ==========================================

  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const accent = Color(0xFFE86A2A);
  static const softOrange = Color(0xFFFCEDE3);
  static const pageColor = Color(0xFFF6F4F0);

  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final etaService = PickupEtaService(protectedApi: protectedApi);

  // ==========================================
  // STATE
  // ==========================================

  Map<String, dynamic>? data;

  String? errorMessage;
  String? loadedSessionId;

  Timer? timer;
  VoidCallback? unsubscribeRealtime;

  bool isLoading = false;
  bool foreground = true;
  bool refreshQueued = false;
  bool upcomingExpanded = false;
  bool sessionInvalid = false;

  int generation = 0;

  @override
  bool get wantKeepAlive => true;

  // Sirf visible journey par ETA requests send karni hain.
  bool get visible =>
      mounted &&
      foreground &&
      widget.enabled &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  // ==========================================
  // PASSENGER ESTIMATES
  // ==========================================

  List<Map<String, dynamic>> get pendingPassengers {
    final raw = data?['passengers'];

    if (raw is! List) return [];

    return raw.whereType<Map<String, dynamic>>().where((passenger) {
      final pending = passenger['bookingStatus'] == 'Confirmed';

      final permitted =
          widget.driverMode || passenger['bookingId'] == widget.bookingId;

      return pending && permitted;
    }).toList();
  }

  // Backend ke actual nextBookingId se
  // next passenger identify karna.
  Map<String, dynamic>? get nextPassenger {
    final passengers = pendingPassengers;

    if (passengers.isEmpty) return null;

    if (!widget.driverMode) {
      return passengers.first;
    }

    final nextBookingId = data?['nextBookingId'];

    for (final passenger in passengers) {
      if (passenger['bookingId'] == nextBookingId) {
        return passenger;
      }
    }

    // Next pickup backend ne identify nahi ki
    // to hum apni taraf se assume nahi karenge.
    return null;
  }

  List<Map<String, dynamic>> get otherPassengers {
    final nextId = nextPassenger?['bookingId'];

    return pendingPassengers.where((passenger) {
      return passenger['bookingId'] != nextId;
    }).toList();
  }

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && foreground) {
        startReading();
      }
    });
  }

  // ==========================================
  // AUTOMATIC ETA UPDATES
  // ==========================================

  void startReading() {
    timer?.cancel();
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((_) {
      if (visible) loadEta();
    }, resources: {'PickupEta', 'Lifecycle'});

    if (!mounted || !foreground || !widget.enabled || sessionInvalid) {
      return;
    }

    // Pehli baar foran ETA retrieve karo.
    loadEta(calculate: widget.driverMode);

    // Existing 15 seconds interval preserve karo.
    timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (visible) {
        // Event ki follow-up read se naya ETA event dobara generate nahin karna.
        loadEta();
      }
    });
  }

  void stopReading() {
    timer?.cancel();
    timer = null;

    // Purani running response invalidate karna.
    generation++;

    refreshQueued = false;
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    foreground = state == AppLifecycleState.resumed;

    if (!foreground) {
      stopReading();

      setState(() {
        data = null;
        errorMessage = null;
      });
    } else {
      startReading();
    }
  }

  // ==========================================
  // PARENT WIDGET CHANGES
  // ==========================================

  @override
  void didUpdateWidget(covariant PickupEtaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final journeyChanged =
        oldWidget.rideId != widget.rideId ||
        oldWidget.bookingId != widget.bookingId ||
        oldWidget.driverMode != widget.driverMode;

    if (journeyChanged || oldWidget.enabled != widget.enabled) {
      stopReading();

      data = null;
      errorMessage = null;
      upcomingExpanded = false;

      if (widget.enabled && foreground) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            startReading();
          }
        });
      }
    }
  }

  // ==========================================
  // CLEANUP
  // ==========================================

  @override
  void dispose() {
    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;
    stopReading();

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }

  // ==========================================
  // SESSION VALIDATION
  // ==========================================

  Future<String> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      sessionInvalid = true;

      throw StateError('Session unavailable. Reopen your journey.');
    }

    loadedSessionId = id;

    return id;
  }

  // ==========================================
  // LOAD PICKUP ETA
  // ==========================================

  Future<void> loadEta({bool calculate = false}) async {
    if (!visible) return;

    // Rider ko driver-only calculation allow nahi karni.
    if (calculate && !widget.driverMode) return;

    if (isLoading) {
      refreshQueued = true;
      return;
    }

    isLoading = true;

    final currentGeneration = generation;

    bool validResponse() {
      return mounted &&
          foreground &&
          widget.enabled &&
          ModalRoute.of(context)?.isCurrent == true &&
          currentGeneration == generation;
    }

    try {
      final currentSession = await verifySession();

      if (!validResponse()) return;

      // Pehle backend ki existing ETA state read karo.
      var result = await etaService.getEta(widget.rideId);

      await verifySession();

      if (!validResponse()) return;

      if (result['rideShareId'] != widget.rideId ||
          result['passengers'] is! List) {
        throw StateError('Invalid pickup information.');
      }

      final passengers = result['passengers'] as List;

      final hasPendingPickup = passengers.any((passenger) {
        return passenger is Map && passenger['bookingStatus'] == 'Confirmed';
      });

      // OSRM calculation sirf active driver ride
      // aur fresh GPS ke saath execute karni hai.
      if (calculate &&
          widget.driverMode &&
          result['rideStatus'] == 'InProgress' &&
          result['hasFreshDriverLocation'] == true &&
          hasPendingPickup) {
        await verifySession();

        if (!validResponse()) return;

        result = await etaService.refreshEta(widget.rideId);
      }

      final latestSession = await verifySession();

      if (!validResponse()) return;

      if (latestSession != currentSession ||
          result['rideShareId'] != widget.rideId ||
          result['passengers'] is! List) {
        throw StateError('Invalid pickup information.');
      }

      setState(() {
        // Refresh se pehle existing data clear nahi karna.
        // Is wajah se card baar baar blank nahi hoga.
        data = result;

        errorMessage = null;
      });
    } catch (_) {
      if (!validResponse()) return;

      setState(() {
        // Failed read par purani ETA ko current na dikhana.
        data = null;

        errorMessage = sessionInvalid
            ? 'Please reopen your journey.'
            : 'Pickup estimate temporarily unavailable.';
      });
    } finally {
      isLoading = false;

      if (refreshQueued && mounted && visible) {
        refreshQueued = false;

        loadEta(calculate: widget.driverMode);
      }
    }
  }

  // ==========================================
  // FORMAT TIME
  // ==========================================

  String formatTime(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();

    if (date == null) return 'Unavailable';

    return TimeOfDay.fromDateTime(date).format(context);
  }

  // ==========================================
  // ESTIMATE VALIDATION
  // ==========================================

  bool estimateAvailable(Map<String, dynamic> passenger) {
    final minutes = passenger['driverEtaToPickupMinutes'];

    final distance = passenger['driverDistanceToPickupKm'];

    // Missing time ya distance ko zero assume nahi karna.
    return data?['hasFreshDriverLocation'] == true &&
        passenger['isEstimateAvailable'] == true &&
        passenger['bookingStatus'] == 'Confirmed' &&
        minutes is num &&
        minutes.isFinite &&
        minutes >= 0 &&
        distance is num &&
        distance.isFinite &&
        distance >= 0;
  }

  // ==========================================
  // REUSABLE DETAIL ROW
  // ==========================================

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CARD HEADER
  // ==========================================

  Widget buildHeader() {
    final title = !widget.driverMode
        ? 'Estimated pickup'
        : nextPassenger != null
        ? 'Next pickup'
        : 'Pickup estimates';

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: softOrange,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            widget.driverMode ? Icons.location_on_outlined : Icons.access_time,
            color: accent,
            size: 22,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // METRIC
  // ==========================================

  Widget metric(String value, String label, {Color color = ink}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: muted, fontSize: 12)),
        ],
      ),
    );
  }

  // ==========================================
  // UNAVAILABLE ESTIMATE
  // ==========================================

  Widget buildUnavailable(Map<String, dynamic> passenger) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data?['rideStatus'] == 'Scheduled'
              ? (widget.driverMode
                    ? 'Pickup estimates become available after you start the ride.'
                    : 'Waiting for your driver to start the ride.')
              : data?['hasFreshDriverLocation'] == false
              ? (widget.driverMode
                    ? 'Share your live location and wait for a fresh GPS update.'
                    : 'Waiting for a fresh driver location.')
              : 'Road pickup estimate is not available yet.',
          style: const TextStyle(color: muted, fontSize: 13),
        ),
        if (passenger['scheduledPickupAt'] != null) ...[
          const SizedBox(height: 8),
          detailRow(
            'Scheduled pickup',
            formatTime(passenger['scheduledPickupAt']),
          ),
        ],
      ],
    );
  }

  // ==========================================
  // MAIN PASSENGER ESTIMATE
  // ==========================================

  Widget buildPassengerEstimate(Map<String, dynamic> passenger) {
    if (!estimateAvailable(passenger)) {
      return buildUnavailable(passenger);
    }

    final minutes = passenger['driverEtaToPickupMinutes'] as num;

    final distance = passenger['driverDistanceToPickupKm'] as num;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            metric('${minutes.ceil()} min', 'Estimated arrival', color: accent),
            const SizedBox(width: 12),
            metric('${distance.toStringAsFixed(1)} km', 'Road distance'),
          ],
        ),
        const Divider(height: 20),
        detailRow(
          'Expected arrival',
          formatTime(passenger['driverEstimatedArrivalAt']),
        ),
        if (passenger['scheduledPickupAt'] != null)
          detailRow(
            'Scheduled pickup',
            formatTime(passenger['scheduledPickupAt']),
          ),
      ],
    );
  }

  // ==========================================
  // UPCOMING PICKUPS
  // ==========================================

  Widget buildUpcomingPickups() {
    final passengers = otherPassengers;

    if (!widget.driverMode || passengers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),

        // Local bool use kiya hai.
        // PageStorage casting issue avoid karna.
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            setState(() {
              upcomingExpanded = !upcomingExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Other pending pickups '
                    '(${passengers.length})',
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  upcomingExpanded ? Icons.expand_less : Icons.expand_more,
                  color: muted,
                ),
              ],
            ),
          ),
        ),

        if (upcomingExpanded)
          for (int i = 0; i < passengers.length; i++)
            buildUpcomingPassenger(passengers[i], i + 1),
      ],
    );
  }

  Widget buildUpcomingPassenger(Map<String, dynamic> passenger, int number) {
    final available = estimateAvailable(passenger);

    final minutes = passenger['driverEtaToPickupMinutes'];

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pageColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pending pickup $number',
            style: const TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          detailRow(
            'Estimated arrival',
            available ? '${(minutes as num).ceil()} min' : 'Unavailable',
          ),
          detailRow(
            'Scheduled pickup',
            formatTime(passenger['scheduledPickupAt']),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN CONTENT
  // ==========================================

  Widget buildContent() {
    if (errorMessage != null) {
      return Text(
        errorMessage!,
        style: const TextStyle(color: muted, fontSize: 13),
      );
    }

    if (data == null) {
      return const Text(
        'Checking pickup information...',
        style: TextStyle(color: muted, fontSize: 13),
      );
    }

    final passenger = nextPassenger;

    if (passenger != null) {
      return buildPassengerEstimate(passenger);
    }

    if (pendingPassengers.isEmpty) {
      return const Text(
        'No pending passenger pickups.',
        style: TextStyle(color: muted, fontSize: 13),
      );
    }

    return const Text(
      'Waiting for the next pickup information.',
      style: TextStyle(color: muted, fontSize: 13),
    );
  }

  // ==========================================
  // MAIN COMPACT ETA CARD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (!widget.enabled || !foreground) {
      return const SizedBox.shrink();
    }

    // Completed ride par live pickup ETA show nahi karni.
    if (data?['rideStatus'] == 'Completed' ||
        data?['rideStatus'] == 'Cancelled') {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildHeader(),

          const SizedBox(height: 14),

          // Waypoint confirmation nahin hoti; sirf pehli ETA loading ka indicator hai.
          if ((data == null && isLoading)) ...[
            const LinearProgressIndicator(color: accent, minHeight: 2),
            const SizedBox(height: 10),
          ],

          buildContent(),

          // Driver ko baqi pending pickups dikhana.
          buildUpcomingPickups(),

          // Waypoints navigation mein backend sambhalta hai; yahan sirf passenger ETA hai.
        ],
      ),
    );
  }
}
