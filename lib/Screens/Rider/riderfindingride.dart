import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/journey_state.dart';
import 'package:fyp/models/route_result.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/matching_service.dart';
import 'package:fyp/services/rider_activity_service.dart';
import 'package:fyp/services/routing_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

import 'package:fyp/widgets/osmmap.dart';
import 'package:fyp/widgets/rider_fare_breakdown_widget.dart';

import 'ridermatchingrides.dart';
import 'riderrequeststatus.dart';
import 'riderinvitationdetails.dart';
import 'riderjourney.dart';
import 'ridermytrips.dart';

class RiderFindingRideScreen extends StatefulWidget {
  final Map<String, dynamic> initialPlan;
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;
  final List<RouteOption> previewRoutes;
  final bool fromMyTrips;
  final String? expectedSessionId;

  const RiderFindingRideScreen({
    super.key,
    required this.initialPlan,
    this.pickupPoint,
    this.destinationPoint,
    this.previewRoutes = const [],
    this.fromMyTrips = false,
    this.expectedSessionId,
  });

  @override
  State<RiderFindingRideScreen> createState() => _RiderFindingRideScreenState();
}

class _RiderFindingRideScreenState extends State<RiderFindingRideScreen>
    with WidgetsBindingObserver {
  // ==========================================
  // HUMRAH COLORS
  // ==========================================

  static const page = Color(0xFFF6F4F0);
  static const border = Color(0xFFDED8D0);
  static const accent = Color(0xFFE86A2A);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const tint = Color(0xFFFCEDE3);
  static const green = Color(0xFF278347);

  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final matching = MatchingService(protectedApi: protectedApi);

  late final activity = RiderActivityService(protectedApi: protectedApi);

  late final routing = RoutingService(protectedApi: protectedApi);

  // ==========================================
  // TRIP AND MATCHING DATA
  // ==========================================

  late Map<String, dynamic> plan = Map<String, dynamic>.from(
    widget.initialPlan,
  );

  late List<RouteOption> routes = widget.previewRoutes;

  List<Map<String, dynamic>> matches = [];

  Map<String, dynamic>? confirmedBooking;

  int? pendingRequestId;

  // Incoming invitations ko outgoing requests se alag rakho.
  List<Map<String, dynamic>> incomingInvitations = [];
  int? selectedInvitationId;
  bool invitationBusy = false;
  bool matchingInFlight = false;
  int matchingVersion = 0;

  bool get hasIncoming =>
      checked &&
      error == null &&
      !booked &&
      pending &&
      selectedInvitationId != null &&
      incomingInvitations.isNotEmpty;

  bool pending = false;
  bool booked = false;
  bool checked = false;
  bool matchesLoaded = false;
  bool candidateLimitReached = false;

  // ==========================================
  // SCREEN STATE
  // ==========================================

  bool checking = false;
  bool loadingRoute = false;
  bool opening = false;
  bool statusRefreshQueued = false;
  bool foreground = true;
  bool sessionInvalid = false;

  String? error;
  String? matchingError;
  String? loadedSessionId;

  int generation = 0;

  // ==========================================
  // AUTOMATIC UPDATE STATE
  // ==========================================

  Timer? timer;
  Timer? eventTimer;

  VoidCallback? unsubscribeRealtime;

  DateTime? lastStatusCheck;
  DateTime? lastMatchingCheck;

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  int get id => widget.initialPlan['tripPlanId'] as int;

  String get status => plan['planStatus']?.toString() ?? 'Unknown';

  DateTime? get expiry => JourneyState.searchEnd(plan);

  bool get windowEnded =>
      expiry != null && !expiry!.isAfter(DateTime.now().toUtc());

  double? get progress => JourneyState.remainingProgress(plan);

  bool get visible =>
      mounted &&
      foreground &&
      !opening &&
      !invitationBusy &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  bool get searching =>
      checked &&
      error == null &&
      !sessionInvalid &&
      !pending &&
      !booked &&
      JourneyState.canSearch(plan);

  bool get canViewMatches =>
      searching &&
      matchesLoaded &&
      matchingError == null &&
      matches.isNotEmpty &&
      !matchingInFlight &&
      !checking &&
      !opening;

  // ==========================================
  // READ LOCATION COORDINATES
  // ==========================================

  LatLng? point(dynamic value) {
    if (value is! Map ||
        value['latitude'] is! num ||
        value['longitude'] is! num) {
      return null;
    }

    final lat = (value['latitude'] as num).toDouble();
    final lng = (value['longitude'] as num).toDouble();

    if (!lat.isFinite || !lng.isFinite || lat.abs() > 90 || lng.abs() > 180) {
      return null;
    }

    return LatLng(lat, lng);
  }

  LatLng? get pickup => widget.pickupPoint ?? point(plan['pickup']);

  LatLng? get destination => widget.destinationPoint ?? point(plan['dropOff']);

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();
    loadedSessionId = widget.expectedSessionId;

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && foreground) {
        startUpdates();
      }
    });
  }

  // ==========================================
  // AUTOMATIC SEARCH AND STATUS UPDATES
  // ==========================================

  void startUpdates() {
    timer?.cancel();

    if (!mounted || !foreground || sessionInvalid) {
      return;
    }

    // Shared SignalR connection reuse karna.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'RideRequests', 'Lifecycle'},
    );

    refresh(forceMatching: true);

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!visible) return;

      // Search window ka progress update karo.
      if (searching || status == 'Active') {
        setState(() {});
      }

      final now = DateTime.now();

      final statusDue =
          lastStatusCheck == null ||
          now.difference(lastStatusCheck!).inSeconds >= 5;

      // Trip status har 5 seconds check karna hai.
      if (statusDue && !checking) {
        refresh();
      }
    });
  }

  void scheduleRefresh() {
    if (!visible) return;
    // Event ko busy GET ke darmiyan khona nahin; sirf aik follow-up read queue karo.
    statusRefreshQueued = true;
    if (eventTimer != null) return;
    eventTimer = Timer(const Duration(milliseconds: 350), () {
      eventTimer = null;
      if (!visible || checking || !statusRefreshQueued) return;
      statusRefreshQueued = false;
      refresh();
    });
  }

  void stopUpdates() {
    timer?.cancel();
    timer = null;

    eventTimer?.cancel();
    eventTimer = null;

    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    final resumed = state == AppLifecycleState.resumed;

    if (foreground == resumed) return;

    foreground = resumed;
    generation++;

    if (!foreground) {
      stopUpdates();

      setState(() {
        checked = false;
        matchesLoaded = false;
      });
    } else {
      lastStatusCheck = null;
      lastMatchingCheck = null;

      startUpdates();
    }
  }

  @override
  void dispose() {
    generation++;

    stopUpdates();

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }

  // ==========================================
  // SESSION VALIDATION
  // ==========================================

  Future<void> verifySession() async {
    final currentSession = await session.getSessionId();

    if (currentSession == null ||
        (loadedSessionId != null && loadedSessionId != currentSession)) {
      sessionInvalid = true;

      throw StateError('Session unavailable.');
    }

    loadedSessionId = currentSession;
  }

  bool validResponse(int currentGeneration) {
    return mounted &&
        foreground &&
        !opening &&
        !invitationBusy &&
        currentGeneration == generation &&
        ModalRoute.of(context)?.isCurrent == true;
  }

  // ==========================================
  // LOAD OFFLINE ROUTE PREVIEW
  // ==========================================

  Future<void> loadRoute() async {
    if (!visible ||
        !checked ||
        loadingRoute ||
        routes.isNotEmpty ||
        pickup == null ||
        destination == null) {
      return;
    }

    loadingRoute = true;

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Existing local OSRM routing service reuse karo.
      final result = await routing.getRoutes(
        pickup: pickup!,
        destination: destination!,
        includeAlternatives: false,
      );

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      setState(() {
        routes = result.routes;
      });
    } catch (_) {
      // Actual OSRM route unavailable ho to
      // fake straight-line route nahi banani.

      if (sessionInvalid && mounted) {
        clearSessionData();
      }
    } finally {
      loadingRoute = false;
    }
  }

  // ==========================================
  // CLEAR PRIVATE SESSION DATA
  // ==========================================

  void clearSessionData() {
    if (!mounted) return;

    generation++;

    stopUpdates();

    setState(() {
      sessionInvalid = true;

      checked = false;
      matchesLoaded = false;

      matches = [];
      routes = [];

      confirmedBooking = null;
      pendingRequestId = null;
      incomingInvitations = [];
      selectedInvitationId = null;
      matchingVersion++;

      pending = false;
      booked = false;

      error = 'Please reopen your trip.';
    });
  }

  // ==========================================
  // CHECK ACTUAL TRIP STATE
  // ==========================================

  Future<void> refresh({bool forceMatching = false}) async {
    if (!visible || checking) return;

    checking = true;

    lastStatusCheck = DateTime.now();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // 1. Current authenticated rider identify karo.
      final user = await activity.getUserId();

      // 2. Backend se saved trip plan retrieve karo.
      final response = await protectedApi.get('/api/rider/trip-plans/$id');

      if (response.statusCode != 200) {
        throw StateError('Trip status unavailable.');
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic> ||
          data['tripPlanId'] != id ||
          data['userId'] != user) {
        throw StateError('Invalid trip information.');
      }

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // 3. Existing requests aur bookings check karo.
      final requests = await activity.getMyRequests(user);
      final bookings = await activity.getMyBookings(user);

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      final tripBookings = JourneyState.tripBookings(bookings, id, user);

      // ======================================
      // ACTIVE BOOKINGS
      // ======================================

      final activeBookings = tripBookings.where((booking) {
        return JourneyState.activeBookings.contains(booking['bookingStatus']);
      }).toList();

      final eligibleBookings = activeBookings.isNotEmpty
          ? activeBookings
          : !JourneyState.canSearch(data)
          ? tripBookings
          : <Map<String, dynamic>>[];

      final hasBooking = eligibleBookings.isNotEmpty;

      // Multiple bookings hon to My Trips se select karna.
      final singleBooking = eligibleBookings.length == 1
          ? eligibleBookings.first
          : null;

      // ======================================
      // PENDING REQUESTS AND INVITATIONS
      // ======================================

      final pendingRows = JourneyState.pendingRequests(requests, id, user);

      final outgoingRequests = pendingRows
          .where(JourneyState.outgoingRequest)
          .toList();
      final incoming = pendingRows
          .where(
            (row) =>
                row['requestType'] == 'DriverInvitation' &&
                row['direction'] == 'Incoming',
          )
          .toList();

      // Accepted request ka actual booking abhi
      // available nahi hai to nayi request mat bhejo.
      final unresolvedAcceptance = requests.any((request) {
        return request['tripPlanId'] == id &&
            request['riderUserId'] == user &&
            request['requestStatus'] == 'Accepted' &&
            !bookings.any((booking) {
              return booking['requestId'] == request['requestId'] &&
                  booking['riderUserId'] == user &&
                  booking['tripPlanId'] == id;
            });
      });

      final hasPending = pendingRows.isNotEmpty || unresolvedAcceptance;

      final requestId = pendingRows.length == 1 && outgoingRequests.length == 1
          ? outgoingRequests.first['requestId'] as int
          : null;

      // ======================================
      // UPDATE SCREEN WITH ACTUAL STATE
      // ======================================

      setState(() {
        plan = data;

        booked = hasBooking;
        pending = hasPending;

        confirmedBooking = singleBooking;
        pendingRequestId = requestId;
        // Booking ya unresolved acceptance par doosri invitation accept nahi karni.
        incomingInvitations = hasBooking || unresolvedAcceptance
            ? []
            : incoming;
        if (!incomingInvitations.any(
          (row) => row['requestId'] == selectedInvitationId,
        )) {
          selectedInvitationId = incomingInvitations.isEmpty
              ? null
              : incomingInvitations.first['requestId'] as int;
        }

        checked = true;
        error = null;

        // Booking ya pending request ho to
        // previous matching results remove karo.
        if (!searching) {
          matchingVersion++;
          matches = [];
          matchesLoaded = false;

          matchingError = null;
          lastMatchingCheck = null;
        }
      });

      // Route preview background mein load hogi.
      if (routes.isEmpty) {
        loadRoute();
      }

      // ======================================
      // FIND COMPATIBLE RIDES
      // ======================================

      if (!searching) return;

      final last = lastMatchingCheck;

      final matchingDue =
          forceMatching ||
          last == null ||
          DateTime.now().difference(last).inSeconds >= 20;

      // Slow matching GET ki wajah se request/status polling block nahi karni.
      if (matchingDue && !matchingInFlight) {
        unawaited(loadMatchingRides(user, currentGeneration));
      }
    } catch (_) {
      if (sessionInvalid) {
        clearSessionData();
        return;
      }

      if (!validResponse(currentGeneration)) return;

      setState(() {
        checked = false;

        matchesLoaded = false;
        matches = [];

        confirmedBooking = null;
        pendingRequestId = null;
        incomingInvitations = [];
        selectedInvitationId = null;
        matchingVersion++;

        booked = false;
        pending = false;

        error =
            'Live updates unavailable. '
            'Checking again automatically.';
      });
    } finally {
      if (mounted) {
        setState(() {
          checking = false;
          if (statusRefreshQueued && visible) {
            statusRefreshQueued = false;
            scheduleRefresh();
          }
        });
      }
    }
  }

  // ==========================================
  // AUTOMATIC MATCHING SEARCH
  // ==========================================

  Future<void> loadMatchingRides(int user, int currentGeneration) async {
    if (matchingInFlight || !searching || !validResponse(currentGeneration)) {
      return;
    }

    matchingInFlight = true;
    final version = matchingVersion;
    lastMatchingCheck = DateTime.now();

    try {
      // Matching algorithm Flutter mein implement nahi karna.
      // Existing ASP.NET Core backend use karna.
      final result = await matching.findMatchingRides(id);

      await verifySession();

      if (!validResponse(currentGeneration) || version != matchingVersion) {
        return;
      }

      if (!searching) return;

      final raw = result['matches'];

      if (raw is! List) {
        throw StateError('Invalid matching response.');
      }

      // Sirf current trip aur authenticated rider
      // ke valid matching results consider karo.
      final records = raw.whereType<Map<String, dynamic>>().where((match) {
        return match['tripPlanId'] == id &&
            match['riderUserId'] == user &&
            JourneyState.validId(match['rideShareId']);
      }).toList();

      setState(() {
        // Refresh se pehle old list clear nahi karni.
        matches = records;

        matchesLoaded = true;
        matchingError = null;

        candidateLimitReached = result['candidateLimitReached'] == true;
      });
    } catch (_) {
      if (sessionInvalid) {
        if (mounted) clearSessionData();
        return;
      }

      if (!validResponse(currentGeneration) ||
          version != matchingVersion ||
          !searching) {
        return;
      }

      setState(() {
        matches = [];
        matchesLoaded = false;
        matchingError = 'Matching temporarily unavailable.';
      });
    } finally {
      matchingInFlight = false;
    }
  }

  // ==========================================
  // OPEN CHILD SCREEN
  // ==========================================

  Future<void> openPage(Widget screen) async {
    if (!visible || opening || checking) return;

    generation++;

    setState(() {
      opening = true;
    });

    stopUpdates();

    try {
      await verifySession();

      if (!mounted || !foreground) return;

      await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    } catch (_) {
      if (sessionInvalid) {
        clearSessionData();
      }
    } finally {
      if (mounted) {
        setState(() {
          opening = false;
          checked = false;
          matchesLoaded = false;
        });

        lastMatchingCheck = null;
        lastStatusCheck = null;

        // Child screen se return par latest
        // request aur booking state check karo.
        if (!sessionInvalid) {
          startUpdates();
        }
      }
    }
  }

  // ==========================================
  // EXISTING MATCHING AND REQUEST REVIEW
  // ==========================================

  Future<void> openMatches(Map<String, dynamic> match) async {
    // Sirf current list ki valid selected ride open karo.
    if (!canViewMatches ||
        !matches.contains(match) ||
        !JourneyState.validId(match['rideShareId'])) {
      return;
    }

    final seats = plan['requiredSeats'];

    if (seats is! int || seats <= 0) return;

    // Existing review screen ka constructor preserve karo.
    await openPage(
      RiderMatchingRidesScreen(
        tripPlanId: id,
        expectedSessionId: loadedSessionId,
        pickupText: plan['origin']?.toString() ?? '',
        destinationText: plan['destination']?.toString() ?? '',
        requiredSeats: seats,
        selectedRideId: match['rideShareId'] as int,
        pickupPoint: pickup,
        destinationPoint: destination,
        previewRoutes: routes,
      ),
    );
  }

  // ==========================================
  // RESUME EXISTING REQUEST
  // ==========================================

  Future<void> openResponse() async {
    final requestId = pendingRequestId;

    if (!checked || booked || !pending || requestId == null || error != null) {
      return;
    }

    await openPage(
      RiderRequestStatusScreen(
        requestId: requestId,
        expectedSessionId: loadedSessionId,
      ),
    );
  }

  // ==========================================
  // OPEN CONFIRMED JOURNEY
  // ==========================================

  Future<void> openJourney() async {
    final booking = confirmedBooking;

    if (!checked || error != null || !JourneyState.riderCanOpen(booking)) {
      return;
    }

    await openPage(
      RiderJourneyScreen(
        rideId: booking!['rideShareId'] as int,
        bookingId: booking['bookingId'] as int,
      ),
    );
  }

  // ==========================================
  // OPEN MY TRIPS
  // ==========================================

  void openTrips() {
    if (!mounted || opening || invitationBusy) return;

    final tab = checked && booked
        ? 2
        : checked && pending
        ? 1
        : 0;

    if (widget.fromMyTrips) {
      Navigator.pop(context, tab);
      return;
    }

    setState(() {
      opening = true;
    });

    stopUpdates();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => RiderMyTripsScreen(initialTab: tab)),
    );
  }

  // Search close karne se saved trip cancel nahi hogi.
  void leaveSearch() {
    if (!opening && !invitationBusy) {
      Navigator.maybePop(context);
    }
  }

  // ==========================================
  // FORMAT DISPLAY VALUES
  // ==========================================

  String valueText(dynamic value) {
    if (value == null) return 'Unavailable';

    final text = value.toString().trim();

    return text.isEmpty ? 'Unavailable' : text;
  }

  String formatAmount(dynamic amount) {
    if (amount is! num || !amount.isFinite || amount < 0) {
      return 'Unavailable';
    }

    return 'Rs. ${amount.toStringAsFixed(2)}';
  }

  String formatTime(dynamic value) {
    return JourneyState.displayBackendDateTime(value);
  }

  String formatKm(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) {
      return 'Unavailable';
    }

    return '${value.toStringAsFixed(1)} km';
  }

  // ==========================================
  // DYNAMIC SEARCH HEADING
  // ==========================================

  String get heading {
    if (sessionInvalid) {
      return 'Session unavailable';
    }

    if (error != null) {
      return 'Checking your trip';
    }

    if (!checked) {
      return 'Finding your ride';
    }

    if (booked) {
      return 'Your booking is ready';
    }

    if (hasIncoming) return 'Invitation received';
    if (pending) {
      return pendingRequestId != null
          ? 'Waiting for driver'
          : 'Response pending';
    }

    if (status == 'Cancelled') {
      return 'Trip cancelled';
    }

    if (status == 'Expired' || windowEnded) {
      return 'Search window ended';
    }

    if (!searching) {
      return 'Your saved trip';
    }

    if (matchingError != null) {
      return 'Matching unavailable';
    }

    if (!matchesLoaded) {
      return 'Finding your ride';
    }

    if (matches.isEmpty) {
      return 'No compatible rides yet';
    }

    return 'Matching rides';
  }

  String get subtitle {
    if (error != null) return error!;

    if (!checked) {
      return 'Checking your saved trip and ride options.';
    }

    if (booked) {
      return 'Your booking is available to view.';
    }

    if (hasIncoming) {
      return 'Review the journey and choose whether to confirm or decline.';
    }
    if (pending) {
      return pendingRequestId != null
          ? 'Your request has been sent to the driver.'
          : 'Checking your existing request or booking.';
    }

    if (!searching) {
      return 'Open My Trips to manage your saved trip.';
    }

    if (matchingError != null) {
      return 'We will check again automatically.';
    }

    if (!matchesLoaded) {
      return 'Looking for drivers travelling along your route.';
    }

    if (matches.isEmpty) {
      return 'We will continue searching while your '
          'travel window is active.';
    }

    return '${matches.length} compatible '
        '${matches.length == 1 ? 'ride' : 'rides'} found';
  }

  // ==========================================
  // REUSABLE UI COMPONENTS
  // ==========================================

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

  Widget locationRow(String name, dynamic value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 18),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(name),

                const SizedBox(height: 3),

                title(valueText(value), size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget detailRow(String name, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: label(name)),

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

  Widget primaryButton(String text, VoidCallback? action) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ==========================================
  // SAVED TRIP SUMMARY
  // ==========================================

  Widget buildTripSummary() {
    return card([
      title('Your trip'),

      const SizedBox(height: 8),

      locationRow('Pickup', plan['origin'], Icons.radio_button_unchecked),

      locationRow(
        'Destination',
        plan['destination'],
        Icons.location_on_outlined,
      ),

      const Divider(height: 24),

      detailRow('Ride mode', valueText(plan['tripMode'])),

      detailRow('Required seats', valueText(plan['requiredSeats'])),

      detailRow('Travel window ends', formatTime(plan['departureWindowEnd'])),
    ]);
  }

  // ==========================================
  // COMPACT OFFLINE ROUTE MAP
  // ==========================================

  Widget buildRoutePreview() {
    if (!checked || error != null || pickup == null || destination == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 190,

            child: IgnorePointer(
              child: AppOsmMap(
                key: ValueKey('trip-preview-$id'),

                currentLocation: null,
                pickupPoint: pickup,
                destination: destination,
                focusPoint: pickup,

                routes: routes,
                selectedRouteIndex: 0,

                onDestinationSelected: (_) {},
                onFindLocation: () async {},
              ),
            ),
          ),
        ),

        if (routes.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Route preview unavailable.',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ),
      ],
    );
  }

  // ==========================================
  // SEARCH WINDOW PROGRESS
  // ==========================================

  Widget buildSearchProgress() {
    return card([
      Row(
        children: [
          const Icon(Icons.access_time, color: accent, size: 19),

          const SizedBox(width: 8),

          Expanded(child: title('Travel window', size: 14)),
        ],
      ),

      const SizedBox(height: 10),
      label('Search valid until'),
      const SizedBox(height: 4),
      title(formatTime(expiry), size: 18),
      const SizedBox(height: 12),

      ClipRRect(
        borderRadius: BorderRadius.circular(6),

        child: LinearProgressIndicator(
          value: windowEnded ? 0.0 : progress,

          minHeight: 6,
          color: accent,
          backgroundColor: border,
        ),
      ),

      const SizedBox(height: 8),

      label('Searching automatically until the time above.'),
    ]);
  }

  // ==========================================
  // COMPACT MATCHING RIDE CARD
  // ==========================================

  Widget buildMatchCard(Map<String, dynamic> match) {
    final fare = match['fare'];
    final seats = plan['requiredSeats'];

    return card([
      Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.directions_car_outlined,
              color: accent,
              size: 25,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title('Compatible ride', size: 15),

                label(valueText(match['rideMode'])),
              ],
            ),
          ),

          const Text(
            'Compatible',
            style: TextStyle(
              color: green,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),

      const Divider(height: 24),

      locationRow('Pickup', match['riderOrigin'], Icons.radio_button_unchecked),

      locationRow(
        'Drop-off',
        match['riderDestination'],
        Icons.location_on_outlined,
      ),

      const Divider(height: 24),

      detailRow('Driver departure', formatTime(match['driverDepartureTime'])),

      detailRow('Estimated pickup', formatTime(match['estimatedPickupAt'])),

      detailRow('Shared distance', formatKm(match['sharedDistanceKm'])),

      const SizedBox(height: 10),

      // Fare backend se aati hai; Flutter sirf display karta hai.
      RiderFareBreakdownWidget(
        fare: fare is Map ? fare : null,
        requestedSeats: seats is int && seats > 0 ? seats : null,
        compact: true,
      ),
      const SizedBox(height: 12),

      // Har matching card se usi ride ki details open karo.
      primaryButton(
        'View Ride',
        canViewMatches ? () => openMatches(match) : null,
      ),
    ]);
  }

  // ==========================================
  // SEARCHING STATE
  // ==========================================

  Widget buildSearchingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: tint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, color: accent, size: 38),
          ),

          const SizedBox(height: 20),

          const CircularProgressIndicator(color: accent, strokeWidth: 3),

          const SizedBox(height: 14),

          label('Finding compatible routes...'),
        ],
      ),
    );
  }

  // ==========================================
  // NO MATCHING RIDES
  // ==========================================

  Widget buildEmptyState() {
    return card([
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              const Icon(
                Icons.directions_car_outlined,
                color: accent,
                size: 46,
              ),

              const SizedBox(height: 12),

              title('No suitable rides right now'),

              const SizedBox(height: 8),

              const Text(
                'Keep your trip active. New compatible '
                'rides will appear here automatically.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    ]);
  }

  // ==========================================
  // EXISTING REQUEST OR BOOKING
  // ==========================================

  // Accept/decline ke waqt parent refresh aur navigation rok do.
  void invitationActionChanged(bool busy) {
    if (!mounted) return;
    if (busy) generation++;
    setState(() => invitationBusy = busy);
    if (!busy) {
      lastStatusCheck = null;
      scheduleRefresh();
    }
  }

  Widget buildIncomingInvitation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (incomingInvitations.length > 1) ...[
          card([
            title('Choose an invitation'),
            const SizedBox(height: 8),
            for (final row in incomingInvitations)
              ListTile(
                contentPadding: EdgeInsets.zero,
                selected: selectedInvitationId == row['requestId'],
                title: Text("Ride #${row['rideShareId']}"),
                subtitle: Text(valueText(row['pickupLocation'])),
                trailing: Icon(
                  selectedInvitationId == row['requestId']
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                onTap: invitationBusy
                    ? null
                    : () {
                        setState(
                          () => selectedInvitationId = row['requestId'] as int,
                        );
                      },
              ),
          ]),
          const SizedBox(height: 12),
        ],
        // Wohi review widget reuse karo jo My Trips mein use hota hai.
        RiderInvitationDetailsScreen(
          key: ValueKey(selectedInvitationId),
          requestId: selectedInvitationId!,
          expectedSessionId: loadedSessionId,
          expectedTripPlanId: id,
          embedded: true,
          onActionBusyChanged: invitationActionChanged,
        ),
      ],
    );
  }

  Widget buildExistingJourney() {
    return card([
      Row(
        children: [
          Icon(
            booked ? Icons.check_circle_outline : Icons.hourglass_top,
            color: booked ? green : accent,
            size: 30,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title(booked ? 'Booking available' : 'Response pending'),

                const SizedBox(height: 4),

                label(
                  booked
                      ? 'Open your existing journey.'
                      : 'Review your existing request '
                            'or invitation before searching again.',
                ),
              ],
            ),
          ),
        ],
      ),
    ]);
  }

  // ==========================================
  // ERROR CARD
  // ==========================================

  Widget buildErrorCard(String message) {
    return card([
      const Icon(Icons.wifi_off, color: muted, size: 30),

      const SizedBox(height: 10),

      label(message),

      if (!sessionInvalid)
        TextButton(
          onPressed: checking ? null : () => refresh(forceMatching: true),
          child: const Text('Retry connection'),
        ),
    ]);
  }

  // ==========================================
  // MAIN SEARCH AND MATCHING CONTENT
  // ==========================================

  Widget buildContent() {
    if (sessionInvalid) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: buildErrorCard('Your session has changed. Reopen your trip.'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      children: [
        const Center(
          child: Text(
            'RIDER MODE',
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

        const SizedBox(height: 14),

        if (error != null)
          buildErrorCard(error!)
        else if (!checked)
          buildSearchingState()
        else ...[
          buildTripSummary(),

          if (searching) ...[
            const SizedBox(height: 12),

            buildRoutePreview(),

            const SizedBox(height: 12),

            buildSearchProgress(),
          ],

          const SizedBox(height: 14),

          if (hasIncoming)
            buildIncomingInvitation()
          else if (booked || pending)
            buildExistingJourney()
          else if (searching) ...[
            if (matchingError != null)
              buildErrorCard(matchingError!)
            else if (!matchesLoaded)
              buildSearchingState()
            else if (matches.isEmpty)
              buildEmptyState()
            else ...[
              // Actual matching records isi screen par.
              for (final match in matches)
                Padding(
                  key: ValueKey(match['rideShareId']),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: buildMatchCard(match),
                ),

              if (candidateLimitReached)
                label(
                  'Showing compatible rides found '
                  'in the current search.',
                ),
            ],
          ] else
            card([
              title('Search unavailable'),

              const SizedBox(height: 6),

              label('Manage your saved trip from My Trips.'),
            ]),
        ],
      ],
    );
  }

  // ==========================================
  // FIXED BOTTOM ACTION
  // ==========================================

  Widget buildFooter() {
    // Invitation ki confirmation aur decline actions inline review mein hain.
    if (hasIncoming || invitationBusy) return const SizedBox.shrink();
    final canOpenJourney =
        checked &&
        error == null &&
        booked &&
        JourneyState.riderCanOpen(confirmedBooking);
    final canOpenRequest =
        checked &&
        error == null &&
        pending &&
        !booked &&
        pendingRequestId != null;
    final disabled = checking || opening;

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sessionInvalid)
              primaryButton('Go Back', leaveSearch)
            else if (canOpenJourney)
              primaryButton(
                confirmedBooking?['bookingStatus'] == 'Completed'
                    ? 'View Journey Summary'
                    : 'View Journey',
                disabled ? null : openJourney,
              )
            else if (canOpenRequest) ...[
              primaryButton(
                'View Request Status',
                disabled ? null : openResponse,
              ),
              TextButton(
                onPressed: opening ? null : openTrips,
                child: const Text(
                  'View My Trips',
                  style: TextStyle(color: accent),
                ),
              ),
            ] else ...[
              primaryButton('View My Trips', opening ? null : openTrips),
              if (searching)
                TextButton(
                  onPressed: opening ? null : leaveSearch,
                  child: const Text(
                    'Close Search',
                    style: TextStyle(color: muted),
                  ),
                ),
            ],
          ],
        ),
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
            onPressed: opening || invitationBusy ? null : leaveSearch,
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

          // Manual refresh button ki zaroorat nahi.
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !invitationBusy,
      child: Scaffold(
        backgroundColor: page,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              buildHeader(),

              SizedBox(
                height: 3,
                child: !checked && checking && error == null
                    ? const LinearProgressIndicator(color: accent)
                    : null,
              ),

              Expanded(child: buildContent()),
            ],
          ),
        ),

        bottomNavigationBar: buildFooter(),
      ),
    );
  }
}
