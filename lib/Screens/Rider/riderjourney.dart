import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fyp/services/safety_service.dart';
import 'package:fyp/widgets/ride_safety_sheet.dart';

import 'package:fyp/Screens/Common/ridechat.dart';
import 'package:fyp/models/journey_state.dart';
import 'package:fyp/widgets/rating_sheet.dart';
import 'package:fyp/services/rating_service.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_lifecycle_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

import 'package:fyp/widgets/journey_live_map.dart';
import 'package:fyp/widgets/live_tracking_widget.dart';
import 'package:fyp/widgets/pickup_eta_widget.dart';

class RiderJourneyScreen extends StatefulWidget {
  final int rideId;
  final int bookingId;
  final RideLifecycleService? lifecycle;

  const RiderJourneyScreen({
    super.key,
    required this.rideId,
    required this.bookingId,
    this.lifecycle,
  });

  @override
  State<RiderJourneyScreen> createState() => _RiderJourneyScreenState();
}

class _RiderJourneyScreenState extends State<RiderJourneyScreen>
    with WidgetsBindingObserver {
  // ==========================================
  // COLORS
  // ==========================================

  static const pageColor = Color(0xFFF6F4F0);
  static const accent = Color(0xFFE86A2A);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const border = Color(0xFFDED8D0);
  static const softOrange = Color(0xFFFCEDE3);
  // Rating sheet open hai ya nahi
  bool openingRating = false;

  // Rating status check ho raha hai
  bool loadingRating = false;

  // Backend se received rating status
  Map<String, dynamic>? ratingStatus;

  // Rating retrieve karne mein error
  String? ratingError;

  // Existing protected API reuse karo
  late final ratingService = RatingService(protectedApi: protectedApi);

  // Current booking ki rating status retrieve karo
  Future<void> loadRatingStatus() async {
    if (!mounted ||
        !visible ||
        needsSync ||
        errorMessage != null ||
        sessionInvalid ||
        loadingRating ||
        openingRating ||
        bookingStatus != 'Completed') {
      return;
    }

    final expectedSessionId = loadedSessionId;

    if (expectedSessionId == null) return;

    final currentGeneration = generation;

    setState(() {
      loadingRating = true;
      ratingError = null;
    });

    try {
      // Existing loaded session verify karo
      final currentSessionId = await session.getSessionId();

      if (!mounted || currentGeneration != generation) {
        return;
      }

      if (currentSessionId != expectedSessionId) {
        throw SessionChangedException();
      }

      // Backend se rating status hasil karo
      final data = await ratingService.getMyRatingStatus(widget.bookingId);

      final verifiedSessionId = await session.getSessionId();

      if (!mounted || currentGeneration != generation) {
        return;
      }

      if (verifiedSessionId != expectedSessionId) {
        throw SessionChangedException();
      }

      setState(() {
        ratingStatus = data;
      });
    } on SessionChangedException {
      if (mounted) {
        setState(() {
          ratingStatus = null;
          ratingError = 'Session unavailable.';
        });

        clearSessionData();
      }
    } catch (e) {
      if (!mounted || currentGeneration != generation) {
        return;
      }

      setState(() {
        ratingStatus = null;
        ratingError = 'Unable to load rating status.';
      });

      if (e is ApiResponseException &&
          (e.statusCode == 401 || e.statusCode == 403 || e.statusCode == 404)) {
        clearSessionData();
      }
    } finally {
      if (mounted) {
        setState(() {
          loadingRating = false;
        });
      }
    }
  }

  // Driver ko rate karne ke liye bottom sheet open karo

  // Completed booking ke driver ko rate karna
  Future<void> openRatingSheet() async {
    if (!mounted ||
        !visible ||
        openingRating ||
        loadingRating ||
        needsSync ||
        errorMessage != null ||
        sessionInvalid ||
        bookingStatus != 'Completed') {
      return;
    }

    final expectedSessionId = loadedSessionId;

    if (expectedSessionId == null) return;

    // Purani pending journey responses invalidate karo
    final currentGeneration = ++generation;

    setState(() {
      openingRating = true;
    });

    // Rating sheet open hone par polling band karo
    stopAutomaticUpdates();

    try {
      // Current authenticated session verify karo
      await verifySession();

      if (!mounted ||
          !foreground ||
          sessionInvalid ||
          currentGeneration != generation ||
          bookingStatus != 'Completed' ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Common rating bottom sheet
      await showModalBottomSheet<bool>(
        context: context,

        isScrollControlled: true,

        isDismissible: false,

        enableDrag: false,

        backgroundColor: Colors.transparent,

        builder: (_) => RatingSheet(
          bookingId: widget.bookingId,
          expectedSessionId: expectedSessionId,
        ),
      );

      // Sheet close hone par session dobara verify karo
      await verifySession();
    } catch (_) {
      if (mounted && !sessionInvalid) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unable to open rating.')));
      }
    } finally {
      if (mounted) {
        setState(() {
          openingRating = false;

          // Rating ki latest status dobara retrieve karni hai
          ratingStatus = null;
          ratingError = null;

          needsSync = true;
        });

        if (foreground && !sessionInvalid) {
          // Journey polling dobara start karo
          startAutomaticUpdates();

          // Fresh journey aur rating status retrieve karo
          await loadJourney();
        }
      }
    }
  }

  // Completed booking ka rating section
  Widget buildDriverRatingCard() {
    // Incomplete booking par rating show nahi karni
    if (booking?['bookingStatus'] != 'Completed') {
      return const SizedBox.shrink();
    }

    final alreadyRated = ratingStatus?['alreadyRated'] == true;

    final canRate = ratingStatus?['canRate'] == true;

    final savedRating = ratingStatus?['myRating'];

    final score = savedRating is Map<String, dynamic>
        ? savedRating['score']
        : null;

    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(top: 16),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: const Color(0xFFDED8D0)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            alreadyRated ? 'Your Rating' : 'Rate Your Driver',

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ink,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            alreadyRated
                ? 'You have already rated this journey.'
                : 'How was your experience with $driverName?',

            style: const TextStyle(color: muted, fontSize: 13),
          ),

          const SizedBox(height: 16),

          if (loadingRating)
            const Center(child: CircularProgressIndicator(color: accent))
          else if (ratingError != null) ...[
            Text(
              ratingError!,

              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),

            TextButton(
              onPressed: sessionInvalid ? null : loadRatingStatus,

              child: const Text('Retry'),
            ),
          ] else ...[
            // Saved stars display karo
            if (alreadyRated && score is int && score >= 1 && score <= 5) ...[
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < score
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,

                    color: accent,

                    size: 30,
                  );
                }),
              ),

              const SizedBox(height: 8),

              Text(
                '$score / 5 stars',

                style: const TextStyle(
                  color: accent,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),
            ],

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed:
                    openingRating ||
                        sessionInvalid ||
                        (ratingStatus != null && !canRate && !alreadyRated)
                    ? null
                    : openRatingSheet,

                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,

                  foregroundColor: Colors.white,

                  minimumSize: const Size(0, 48),

                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: Text(
                  openingRating
                      ? 'Opening...'
                      : alreadyRated
                      ? 'View Rating'
                      : 'Rate Driver',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final lifecycleService =
      widget.lifecycle ?? RideLifecycleService(protectedApi: protectedApi);

  // ==========================================
  // JOURNEY STATE
  // ==========================================

  Map<String, dynamic>? journey;
  Map<String, dynamic>? booking;

  bool isLoading = false;
  bool foreground = true;
  bool openingChat = false;
  bool openingSafety = false;
  bool progressExpanded = false;
  bool needsSync = true;
  bool refreshQueued = false;

  String? errorMessage;
  String? connectionWarning;
  String? loadedSessionId;

  bool sessionInvalid = false;

  // ==========================================
  // AUTOMATIC UPDATE STATE
  // ==========================================

  Timer? refreshTimer;
  Timer? eventTimer;
  VoidCallback? unsubscribeRealtime;
  DateTime? lastRefresh;

  // Purani asynchronous API response ignore karna.
  int generation = 0;

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  bool get visible =>
      mounted &&
      foreground &&
      !openingChat &&
      !openingSafety &&
      !openingRating &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  String get driverName => valueText(journey?['driverName'], 'Your driver');

  String get bookingStatus => valueText(booking?['bookingStatus'], 'Unknown');

  String get rideStatus => valueText(journey?['rideStatus'], 'Unknown');

  // Sirf active booking ke liye live tracking allow karo.
  bool get activeBooking =>
      ['Scheduled', 'InProgress'].contains(rideStatus) &&
      ['Confirmed', 'Arrived', 'PickedUp'].contains(bookingStatus);

  bool get mapEnabled =>
      foreground &&
      !openingChat &&
      !needsSync &&
      !sessionInvalid &&
      errorMessage == null &&
      activeBooking;

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    // Pehli frame complete hone ke baad API call karo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !foreground) return;

      startAutomaticUpdates();
      loadJourney();
    });
  }

  // ==========================================
  // START AUTOMATIC UPDATES
  // ==========================================

  void startAutomaticUpdates() {
    if (!mounted || !foreground || sessionInvalid || openingChat) {
      return;
    }

    refreshTimer?.cancel();

    // Shared SignalR connection se subscribe karna.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'Lifecycle'},
    );

    // SignalR disconnect ho to REST polling available rahegi.
    refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (visible) {
        loadJourney();
      }
    });
  }

  // ==========================================
  // SIGNALR EVENT HANDLING
  // ==========================================

  void scheduleRefresh() {
    if (!visible) return;
    // Event ko busy GET ke darmiyan khona nahin; sirf aik follow-up read queue karo.
    refreshQueued = true;
    if (eventTimer != null) return;
    eventTimer = Timer(const Duration(milliseconds: 350), () {
      eventTimer = null;
      if (!visible || isLoading || !refreshQueued) return;
      refreshQueued = false;
      loadJourney();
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
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    final active = state == AppLifecycleState.resumed;

    if (foreground == active) return;

    foreground = active;

    // Purani running API response invalidate karo.
    generation++;

    setState(() {
      needsSync = true;
    });

    if (foreground) {
      // App resume hone par latest data retrieve karo.
      startAutomaticUpdates();
      loadJourney();
    } else {
      // Background mein unnecessary polling band karo.
      stopAutomaticUpdates();
    }
  }

  // ==========================================
  // CLEANUP
  // ==========================================

  @override
  void didUpdateWidget(covariant RiderJourneyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rideId != widget.rideId ||
        oldWidget.bookingId != widget.bookingId) {
      generation++;
      journey = null;
      booking = null;
      needsSync = true;
      errorMessage = null;
      connectionWarning = null;
      refreshQueued = isLoading;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) loadJourney();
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
  // SESSION VALIDATION
  // ==========================================

  Future<void> verifySession() async {
    final id = await session.getSessionId();

    // Doosre account ke liye purani journey reuse nahi karni.
    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      clearSessionData();

      throw StateError('Session unavailable.');
    }

    loadedSessionId = id;
  }

  void clearSessionData() {
    if (!mounted) return;

    generation++;

    stopAutomaticUpdates();

    setState(() {
      sessionInvalid = true;
      journey = null;
      booking = null;
      needsSync = true;
      ratingStatus = null;
      ratingError = null;

      connectionWarning = null;
      errorMessage = 'Journey access unavailable. Please reopen your journey.';
    });
  }

  // ==========================================
  // LOAD JOURNEY
  // ==========================================

  Future<void> loadJourney() async {
    if (!visible) return;

    // Already running API request duplicate nahi karni.
    if (isLoading) {
      if (needsSync) {
        refreshQueued = true;
      }

      return;
    }

    isLoading = true;

    lastRefresh = DateTime.now();

    final currentGeneration = generation;
    final requestedRideId = widget.rideId;
    final requestedBookingId = widget.bookingId;

    bool validResponse() {
      return visible &&
          currentGeneration == generation &&
          requestedRideId == widget.rideId &&
          requestedBookingId == widget.bookingId;
    }

    try {
      // Current authenticated session verify karna.
      await verifySession();

      if (!validResponse()) return;

      // Actual backend lifecycle GET request.
      final data = await lifecycleService.getRideState(widget.rideId);

      await verifySession();

      if (!validResponse()) return;

      // Correct ride verify karo.
      if (data['rideShareId'] != widget.rideId || data['passengers'] is! List) {
        throw StateError('Invalid journey response.');
      }

      Map<String, dynamic>? ownBooking;

      // Rider ko sirf uski actual booking show karni hai.
      for (final passenger in data['passengers'] as List) {
        if (passenger is Map<String, dynamic> &&
            passenger['bookingId'] == widget.bookingId) {
          ownBooking = passenger;

          break;
        }
      }

      if (ownBooking == null) {
        throw StateError('This booking is not available.');
      }

      if (!validResponse()) return;

      setState(() {
        journey = data;
        booking = ownBooking;

        errorMessage = null;
        connectionWarning = null;
        needsSync = false;
      });
      // Completed booking ki rating status aik dafa retrieve karo
      if (bookingStatus == 'Completed' &&
          ratingStatus == null &&
          ratingError == null &&
          !loadingRating &&
          !openingRating) {
        await loadRatingStatus();
      }
    } catch (error) {
      if (!mounted || currentGeneration != generation) return;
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
        if (journey == null) {
          errorMessage =
              'Journey temporarily unavailable. Reconnecting automatically.';
        } else {
          // Driver, booking aur fare details rakho; live location ko fresh assume nahin karna.
          connectionWarning =
              'Connection unavailable. Showing last synchronized journey.';
        }
      });
    } finally {
      isLoading = false;

      // Agar fresh synchronization pending hai
      // to current request complete hone ke baad execute karo.
      if (refreshQueued && mounted && visible) {
        refreshQueued = false;

        loadJourney();
      }
    }
  }

  // ==========================================
  // FORMAT DATE AND TIME
  // ==========================================

  String formatDate(dynamic value) {
    // Existing shared UTC date helper use karo.
    final date = JourneyState.utcDate(value)?.toLocal();

    if (date == null) {
      return 'Not available';
    }

    final dateText = MaterialLocalizations.of(context).formatMediumDate(date);

    final timeText = TimeOfDay.fromDateTime(date).format(context);

    return '$dateText, $timeText';
  }

  // ==========================================
  // FORMAT CONTRIBUTION
  // ==========================================

  String formatAmount(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) {
      return 'Not available';
    }

    return 'Rs. ${value.toStringAsFixed(2)}';
  }

  // ==========================================
  // SAFE TEXT
  // ==========================================

  String valueText(dynamic value, [String fallback = 'Not available']) {
    if (value is! String || value.trim().isEmpty) {
      return fallback;
    }

    return value.trim();
  }

  // ==========================================
  // DYNAMIC JOURNEY HEADING
  // ==========================================

  String get heading {
    switch (bookingStatus) {
      case 'Completed':
        return 'Ride completed';

      case 'Cancelled':
        return 'Booking cancelled';

      case 'NoShow':
        return 'Pickup missed';
    }

    if (rideStatus == 'Cancelled') {
      return 'Ride cancelled';
    }

    switch (bookingStatus) {
      case 'PickedUp':
        return 'Ride in progress';

      case 'Arrived':
        return 'Your driver has arrived';

      case 'Confirmed':
        return rideStatus == 'InProgress'
            ? 'Your driver is on the way'
            : 'Waiting for driver to start the ride';

      default:
        return 'Journey status';
    }
  }

  // ==========================================
  // DYNAMIC JOURNEY SUBTITLE
  // ==========================================

  String get subtitle {
    switch (bookingStatus) {
      case 'Completed':
        return 'You have been dropped off successfully.';

      case 'Cancelled':
        return 'Your booking has been cancelled.';

      case 'NoShow':
        return 'Your booking was marked as no-show.';
    }

    if (rideStatus == 'Cancelled') {
      return 'The driver ride has been cancelled.';
    }

    switch (bookingStatus) {
      case 'PickedUp':
        return 'You are on your way to your destination.';

      case 'Arrived':
        return 'Please head to your pickup location.';

      case 'Confirmed':
        return rideStatus == 'InProgress'
            ? '$driverName has started the ride.'
            : 'Your booking is confirmed. '
                  'Waiting for the driver to start.';

      default:
        return 'Check the latest journey status below.';
    }
  }

  // ==========================================
  // ASSIGNED SEATS
  // ==========================================

  String assignedSeats(Map<String, dynamic> own) {
    final raw = own['seatNumbers'];

    if (raw is! List) {
      return 'Not available';
    }

    // Backend se received actual seat numbers.
    final seats =
        raw.whereType<int>().where((number) => number > 0).toSet().toList()
          ..sort();

    if (seats.isEmpty) {
      return 'No current assignment';
    }

    return seats.map((number) => 'Seat $number').join(', ');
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // ==========================================
  // LABEL TEXT
  // ==========================================

  Widget label(String text) {
    return Text(
      text,
      style: const TextStyle(color: muted, fontSize: 12, height: 1.35),
    );
  }

  // ==========================================
  // STRONG TEXT
  // ==========================================

  Widget strong(String text, {double size = 14}) {
    return Text(
      text,
      style: TextStyle(
        color: ink,
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
    );
  }

  // ==========================================
  // LOCATION ROW
  // ==========================================

  Widget routeRow(String title, dynamic value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(icon, size: 18, color: color),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(title),
                const SizedBox(height: 3),
                strong(valueText(value)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REUSABLE DETAIL ROW
  // ==========================================

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: label(title)),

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
  // DRIVER AVATAR
  // ==========================================

  Widget buildDriverAvatar() {
    final initial = driverName.isEmpty
        ? 'D'
        : String.fromCharCode(driverName.runes.first).toUpperCase();

    return CircleAvatar(
      radius: 22,
      backgroundColor: softOrange,

      child: Text(
        initial,
        style: const TextStyle(color: accent, fontWeight: FontWeight.w700),
      ),
    );
  }

  // ==========================================
  // DRIVER, VEHICLE AND CONTRIBUTION CARD
  // ==========================================

  Widget driverCard(Map<String, dynamic> data, Map<String, dynamic> own) {
    final rawVehicle = data['vehicle'];

    final vehicle = rawVehicle is Map ? rawVehicle : <String, dynamic>{};

    final make = valueText(vehicle['make'], '');
    final model = valueText(vehicle['model'], '');

    final vehicleName = [
      make,
      model,
    ].where((value) => value.isNotEmpty).join(' ');

    final plate = valueText(vehicle['registrationNumber']);
    final color = valueText(vehicle['color']);

    return card([
      // =====================================
      // DRIVER INFORMATION
      // =====================================

      Row(
        children: [
          buildDriverAvatar(),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [strong(driverName, size: 16), label('Your driver')],
            ),
          ),
        ],
      ),

      const SizedBox(height: 14),

      // =====================================
      // VEHICLE INFORMATION
      // =====================================
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.directions_car_outlined, color: accent, size: 28),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                strong(
                  vehicleName.isEmpty ? 'Vehicle not available' : vehicleName,
                ),

                label(color),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),

              decoration: BoxDecoration(
                color: pageColor,
                borderRadius: BorderRadius.circular(8),
              ),

              child: strong(plate, size: 12),
            ),
          ),
        ],
      ),

      const Divider(color: border, height: 24),

      // =====================================
      // RIDER PICKUP AND DROP-OFF
      // =====================================
      routeRow(
        'Pickup',
        own['pickupLocation'],
        Icons.radio_button_unchecked,
        accent,
      ),

      routeRow(
        'Drop-off',
        own['dropoffLocation'],
        Icons.location_on_outlined,
        ink,
      ),

      if (bookingStatus == 'Confirmed')
        detailRow('Scheduled pickup', formatDate(own['scheduledPickupAt'])),

      const Divider(color: border, height: 24),

      // =====================================
      // SEATS AND CONTRIBUTION
      // =====================================
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Your seat'),

                const SizedBox(height: 4),

                strong(assignedSeats(own)),

                label(
                  'Reserved seats: '
                  '${own['requestedSeats'] ?? 'Not available'}',
                ),
              ],
            ),
          ),

          // Completed journey ki final contribution
          // separate summary card mein show hogi.
          if (bookingStatus != 'Completed') ...[
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label('Current contribution'),

                  const SizedBox(height: 4),

                  strong(formatAmount(own['currentAmount']), size: 16),
                ],
              ),
            ),
          ],
        ],
      ),
    ]);
  }

  // ==========================================
  // COMPLETED JOURNEY SUMMARY
  // ==========================================

  Widget completedSummary(Map<String, dynamic> own) {
    // Current amount ko final amount assume nahi karna.
    final finalAmount = own['finalAmount'];

    final hasFinalAmount =
        finalAmount is num && finalAmount.isFinite && finalAmount >= 0;

    // Actual pickup aur drop-off timestamps retrieve karo.
    final pickup = JourneyState.utcDate(own['pickupTime']);
    final dropoff = JourneyState.utcDate(own['dropoffTime']);

    // Dono timestamps valid hon tabhi duration calculate karo.
    final duration =
        pickup != null && dropoff != null && !dropoff.isBefore(pickup)
        ? dropoff.difference(pickup).inMinutes
        : null;

    return card([
      const Center(
        child: Icon(Icons.check_circle_outline, color: Colors.green, size: 44),
      ),

      const SizedBox(height: 10),

      strong('Trip summary', size: 16),

      const SizedBox(height: 12),

      label('Final contribution'),

      Text(
        hasFinalAmount ? formatAmount(finalAmount) : 'Pending',

        style: const TextStyle(
          color: Color(0xFF278347),
          fontSize: 26,
          fontWeight: FontWeight.w700,
        ),
      ),

      // Final fare backend par calculate hone ke baad
      // automatic lifecycle refresh se display hogi.
      if (!hasFinalAmount) label('Waiting for final calculation.'),

      const Divider(color: border, height: 24),

      detailRow('Picked up', formatDate(own['pickupTime'])),

      detailRow('Dropped off', formatDate(own['dropoffTime'])),

      if (duration != null) detailRow('Journey duration', '$duration min'),
    ]);
  }

  // ==========================================
  // JOURNEY PROGRESS STEP
  // ==========================================

  Widget progressStep(String text, bool done, dynamic time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: done ? accent : muted,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                strong(text, size: 13),

                if (time != null) label(formatDate(time)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // JOURNEY PROGRESS CARD
  // ==========================================

  Widget progressCard(Map<String, dynamic> data, Map<String, dynamic> own) {
    final status = bookingStatus;

    return card([
      // Local bool use karo taake PageStorage
      // casting error dobara na aaye.
      InkWell(
        onTap: () {
          setState(() {
            progressExpanded = !progressExpanded;
          });
        },

        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),

          child: Row(
            children: [
              Expanded(child: strong('Journey progress')),

              Icon(
                progressExpanded ? Icons.expand_less : Icons.expand_more,
                color: muted,
              ),
            ],
          ),
        ),
      ),

      if (progressExpanded) ...[
        const Divider(color: border),

        progressStep(
          'Booking confirmed',

          ['Confirmed', 'Arrived', 'PickedUp', 'Completed'].contains(status),

          null,
        ),

        progressStep(
          'Driver started ride',

          data['startedAt'] != null ||
              ['InProgress', 'Completed'].contains(rideStatus),

          data['startedAt'],
        ),

        progressStep(
          'Driver arrived',

          own['arrivedAt'] != null ||
              ['Arrived', 'PickedUp', 'Completed'].contains(status),

          own['arrivedAt'],
        ),

        progressStep(
          'Passenger picked up',

          own['pickupTime'] != null ||
              ['PickedUp', 'Completed'].contains(status),

          own['pickupTime'],
        ),

        progressStep(
          'Passenger journey completed',

          status == 'Completed',

          own['dropoffTime'],
        ),
      ],
    ]);
  }

  // ==========================================
  // OPEN PRIVATE DRIVER CHAT
  // ==========================================

  Future<void> openChat() async {
    if (!visible ||
        !activeBooking ||
        openingChat ||
        needsSync ||
        errorMessage != null) {
      return;
    }

    // Purani API response invalidate karo.
    final currentGeneration = ++generation;

    setState(() {
      openingChat = true;
    });

    // Chat screen active hone par lifecycle polling band karo.
    stopAutomaticUpdates();

    try {
      // Chat open karne se pehle bhi current session verify karo.
      await verifySession();

      if (!mounted ||
          !foreground ||
          sessionInvalid ||
          currentGeneration != generation ||
          needsSync ||
          !activeBooking ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      await Navigator.push(
        context,

        MaterialPageRoute(
          builder: (_) => RideChatScreen(
            rideId: widget.rideId,

            bookingId: widget.bookingId,

            participantName: driverName,

            participantRole: 'Driver',
          ),
        ),
      );
    } catch (_) {
      if (sessionInvalid) {
        clearSessionData();
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unable to open chat.')));
      }
    } finally {
      if (mounted) {
        setState(() {
          openingChat = false;
          needsSync = true;
        });

        startAutomaticUpdates();

        // Chat se return hone par fresh journey retrieve karo.
        await loadJourney();
      }
    }
  }

  // ==========================================
  // NEW UNIFIED RIDER MAP
  // ==========================================

  Widget buildJourneyMap() {
    return JourneyLiveMap(
      // Stable key normal polling ke dauran
      // map ki existing state preserve karegi.
      key: ValueKey('rider-journey-map-${widget.rideId}-${widget.bookingId}'),

      rideId: widget.rideId,

      // Rider ki actual booking.
      bookingId: widget.bookingId,

      // Rider driver-only navigation process nahi karega.
      driverMode: false,

      enabled: mapEnabled,
    );
  }

  // ==========================================
  // COMPLETE RIDER JOURNEY CONTENT
  // ==========================================

  Widget buildJourney() {
    final data = journey!;
    final own = booking!;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),

      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =====================================
          // RIDER MODE LABEL
          // =====================================

          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: border),
              ),

              child: const Text(
                'RIDER MODE',

                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // =====================================
          // AUTOMATIC JOURNEY STATUS
          // =====================================
          strong(heading, size: 23),

          const SizedBox(height: 5),

          label(subtitle),

          // Completed booking ki summary aur rating show karo
          if (bookingStatus == 'Completed') ...[
            const SizedBox(height: 14),

            completedSummary(own),

            // Driver ko rate karne ka section
            buildDriverRatingCard(),
          ],

          // =====================================
          // SINGLE UNIFIED LIVE MAP
          // =====================================
          if (activeBooking) ...[
            const SizedBox(height: 14),

            // Driver aur rider ki authorized
            // shared locations aik hi map par.
            buildJourneyMap(),
          ],

          // =====================================
          // GPS SHARING AND CONSENT
          // =====================================
          if (activeBooking) ...[
            const SizedBox(height: 12),

            // Map sirf location display karta hai.
            // Actual GPS upload aur consent
            // existing tracking widget manage karega.
            LiveTrackingWidget(
              key: ValueKey('rider-gps-${widget.bookingId}'),

              rideId: widget.rideId,

              bookingId: widget.bookingId,
            ),
          ],

          // =====================================
          // AUTOMATIC PICKUP ETA
          // =====================================
          if (activeBooking && bookingStatus == 'Confirmed') ...[
            const SizedBox(height: 12),

            PickupEtaWidget(
              key: ValueKey('rider-eta-${widget.bookingId}'),

              rideId: widget.rideId,

              bookingId: widget.bookingId,

              driverMode: false,

              enabled: mapEnabled,
            ),
          ],

          // =====================================
          // DRIVER AND VEHICLE DETAILS
          // =====================================
          const SizedBox(height: 12),

          KeyedSubtree(
            key: const ValueKey('driver-card'),

            child: driverCard(data, own),
          ),

          // =====================================
          // JOURNEY PROGRESS
          // =====================================
          const SizedBox(height: 12),

          KeyedSubtree(
            key: const ValueKey('progress-card'),

            child: progressCard(data, own),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  // Ride Safety sirf current loaded journey aur same login session se open karo.
  bool get canOpenSafety =>
      foreground &&
      !sessionInvalid &&
      !openingSafety &&
      loadedSessionId != null &&
      rideStatus == 'InProgress' &&
      activeBooking &&
      !needsSync &&
      errorMessage == null &&
      !openingRating &&
      !openingChat;

  Future<void> openRideSafety() async {
    if (!visible || !canOpenSafety) return;
    final expectedId = loadedSessionId!;
    final rideId = widget.rideId;
    final bookingId = widget.bookingId;
    final currentGeneration = ++generation;
    setState(() => openingSafety = true);
    try {
      if (await session.getSessionId() != expectedId) {
        clearSessionData();
        return;
      }
      if (!mounted ||
          !foreground ||
          sessionInvalid ||
          generation != currentGeneration ||
          !(widget.rideId == rideId && widget.bookingId == bookingId) ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        backgroundColor: Colors.white,
        builder: (_) => RideSafetySheet(
          rideId: rideId,
          bookingId: bookingId,
          safetyService: SafetyService(
            protectedApi: protectedApi,
            expectedSessionId: expectedId,
          ),
          journeyStillValid: () =>
              mounted &&
              !sessionInvalid &&
              loadedSessionId == expectedId &&
              widget.rideId == rideId &&
              widget.bookingId == bookingId,
        ),
      );
      if (await session.getSessionId() != expectedId) clearSessionData();
    } catch (_) {
      if (mounted && !sessionInvalid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open ride safety.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          openingSafety = false;
          needsSync = true;
        });
        if (foreground && !sessionInvalid) await loadJourney();
      }
    }
  }

  Widget buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),

      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',

            onPressed: () {
              Navigator.maybePop(context);
            },

            icon: const Icon(Icons.arrow_back, color: ink),
          ),

          const Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Hum',

                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: ink,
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

          // Active ride ke liye safety action.
          if (canOpenSafety)
            IconButton(
              tooltip: 'Ride safety',
              onPressed: openRideSafety,
              icon: const Icon(Icons.shield_outlined, color: accent),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  // ==========================================
  // FIXED BOTTOM ACTION
  // ==========================================

  Widget? buildFooter() {
    if (journey == null || booking == null || errorMessage != null) {
      return null;
    }

    return SafeArea(
      top: false,

      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),

      child: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),

        child: SizedBox(
          width: double.infinity,

          child: ElevatedButton.icon(
            onPressed: activeBooking
                ? (openingChat || needsSync || !foreground ? null : openChat)
                : () {
                    Navigator.maybePop(context);
                  },

            icon: Icon(activeBooking ? Icons.chat_bubble_outline : Icons.check),

            label: Text(activeBooking ? 'Message Driver' : 'Done'),

            style: ElevatedButton.styleFrom(
              backgroundColor: accent,

              foregroundColor: Colors.white,

              elevation: 0,

              minimumSize: const Size(0, 48),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // INITIAL LOADING AND ERROR STATE
  // ==========================================

  Widget buildContent() {
    // Sirf initial loading par full loader show karo.
    if (journey == null && errorMessage == null) {
      return const Center(child: CircularProgressIndicator(color: accent));
    }

    if (errorMessage != null || journey == null || booking == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: muted, size: 46),

              const SizedBox(height: 16),

              Text(
                errorMessage ?? 'Journey unavailable.',

                textAlign: TextAlign.center,

                style: const TextStyle(color: ink, fontSize: 14),
              ),

              const SizedBox(height: 12),

              // Sirf connection error ki recovery ke liye.
              TextButton(
                onPressed: sessionInvalid
                    ? () => Navigator.maybePop(context)
                    : () => loadJourney(),

                child: Text(sessionInvalid ? 'Go Back' : 'Retry connection'),
              ),
            ],
          ),
        ),
      );
    }

    return buildJourney();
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
          TextButton(onPressed: loadJourney, child: const Text('Retry')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,

      body: SafeArea(
        bottom: false,

        child: Column(
          children: [
            buildHeader(),
            buildConnectionWarning(),

            // Fixed loader slot:
            // normal background refresh par
            // map aur GPS widgets reset nahi honge.
            SizedBox(
              height: 3,

              child: needsSync && errorMessage == null
                  ? const LinearProgressIndicator(color: accent, minHeight: 3)
                  : null,
            ),

            Expanded(child: buildContent()),
          ],
        ),
      ),

      bottomNavigationBar: buildFooter(),
    );
  }
}
