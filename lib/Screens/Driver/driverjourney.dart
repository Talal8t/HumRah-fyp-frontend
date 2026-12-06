import 'dart:async';

import 'package:flutter/material.dart';

import 'package:fyp/Screens/Common/ridechat.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_lifecycle_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

import 'package:fyp/widgets/journey_live_map.dart';
import 'package:fyp/widgets/live_tracking_widget.dart';
import 'package:fyp/widgets/pickup_eta_widget.dart';
import 'package:fyp/widgets/driver_financial_summary_widget.dart';

class DriverJourneyScreen extends StatefulWidget {
  final int rideId;
  final RideLifecycleService? lifecycle;
  final DriverRideService? financialService;

  const DriverJourneyScreen({
    super.key,
    required this.rideId,
    this.lifecycle,
    this.financialService,
  });

  @override
  State<DriverJourneyScreen> createState() => _DriverJourneyScreenState();
}

class _DriverJourneyScreenState extends State<DriverJourneyScreen>
    with WidgetsBindingObserver {
  // ==========================================
  // COLORS
  // ==========================================

  static const pageColor = Color(0xFFF6F4F0);
  static const accent = Color(0xFFE86A2A);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const border = Color(0xFFDED8D0);
  static const tint = Color(0xFFFCEDE3);
  static const green = Color(0xFF278347);

  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final lifecycleService =
      widget.lifecycle ?? RideLifecycleService(protectedApi: protectedApi);

  late final rideService =
      widget.financialService ?? DriverRideService(protectedApi: protectedApi);

  // ==========================================
  // JOURNEY STATE
  // ==========================================

  Map<String, dynamic>? ride;
  Map<String, dynamic>? financialSummary;

  bool isBusy = false;
  bool isFetching = false;
  bool openingChat = false;
  bool foreground = true;
  bool needsSync = true;
  bool refreshQueued = false;
  bool detailsExpanded = false;
  bool historyExpanded = false;
  bool sessionInvalid = false;

  String? errorMessage;
  String? connectionWarning;
  String? loadedSessionId;

  Timer? refreshTimer;
  Timer? eventTimer;

  VoidCallback? unsubscribeRealtime;

  DateTime? lastRefresh;

  int generation = 0;

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  String get rideStatus => ride?['rideStatus']?.toString() ?? '';

  bool get activeRide => rideStatus == 'InProgress';

  bool get completedRide => rideStatus == 'Completed';

  bool get cancelledRide => rideStatus == 'Cancelled';

  bool get visible =>
      mounted &&
      foreground &&
      !openingChat &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  bool get actionsDisabled =>
      isBusy ||
      needsSync ||
      openingChat ||
      !foreground ||
      sessionInvalid ||
      ride == null ||
      errorMessage != null;

  bool get childWidgetsEnabled =>
      !isBusy && !needsSync && foreground && !openingChat && !sessionInvalid;

  // ==========================================
  // PASSENGERS
  // ==========================================

  List<Map<String, dynamic>> get passengers {
    final raw = ride?['passengers'];

    if (raw is! List) return [];

    return raw.whereType<Map<String, dynamic>>().toList();
  }

  List<Map<String, dynamic>> get activePassengers {
    return passengers.where((passenger) {
      return [
        'Confirmed',
        'Arrived',
        'PickedUp',
      ].contains(passenger['bookingStatus']);
    }).toList();
  }

  List<Map<String, dynamic>> get historicalPassengers {
    return passengers.where((passenger) {
      return ![
        'Confirmed',
        'Arrived',
        'PickedUp',
      ].contains(passenger['bookingStatus']);
    }).toList();
  }

  List<Map<String, dynamic>> get completedPassengers {
    return passengers.where((passenger) {
      return passenger['bookingStatus'] == 'Completed';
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
      if (!mounted || !foreground) return;

      startAutomaticUpdates();
      loadRide();
    });
  }

  // ==========================================
  // AUTOMATIC UPDATES
  // ==========================================

  void startAutomaticUpdates() {
    if (!mounted || !foreground || sessionInvalid) {
      return;
    }

    refreshTimer?.cancel();

    // Shared SignalR connection se updates receive karo.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'Lifecycle'},
    );

    // SignalR fail ho to REST polling available rahegi.
    refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (visible && !isBusy) {
        loadRide();
      }
    });
  }

  void scheduleRefresh() {
    if (!visible || isBusy) return;
    // Event ko busy GET ke darmiyan khona nahin; sirf aik follow-up read queue karo.
    refreshQueued = true;
    if (eventTimer != null) return;
    eventTimer = Timer(const Duration(milliseconds: 350), () {
      eventTimer = null;
      if (!visible || isBusy || isFetching || !refreshQueued) return;
      refreshQueued = false;
      loadRide();
    });
  }

  void stopAutomaticUpdates() {
    refreshTimer?.cancel();
    refreshTimer = null;

    eventTimer?.cancel();
    eventTimer = null;

    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;

    refreshQueued = false;
  }

  // ==========================================
  // APP LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    final resumed = state == AppLifecycleState.resumed;

    if (foreground == resumed) return;

    foreground = resumed;

    // Purani asynchronous response invalidate karo.
    generation++;

    setState(() {
      needsSync = true;
      financialSummary = null;
    });

    if (foreground) {
      startAutomaticUpdates();
      loadRide();
    } else {
      stopAutomaticUpdates();
    }
  }

  @override
  void didUpdateWidget(covariant DriverJourneyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rideId != widget.rideId) {
      generation++;
      ride = null;
      financialSummary = null;
      needsSync = true;
      errorMessage = null;
      connectionWarning = null;
      refreshQueued = isFetching;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) loadRide();
      });
    }
  }

  @override
  void dispose() {
    generation++;

    stopAutomaticUpdates();

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }

  // ==========================================
  // VERIFY SESSION
  // ==========================================

  Future<String> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      clearSessionData();

      throw StateError('Session unavailable. Reopen your journey.');
    }

    loadedSessionId = id;

    return id;
  }

  // ==========================================
  // LOAD ACTUAL JOURNEY STATE
  // ==========================================

  void clearSessionData() {
    if (!mounted) return;
    generation++;
    stopAutomaticUpdates();
    setState(() {
      sessionInvalid = true;
      ride = null;
      financialSummary = null;
      needsSync = true;
      connectionWarning = null;
      errorMessage = 'Journey access unavailable. Please reopen your journey.';
    });
  }

  Future<void> loadRide() async {
    if (!visible || isBusy) return;

    if (isFetching) {
      if (needsSync) {
        refreshQueued = true;
      }

      return;
    }

    isFetching = true;
    lastRefresh = DateTime.now();

    final currentGeneration = generation;
    final requestedRideId = widget.rideId;

    bool validResponse() {
      return mounted &&
          foreground &&
          !openingChat &&
          !isBusy &&
          currentGeneration == generation &&
          requestedRideId == widget.rideId &&
          ModalRoute.of(context)?.isCurrent == true;
    }

    try {
      final sessionId = await verifySession();

      if (!validResponse()) return;

      // Backend se actual ride state retrieve karo.
      final result = await lifecycleService.getRideState(widget.rideId);

      final latestSessionId = await verifySession();

      if (!validResponse()) return;

      if (result['rideShareId'] != widget.rideId ||
          result['passengers'] is! List ||
          latestSessionId != sessionId) {
        throw StateError('Invalid journey response.');
      }

      setState(() {
        if (ride?['rowVersion'] != result['rowVersion'] ||
            ride?['rideStatus'] != result['rideStatus']) {
          financialSummary = null;
        }
        ride = result;
        needsSync = false;
        errorMessage = null;
        connectionWarning = null;
      });

      // Existing lifecycle refresh ke saath financial summary lo.
      Map<String, dynamic>? finances = financialSummary;
      try {
        finances = await rideService.getFinancialSummary(
          widget.rideId,
          rideState: result,
        );
      } catch (_) {
        // Financial error se map aur lifecycle actions disable nahi karne.
      }
      await verifySession();
      if (!validResponse()) return;
      setState(() => financialSummary = finances);
    } catch (error) {
      if (!mounted || currentGeneration != generation) return;
      // Failed request ke baad bhi account change ya logout dobara check karna.
      try {
        await verifySession();
      } catch (_) {}
      if (!mounted || currentGeneration != generation) return;
      if (error is ApiResponseException && error.accessDenied) {
        clearSessionData();
        return;
      }
      if (!validResponse()) return;
      setState(() {
        needsSync = true;
        if (ride == null) {
          errorMessage = 'Journey unavailable. Reconnecting automatically.';
        } else {
          // Same session ka last valid record rakho, magar purani permissions use nahin karni.
          connectionWarning =
              'Connection unavailable. Showing last synchronized journey.';
        }
      });
    } finally {
      isFetching = false;

      if (refreshQueued && mounted && visible && !isBusy) {
        refreshQueued = false;
        loadRide();
      }
    }
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // EXECUTE JOURNEY ACTION
  // ==========================================

  Future<void> performAction(_JourneyAction action) async {
    if (actionsDisabled || !visible) return;

    // Purani GET response ab valid nahi hogi.
    generation++;

    setState(() {
      isBusy = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(action.title),
            content: Text(action.message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Go Back'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Confirm'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true || !visible) {
        return;
      }

      setState(() {
        needsSync = true;
        financialSummary = null;
      });

      await verifySession();

      if (!visible) return;

      // Flutter mein status manually change nahi karna.
      // Actual backend lifecycle action execute karo.
      await action.execute();
    } on StateError catch (e) {
      showMessage(e.message.toString());
    } catch (_) {
      showMessage(
        'Action could not be confirmed. '
        'Checking journey status.',
      );
    } finally {
      isBusy = false;
      if (mounted) {
        setState(() {
          if (sessionInvalid) {
            ride = null;
            financialSummary = null;
            errorMessage = 'Please reopen your journey.';
          }
        });

        if (sessionInvalid) {
          stopAutomaticUpdates();
        } else {
          // Uncertain POST dobara execute nahi karni.
          // Sirf latest backend state read karo.
          await loadRide();
        }
      }
    }
  }

  // ==========================================
  // PASSENGER ACTIONS
  // ==========================================

  List<_JourneyAction> passengerActions(Map<String, dynamic> passenger) {
    final id = passenger['bookingId'];

    if (!activeRide || id is! int || id <= 0) {
      return [];
    }

    // Har action ki permission backend decide karega.
    return [
      if (passenger['canArrive'] == true)
        _JourneyAction(
          'Arrived at Pickup',
          'Confirm that you have reached '
              'the passenger pickup location.',
          () => lifecycleService.arriveAtPickup(widget.rideId, id),
          id,
        ),

      if (passenger['canPickup'] == true)
        _JourneyAction(
          'Confirm Rider Onboard',
          'Confirm that the passenger has '
              'boarded your vehicle.',
          () => lifecycleService.pickupPassenger(widget.rideId, id),
          id,
        ),

      if (passenger['canDropoff'] == true)
        _JourneyAction(
          'Confirm Drop-off',
          'Confirm that the passenger has '
              'reached their drop-off location.',
          () => lifecycleService.dropoffPassenger(widget.rideId, id),
          id,
        ),
    ];
  }

  // ==========================================
  // MAIN JOURNEY ACTION
  // ==========================================

  _JourneyAction? get primaryAction {
    // Scheduled ride start karna
    if (rideStatus == 'Scheduled' && ride?['canStart'] == true) {
      return _JourneyAction(
        'Start Ride',
        'Confirm that you are ready to start your ride.',
        () => lifecycleService.startRide(widget.rideId),
      );
    }

    // Sirf active journey ke actions show karna
    if (!activeRide) return null;

    // Driver waypoints sirf route guidance hain; passenger actions ko nahin rokte.

    // ==========================================
    // PASSENGER ACTIONS
    // ==========================================

    final actions = activePassengers.expand(passengerActions).toList();

    // Sirf aik permitted action footer mein show karo
    if (actions.length == 1 && ride?['canComplete'] != true) {
      return actions.first;
    }

    // ==========================================
    // COMPLETE RIDE
    // ==========================================

    // Journey finish karne ki ijazat sirf backend deta hai, waypoint status nahin.
    if (ride?['canComplete'] == true) {
      return _JourneyAction(
        'Complete Ride',
        'Confirm that your entire journey is finished.',
        () => lifecycleService.completeRide(widget.rideId),
      );
    }

    return null;
  }

  // ==========================================
  // MARK NO SHOW
  // ==========================================

  Future<void> markNoShow(int bookingId) async {
    await performAction(
      _JourneyAction(
        'Mark No Show',
        'Confirm that the passenger did not arrive '
            'after the permitted waiting time.',
        () => lifecycleService.markNoShow(widget.rideId, bookingId),
        bookingId,
      ),
    );
  }

  // ==========================================
  // SAFE DISPLAY VALUES
  // ==========================================

  String valueText(dynamic value, [String fallback = 'Not available']) {
    if (value is! String || value.trim().isEmpty) {
      return fallback;
    }

    return value.trim();
  }

  String passengerName(Map<String, dynamic> passenger) {
    return valueText(passenger['riderName'], 'Passenger');
  }

  String formatDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();

    if (date == null) return 'Not available';

    final dateText = MaterialLocalizations.of(context).formatMediumDate(date);

    final timeText = TimeOfDay.fromDateTime(date).format(context);

    return '$dateText, $timeText';
  }

  bool validAmount(dynamic amount) {
    return amount is num && amount.isFinite && amount >= 0;
  }

  String formatAmount(dynamic amount) {
    if (!validAmount(amount)) {
      return 'Pending';
    }

    return 'Rs. ${(amount as num).toStringAsFixed(2)}';
  }

  String assignedSeats(Map<String, dynamic> passenger) {
    final raw = passenger['seatNumbers'];

    if (raw is! List) return 'Not available';

    final seats =
        raw.whereType<int>().where((seat) => seat > 0).toSet().toList()..sort();

    if (seats.isEmpty) {
      return 'No current assignment';
    }

    return seats.length == 1
        ? 'Seat ${seats.first}'
        : 'Seats ${seats.join(", ")}';
  }

  // ==========================================
  // JOURNEY HEADING
  // ==========================================

  String get heading {
    if (completedRide) {
      return 'Journey completed!';
    }

    if (cancelledRide) {
      return 'Ride cancelled';
    }

    if (rideStatus == 'Scheduled') {
      return ride?['canStart'] == true
          ? 'Ready for your journey'
          : 'Your upcoming journey';
    }

    final action = primaryAction;

    switch (action?.title) {
      case 'Arrived at Pickup':
        return 'Heading to pickup';

      case 'Confirm Rider Onboard':
        return 'Waiting for passenger';

      case 'Confirm Drop-off':
        return 'Passenger drop-off';

      case 'Complete Ride':
        return 'Ready to complete ride';
    }

    if (activeRide) {
      return 'Ride in progress';
    }

    return 'Manage journey';
  }

  String get subtitle {
    if (completedRide) {
      return 'Thank you for sharing your journey.';
    }

    if (cancelledRide) {
      return 'This journey is no longer active.';
    }

    if (rideStatus == 'Scheduled') {
      return ride?['canStart'] == true
          ? 'Start when you are ready.'
          : 'Waiting until your ride can start.';
    }

    switch (primaryAction?.title) {
      case 'Arrived at Pickup':
        return 'Confirm when you reach the pickup location.';

      case 'Confirm Rider Onboard':
        return 'Confirm boarding when your passenger arrives.';

      case 'Confirm Drop-off':
        return 'Confirm when your passenger reaches the destination.';

      case 'Complete Ride':
        return 'Complete your journey when you are ready.';
    }

    return 'Follow your route and manage your passengers.';
  }

  // ==========================================
  // READABLE PASSENGER STATUS
  // ==========================================

  String passengerStatus(dynamic status) {
    switch (status) {
      case 'Confirmed':
        return 'Awaiting pickup';

      case 'Arrived':
        return 'At pickup';

      case 'PickedUp':
        return 'Onboard';

      case 'Completed':
        return 'Dropped off';

      case 'NoShow':
        return 'No show';

      default:
        return status?.toString() ?? 'Unknown';
    }
  }

  // ==========================================
  // OPEN PRIVATE CHAT
  // ==========================================

  Future<void> openChat(Map<String, dynamic> passenger) async {
    final id = passenger['bookingId'];

    if (!visible || actionsDisabled || id is! int || id <= 0) {
      return;
    }

    generation++;

    setState(() {
      openingChat = true;
      financialSummary = null;
    });

    stopAutomaticUpdates();

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RideChatScreen(
            rideId: widget.rideId,
            bookingId: id,
            participantName: passengerName(passenger),
            participantRole: 'Passenger',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          openingChat = false;
          needsSync = true;
        });

        startAutomaticUpdates();
        await loadRide();
      }
    }
  }

  // ==========================================
  // REUSABLE CARD
  // ==========================================

  Widget card(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget title(String text, {double size = 16}) {
    return Text(
      text,
      style: TextStyle(color: ink, fontSize: size, fontWeight: FontWeight.w700),
    );
  }

  Widget label(String text) {
    return Text(
      text,
      style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
    );
  }

  // ==========================================
  // DETAIL ROW
  // ==========================================

  Widget detailRow(String name, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: label(name)),

          const SizedBox(width: 12),

          Expanded(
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
  // LOCATION ROW
  // ==========================================

  Widget locationRow(String name, dynamic location, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: accent, size: 19),

        const SizedBox(width: 9),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label(name),
              const SizedBox(height: 3),
              title(valueText(location), size: 14),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // PASSENGER AVATAR
  // ==========================================

  Widget passengerAvatar(Map<String, dynamic> passenger) {
    final name = passengerName(passenger);

    final initials = name
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) {
          return String.fromCharCode(word.runes.first).toUpperCase();
        })
        .join();

    return CircleAvatar(
      radius: 22,
      backgroundColor: tint,
      foregroundColor: accent,
      child: Text(
        initials,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  // ==========================================
  // BUTTON
  // ==========================================

  Widget actionButton(
    String text,
    VoidCallback? onPressed, {
    bool primary = true,
  }) {
    return SizedBox(
      width: double.infinity,
      child: primary
          ? ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                minimumSize: const Size(0, 44),
                side: const BorderSide(color: border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(text, textAlign: TextAlign.center),
            ),
    );
  }

  // ==========================================
  // COMPACT PASSENGER CARD
  // ==========================================

  Widget buildPassenger(Map<String, dynamic> passenger) {
    final id = passenger['bookingId'];
    final status = passenger['bookingStatus'];
    final actions = passengerActions(passenger);
    final primary = primaryAction;

    final onboard = status == 'PickedUp';
    final finished = status == 'Completed';

    // Drop-off par final fare abhi settle nahi hoti.
    final useFinal = finished && completedRide;
    final amount = useFinal
        ? passenger['finalAmount']
        : passenger['currentAmount'];

    return card([
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          passengerAvatar(passenger),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title(passengerName(passenger), size: 15),

                const SizedBox(height: 3),

                label(assignedSeats(passenger)),

                const SizedBox(height: 3),

                Text(
                  passengerStatus(status),
                  style: TextStyle(
                    color: onboard || finished ? green : accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Booking-scoped private messaging.
          if (id is int && id > 0)
            IconButton(
              tooltip: 'Message Rider',
              onPressed: actionsDisabled ? null : () => openChat(passenger),
              icon: const Icon(
                Icons.chat_bubble_outline,
                color: accent,
                size: 22,
              ),
            ),
        ],
      ),

      const Divider(height: 24),

      // Boarding ke baad drop-off ko priority do.
      if (onboard || finished)
        locationRow(
          'Drop-off',
          passenger['dropoffLocation'],
          Icons.location_on_outlined,
        )
      else ...[
        locationRow(
          'Pickup',
          passenger['pickupLocation'],
          Icons.radio_button_unchecked,
        ),

        const SizedBox(height: 10),

        locationRow(
          'Drop-off',
          passenger['dropoffLocation'],
          Icons.location_on_outlined,
        ),
      ],

      if (status == 'Confirmed')
        detailRow(
          'Scheduled pickup',
          formatDate(passenger['scheduledPickupAt']),
        ),

      const Divider(height: 24),

      Row(
        children: [
          Expanded(
            child: label(
              useFinal ? 'Final contribution' : 'Current contribution',
            ),
          ),

          title(formatAmount(amount), size: 15),
        ],
      ),

      // Footer mein same action ho to duplicate button nahi.
      for (final action in actions)
        if (primary?.bookingId != id || primary?.title != action.title)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: actionButton(
              action.title,
              actionsDisabled ? null : () => performAction(action),
              primary: false,
            ),
          ),

      // No Show secondary action hai.
      if (activeRide &&
          id is int &&
          id > 0 &&
          passenger['canMarkNoShow'] == true)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: actionsDisabled ? null : () => markNoShow(id),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            child: const Text('Mark No Show'),
          ),
        ),
    ]);
  }

  // ==========================================
  // ACTIVE PASSENGERS SECTION
  // ==========================================

  Widget buildPassengers() {
    final records = [...activePassengers];

    final actionBookingId = primaryAction?.bookingId;

    // Sirf actual permitted primary action wale
    // passenger ko list mein pehle show karo.
    if (actionBookingId != null) {
      records.sort((a, b) {
        final aPriority = a['bookingId'] == actionBookingId ? 0 : 1;

        final bPriority = b['bookingId'] == actionBookingId ? 0 : 1;

        return aPriority.compareTo(bPriority);
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: title('Passengers')),
            label('${records.length} active bookings'),
          ],
        ),

        const SizedBox(height: 10),

        if (records.isEmpty) card([label('No active passenger bookings.')]),

        for (final passenger in records)
          Padding(
            key: ValueKey('passenger-${passenger['bookingId']}'),
            padding: const EdgeInsets.only(bottom: 10),
            child: buildPassenger(passenger),
          ),
      ],
    );
  }

  // ==========================================
  // HISTORICAL PASSENGERS
  // ==========================================

  Widget buildHistoricalPassengers() {
    final records = historicalPassengers;

    if (records.isEmpty) {
      return const SizedBox.shrink();
    }

    return card([
      InkWell(
        onTap: () {
          setState(() {
            historyExpanded = !historyExpanded;
          });
        },
        child: Row(
          children: [
            Expanded(
              child: title('Previous passengers (${records.length})', size: 14),
            ),

            Icon(
              historyExpanded ? Icons.expand_less : Icons.expand_more,
              color: muted,
            ),
          ],
        ),
      ),

      if (historyExpanded)
        for (final passenger in records)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: buildPassenger(passenger),
          ),
    ]);
  }

  // ==========================================
  // COLLAPSIBLE JOURNEY DETAILS
  // ==========================================

  Widget buildJourneyDetails() {
    final data = ride!;

    final vehicle = data['vehicle'];

    return card([
      InkWell(
        onTap: () {
          setState(() {
            detailsExpanded = !detailsExpanded;
          });
        },
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: accent, size: 21),

            const SizedBox(width: 10),

            Expanded(child: title('Journey details', size: 15)),

            Icon(
              detailsExpanded ? Icons.expand_less : Icons.expand_more,
              color: muted,
            ),
          ],
        ),
      ),

      if (detailsExpanded) ...[
        const Divider(height: 24),

        locationRow('From', data['origin'], Icons.radio_button_unchecked),

        const SizedBox(height: 10),

        locationRow(
          'Destination',
          data['destination'],
          Icons.location_on_outlined,
        ),

        const Divider(height: 24),

        detailRow('Departure', formatDate(data['departureTime'])),

        if (vehicle is Map) ...[
          detailRow(
            'Vehicle',
            [
              valueText(vehicle['make'], ''),
              valueText(vehicle['model'], ''),
            ].where((part) => part.isNotEmpty).join(' '),
          ),

          detailRow('Color', valueText(vehicle['color'])),

          detailRow('Registration', valueText(vehicle['registrationNumber'])),
        ],

        detailRow(
          'Awaiting pickup',
          '${activePassengers.where((p) => p['bookingStatus'] != 'PickedUp').length}',
        ),

        detailRow(
          'Onboard',
          '${activePassengers.where((p) => p['bookingStatus'] == 'PickedUp').length}',
        ),

        detailRow('Completed bookings', '${completedPassengers.length}'),

        if (data['startedAt'] != null)
          detailRow('Started at', formatDate(data['startedAt'])),

        if (data['completedAt'] != null)
          detailRow('Completed at', formatDate(data['completedAt'])),
      ],
    ]);
  }

  // ==========================================
  // COMPLETED CONTRIBUTION SUMMARY
  // ==========================================

  Widget buildFinancialSummary() {
    return DriverFinancialSummaryWidget(
      summary: foreground && !needsSync && !openingChat && !sessionInvalid
          ? financialSummary
          : null,
    );
  }

  Widget buildCompletedSummary() {
    final data = ride!;

    return Column(
      children: [
        const SizedBox(height: 12),

        Container(
          width: 70,
          height: 70,
          decoration: const BoxDecoration(
            color: Color(0xFFE4F3E8),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_outline, color: green, size: 44),
        ),

        const SizedBox(height: 16),

        title('Ride completed successfully', size: 20),

        const SizedBox(height: 18),

        card([
          title('Journey summary'),

          const SizedBox(height: 12),

          locationRow('From', data['origin'], Icons.radio_button_unchecked),

          const SizedBox(height: 12),

          locationRow(
            'Destination',
            data['destination'],
            Icons.location_on_outlined,
          ),

          const Divider(height: 24),

          detailRow('Completed bookings', '${completedPassengers.length}'),

          detailRow('Completed at', formatDate(data['completedAt'])),
        ]),

        const SizedBox(height: 12),

        buildFinancialSummary(),

        const SizedBox(height: 12),

        buildHistoricalPassengers(),

        const SizedBox(height: 12),

        buildJourneyDetails(),
      ],
    );
  }

  // ==========================================
  // CANCELLED JOURNEY
  // ==========================================

  Widget buildCancelledSummary() {
    return Column(
      children: [
        card([
          const Icon(Icons.cancel_outlined, color: Colors.redAccent, size: 40),

          const SizedBox(height: 12),

          title('Ride cancelled', size: 20),

          const SizedBox(height: 6),

          label('This journey has ended.'),

          detailRow('Cancelled at', formatDate(ride?['cancelledAt'])),
        ]),

        const SizedBox(height: 12),

        buildFinancialSummary(),

        const SizedBox(height: 12),

        buildHistoricalPassengers(),

        const SizedBox(height: 12),

        buildJourneyDetails(),
      ],
    );
  }

  // ==========================================
  // JOURNEY STATUS
  // ==========================================

  Widget buildJourneyStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'DRIVER MODE',
            style: TextStyle(
              color: accent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 14),

        title(heading, size: 23),

        const SizedBox(height: 5),

        label(subtitle),
      ],
    );
  }

  // ==========================================
  // MAIN ACTIVE JOURNEY
  // ==========================================

  Widget buildActiveJourney() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildJourneyStatus(),

        const SizedBox(height: 14),

        // ======================================
        // SINGLE OFFLINE MAP
        // ======================================
        if (activeRide) ...[
          JourneyLiveMap(
            key: ValueKey('driver-map-${widget.rideId}'),
            rideId: widget.rideId,
            driverMode: true,
            enabled: childWidgetsEnabled,
          ),

          const SizedBox(height: 12),
        ],

        // ======================================
        // PASSENGERS
        // ======================================
        buildPassengers(),

        // ======================================
        // COMPACT GPS CONSENT
        // ======================================
        if (activeRide) ...[
          const SizedBox(height: 2),

          LiveTrackingWidget(
            key: ValueKey('driver-gps-${widget.rideId}'),
            rideId: widget.rideId,
          ),

          const SizedBox(height: 12),

          // ====================================
          // PASSENGER PICKUP ETA
          // ====================================
          PickupEtaWidget(
            key: ValueKey('driver-eta-${widget.rideId}'),
            rideId: widget.rideId,
            driverMode: true,
            enabled: childWidgetsEnabled,
          ),

          const SizedBox(height: 12),
        ],

        // ======================================
        // COLLAPSIBLE DETAILS
        // ======================================
        buildFinancialSummary(),

        const SizedBox(height: 12),

        buildJourneyDetails(),

        if (historicalPassengers.isNotEmpty) ...[
          const SizedBox(height: 12),

          buildHistoricalPassengers(),
        ],

        // Backend completion permission preserve karo.
        if (activeRide &&
            ride?['canComplete'] == true &&
            primaryAction == null) ...[
          const SizedBox(height: 12),

          actionButton(
            'Complete Ride',
            actionsDisabled
                ? null
                : () => performAction(
                    _JourneyAction(
                      'Complete Ride',
                      'Confirm that your journey is finished.',
                      () => lifecycleService.completeRide(widget.rideId),
                    ),
                  ),
          ),
        ],

        const SizedBox(height: 8),
      ],
    );
  }

  // ==========================================
  // CONNECTION ERROR
  // ==========================================

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 42, color: muted),

            const SizedBox(height: 14),

            Text(
              errorMessage ?? 'Journey unavailable.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: ink, fontSize: 14),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: sessionInvalid
                  ? () => Navigator.maybePop(context)
                  : loadRide,

              child: Text(sessionInvalid ? 'Go Back' : 'Retry connection'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN CONTENT
  // ==========================================

  Widget buildContent() {
    if (ride == null && errorMessage == null) {
      return const Center(child: CircularProgressIndicator(color: accent));
    }

    if (ride == null || errorMessage != null) {
      return buildError();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),

      child: completedRide
          ? buildCompletedSummary()
          : cancelledRide
          ? buildCancelledSummary()
          : buildActiveJourney(),
    );
  }

  // ==========================================
  // FIXED BOTTOM ACTION
  // ==========================================

  Widget? buildFooter() {
    if (ride == null || errorMessage != null) {
      return null;
    }

    final action = primaryAction;

    Widget content;

    if (completedRide || cancelledRide) {
      content = actionButton(
        'Done',
        isBusy ? null : () => Navigator.maybePop(context),
      );
    } else if (action != null) {
      String? selectedPassenger;

      for (final passenger in activePassengers) {
        if (passenger['bookingId'] == action.bookingId) {
          selectedPassenger = passengerName(passenger);
          break;
        }
      }

      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectedPassenger != null) ...[
            label(selectedPassenger),
            const SizedBox(height: 6),
          ],

          actionButton(
            isBusy ? 'Updating journey...' : action.title,
            actionsDisabled ? null : () => performAction(action),
          ),
        ],
      );
    } else {
      // Jab koi valid action available nahi,
      // fake button ya fake permission show nahi karni.
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Center(
          child: Text(
            rideStatus == 'Scheduled'
                ? 'Waiting until your ride can start'
                : 'Follow your route and passenger actions',
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: content,
      ),
    );
  }

  // ==========================================
  // HUMRAH HEADER
  // ==========================================

  Widget buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: isBusy ? null : () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back, color: ink),
          ),

          const Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Hum',
                style: TextStyle(
                  color: ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(
                    text: 'Rah',
                    style: TextStyle(color: accent),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  Widget buildConnectionWarning() {
    if (connectionWarning == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              connectionWarning!,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ),
          TextButton(onPressed: loadRide, child: const Text('Retry')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isBusy,
      child: Scaffold(
        backgroundColor: pageColor,

        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              buildHeader(),

              // Silent refresh par loading bar show nahi hogi.
              SizedBox(
                height: 3,
                child: isBusy || (ride == null && errorMessage == null)
                    ? const LinearProgressIndicator(color: accent, minHeight: 3)
                    : null,
              ),

              buildConnectionWarning(),
              Expanded(child: buildContent()),
            ],
          ),
        ),

        bottomNavigationBar: buildFooter(),
      ),
    );
  }
}

// ==========================================
// JOURNEY ACTION MODEL
// ==========================================

// Har action ka title, confirmation message
// aur actual backend API method.
class _JourneyAction {
  final String title;
  final String message;
  final Future<dynamic> Function() execute;
  final int? bookingId;

  const _JourneyAction(
    this.title,
    this.message,
    this.execute, [
    this.bookingId,
  ]);
}
