import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';
import 'package:fyp/services/ride_request_service.dart';
import 'package:fyp/services/driver_matching_service.dart';
import 'package:fyp/services/ride_lifecycle_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/stopover.dart';

import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/driver_financial_summary_widget.dart';

import 'driverliveresponses.dart';
import 'driverridedetails.dart';
import 'driverjourney.dart';

class DriverRideReviewScreen extends StatefulWidget {
  // Journey draft shuru karne wali session ID
  final String expectedSessionId;
  final Map<String, dynamic> rideData;
  final String vehicleName;
  // Sirf UI display ke liye; backend payload mein groupName nahi bhejna.
  final String? groupName;
  final RouteOption selectedRoute;
  final LatLng pickupPoint;
  final LatLng destinationPoint;
  final List<Stopover> stopovers;
  final Map<int, String> preferenceNames;

  const DriverRideReviewScreen({
    super.key,
    required this.expectedSessionId,
    required this.rideData,
    required this.vehicleName,
    this.groupName,
    required this.selectedRoute,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.stopovers,
    required this.preferenceNames,
  });

  @override
  State<DriverRideReviewScreen> createState() => _DriverRideReviewScreenState();
}

class _DriverRideReviewScreenState extends State<DriverRideReviewScreen>
    with WidgetsBindingObserver {
  // ==========================================
  // HUMRAH COLORS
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

  late final rideService = DriverRideService(protectedApi: protectedApi);

  late final requestService = RideRequestService(protectedApi: protectedApi);

  late final matchingService = DriverMatchingService(
    protectedApi: protectedApi,
  );

  late final lifecycleService = RideLifecycleService(
    protectedApi: protectedApi,
  );

  // ==========================================
  // REVIEW STATE
  // ==========================================

  double? estimatedJourneyCost;

  // Backend se received complete fuel cost breakdown.
  Map<String, dynamic>? journeyCostEstimate;

  bool isCostLoading = true;
  bool isPublishing = false;
  bool publicationUncertain = false;
  bool needsReview = false;

  String? costError;
  String? errorMessage;

  // Same route list preserve karo.
  late final List<RouteOption> reviewRoutes = [widget.selectedRoute];

  // ==========================================
  // PUBLISHED RIDE STATE
  // ==========================================

  Map<String, dynamic>? publishedRide;
  Map<String, dynamic>? latestRide;
  Map<String, dynamic>? financialSummary;

  int? pendingRequests;
  int? matchingRiders;
  int? confirmedPassengers;

  bool matchesLimited = false;
  bool matchingAvailable = false;
  bool refreshingResponses = false;
  bool refreshingMatches = false;
  bool openingResponsePage = false;
  bool responsesRefreshQueued = false;
  bool foreground = true;
  bool sessionInvalid = false;

  String? waitingError;
  String? matchingError;
  String? requestError;
  String? loadedSessionId;

  // ==========================================
  // AUTOMATIC UPDATE STATE
  // ==========================================

  Timer? waitingTimer;
  Timer? eventTimer;

  VoidCallback? unsubscribeRealtime;

  DateTime? lastResponseCheck;
  DateTime? lastMatchingCheck;

  int generation = 0;

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  int? get publishedRideId {
    final id = publishedRide?['rideShareId'];

    return id is int && id > 0 ? id : null;
  }

  bool get isPublished => publishedRideId != null;

  String get rideStatus => latestRide?['rideStatus']?.toString() ?? '';

  bool get canPublish =>
      foreground &&
      !sessionInvalid &&
      !isPublishing &&
      !isPublished &&
      !publicationUncertain &&
      !needsReview &&
      !isCostLoading &&
      costError == null &&
      estimatedJourneyCost != null;

  bool get canRefreshWaiting =>
      mounted &&
      foreground &&
      isPublished &&
      !sessionInvalid &&
      !isPublishing &&
      !openingResponsePage &&
      ModalRoute.of(context)?.isCurrent == true;

  // Actual confirmed booking ke baad Manage Journey.
  bool get canManageJourney {
    if (waitingError != null || confirmedPassengers == null || sessionInvalid) {
      return false;
    }

    return rideStatus == 'InProgress' ||
        (rideStatus == 'Scheduled' && confirmedPassengers! > 0);
  }

  bool get terminalRide =>
      rideStatus == 'Completed' || rideStatus == 'Cancelled';

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    // Pehle wali planning session hi accept karo
    loadedSessionId = widget.expectedSessionId;

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && foreground) {
        loadEstimatedCost();
      }
    });
  }

  // ==========================================
  // SESSION VALIDATION
  // ==========================================

  Future<void> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      sessionInvalid = true;

      throw StateError('Session unavailable.');
    }

    loadedSessionId = id;
  }

  void invalidateSession() {
    if (!mounted) return;

    stopWaitingUpdates();

    setState(() {
      sessionInvalid = true;

      publishedRide = null;
      latestRide = null;
      financialSummary = null;

      pendingRequests = null;
      matchingRiders = null;
      confirmedPassengers = null;

      matchingAvailable = false;

      estimatedJourneyCost = null;
      journeyCostEstimate = null;

      errorMessage = 'Please reopen your ride.';
    });
  }

  // ==========================================
  // LOAD ESTIMATED JOURNEY COST
  // ==========================================

  Future<void> loadEstimatedCost() async {
    if (!mounted ||
        !foreground ||
        sessionInvalid ||
        isPublishing ||
        isPublished) {
      return;
    }

    setState(() {
      isCostLoading = true;
      costError = null;
      estimatedJourneyCost = null;
      journeyCostEstimate = null;
    });

    try {
      await verifySession();

      // Actual OSRM route ki distance backend ko do.
      final estimate = await rideService.estimateJourneyCostDetails(
        widget.selectedRoute.distanceKm,
      );

      final cost = (estimate['journeyCost'] as num).toDouble();

      await verifySession();

      if (!mounted) return;

      if (!cost.isFinite || cost < 0) {
        throw StateError('Invalid journey cost.');
      }

      setState(() {
        estimatedJourneyCost = cost;
        journeyCostEstimate = estimate;
      });
    } catch (_) {
      if (!mounted) return;

      if (sessionInvalid) {
        invalidateSession();
      } else {
        setState(() {
          costError = 'Unable to estimate journey cost.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isCostLoading = false;
        });
      }
    }
  }

  // ==========================================
  // PUBLISH RIDE
  // ==========================================

  Future<void> publishRide() async {
    if (!canPublish) return;

    // Scheduled ride ka departure dobara validate karo.
    if (widget.rideData['rideMode'] == 'Scheduled') {
      final departure = parseDate(widget.rideData['departureTime']);

      if (departure == null || !departure.isAfter(DateTime.now().toUtc())) {
        setState(() {
          needsReview = true;

          errorMessage =
              'Departure time has passed. '
              'Please select a new time.';
        });

        return;
      }
    }

    setState(() {
      isPublishing = true;
      errorMessage = null;
    });

    try {
      await verifySession();

      if (!mounted || !foreground) return;

      // Existing backend publication POST.
      final result = await rideService.publishRide(widget.rideData);

      await verifySession();

      if (!mounted) return;

      final id = result['rideShareId'];

      // Valid backend response ke baad success show karo.
      if (id is! int || id <= 0) {
        throw StateError('Publication could not be confirmed.');
      }

      setState(() {
        publishedRide = result;
        latestRide = result;
        financialSummary = null;

        pendingRequests = null;
        matchingRiders = null;
        confirmedPassengers = null;
      });
    } on RidePublishException catch (e) {
      if (!mounted) return;

      setState(() {
        needsReview = true;
        errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;

      if (sessionInvalid) {
        invalidateSession();
      } else {
        setState(() {
          publicationUncertain = true;

          errorMessage =
              'Publication could not be confirmed. '
              'Check My Rides before publishing again.';
        });
      }

      // Unknown POST result par duplicate ride create
      // karne ki koshish nahi karni.
    } finally {
      if (mounted) {
        setState(() {
          isPublishing = false;
        });

        if (isPublished) {
          startWaitingUpdates();
        }
      }
    }
  }

  // ==========================================
  // AUTOMATIC WAITING UPDATES
  // ==========================================

  void startWaitingUpdates() {
    waitingTimer?.cancel();

    if (!mounted || !foreground || !isPublished || sessionInvalid) {
      return;
    }

    // Shared SignalR connection reuse karo.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'RideRequests', 'Lifecycle'},
    );

    refreshWaiting();

    // SignalR unavailable ho to REST polling kaam karegi.
    waitingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (canRefreshWaiting) {
        refreshWaiting();
      }
    });
  }

  void scheduleRefresh() {
    if (!canRefreshWaiting) {
      return;
    }
    // Event ko busy GET ke darmiyan khona nahin; sirf aik follow-up read queue karo.
    responsesRefreshQueued = true;
    if (eventTimer != null) {
      return;
    }
    eventTimer = Timer(const Duration(milliseconds: 350), () {
      eventTimer = null;
      if (!canRefreshWaiting ||
          refreshingResponses ||
          !responsesRefreshQueued) {
        return;
      }
      responsesRefreshQueued = false;
      refreshWaiting();
    });
  }

  void stopWaitingUpdates() {
    waitingTimer?.cancel();
    waitingTimer = null;

    eventTimer?.cancel();
    eventTimer = null;

    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;
  }

  // ==========================================
  // VALIDATE RUNNING API RESPONSE
  // ==========================================

  bool validResponse(int currentGeneration) {
    return canRefreshWaiting && generation == currentGeneration;
  }

  // ==========================================
  // REFRESH RIDE AND CONFIRMED BOOKINGS
  // ==========================================

  Future<void> refreshWaiting() async {
    final id = publishedRideId;

    if (id == null || !canRefreshWaiting || refreshingResponses) {
      return;
    }

    refreshingResponses = true;
    lastResponseCheck = DateTime.now();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // 1. Latest ride details retrieve karo.
      final result = await rideService.getRideById(id);

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      if (result['rideShareId'] != id) {
        throw StateError('Invalid ride information.');
      }

      // 2. Actual lifecycle bookings retrieve karo.
      final lifecycle = await lifecycleService.getRideState(id);

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      if (lifecycle['rideShareId'] != id ||
          lifecycle['passengers'] is! List ||
          lifecycle['rideStatus'] != result['rideStatus']) {
        throw StateError('Journey state is being updated.');
      }

      final passengers = lifecycle['passengers'] as List;

      // Sirf actual active bookings count karo.
      final bookingIds = <int>{};

      for (final passenger in passengers) {
        if (passenger is! Map) continue;

        final bookingId = passenger['bookingId'];

        if (bookingId is int &&
            bookingId > 0 &&
            [
              'Confirmed',
              'Arrived',
              'PickedUp',
            ].contains(passenger['bookingStatus'])) {
          bookingIds.add(bookingId);
        }
      }

      final seats = result['availableSeats'];

      final departure = parseDate(result['departureTime']);

      final eligible =
          result['rideStatus'] == 'Scheduled' &&
          seats is int &&
          seats > 0 &&
          departure != null &&
          departure.isAfter(DateTime.now().toUtc());

      final versionChanged = latestRide?['rowVersion'] != result['rowVersion'];

      setState(() {
        latestRide = result;

        confirmedPassengers = bookingIds.length;

        matchingAvailable = eligible;

        waitingError = null;

        if (versionChanged) {
          financialSummary = null;
          lastMatchingCheck = null;
          matchingRiders = null;
        }

        if (!eligible) {
          matchingRiders = null;
          matchesLimited = false;
          matchingError = null;
        }
      });

      // Financial GET alag try mein rakho; failure se journey actions band nahi hongi.
      Map<String, dynamic>? finances;
      try {
        if (lifecycle['rowVersion'] != result['rowVersion']) {
          throw StateError('Ride is being updated.');
        }
        finances = await rideService.getFinancialSummary(id, rideState: result);
      } catch (_) {
        // Financial API error par purani amounts show nahi karni.
      }
      await verifySession();
      if (!validResponse(currentGeneration)) return;
      setState(() => financialSummary = finances);

      // 3. Incoming requests count retrieve karo.
      try {
        final requests = await requestService.getIncomingRequests(id);

        await verifySession();

        if (!validResponse(currentGeneration)) return;

        final count = requests.where((request) {
          return request['rideShareId'] == id &&
              request['requestType'] == 'RiderRequest' &&
              request['direction'] == 'Incoming' &&
              request['requestStatus'] == 'Pending';
        }).length;

        setState(() {
          pendingRequests = count;
          requestError = null;
        });
      } catch (_) {
        if (sessionInvalid) rethrow;

        if (!validResponse(currentGeneration)) return;

        setState(() {
          pendingRequests = null;

          requestError = 'Request updates temporarily unavailable.';
        });
      }
    } catch (_) {
      if (sessionInvalid) {
        invalidateSession();
        return;
      }

      if (!validResponse(currentGeneration)) return;

      setState(() {
        pendingRequests = null;
        matchingRiders = null;
        confirmedPassengers = null;

        matchingAvailable = false;

        financialSummary = null;

        waitingError =
            'Live updates unavailable. '
            'Checking again automatically.';
      });
    } finally {
      refreshingResponses = false;
      if (responsesRefreshQueued && canRefreshWaiting) {
        responsesRefreshQueued = false;
        scheduleRefresh();
      }
    }

    // Matching ko lifecycle update se alag rakho.
    if (validResponse(currentGeneration) && matchingAvailable) {
      refreshMatches();
    }
  }

  // ==========================================
  // AUTOMATIC MATCHING
  // ==========================================

  Future<void> refreshMatches() async {
    final id = publishedRideId;

    if (id == null ||
        !canRefreshWaiting ||
        !matchingAvailable ||
        refreshingMatches) {
      return;
    }

    final last = lastMatchingCheck;

    // OSRM matching har 5 seconds execute nahi karni.
    if (last != null && DateTime.now().difference(last).inSeconds < 20) {
      return;
    }

    refreshingMatches = true;
    lastMatchingCheck = DateTime.now();

    final currentGeneration = generation;
    final currentVersion = latestRide?['rowVersion'];

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      final result = await matchingService.findMatchingRiders(id);

      await verifySession();

      if (!validResponse(currentGeneration) ||
          !matchingAvailable ||
          latestRide?['rowVersion'] != currentVersion) {
        return;
      }

      final matches = result['matches'];

      if (matches is! List) {
        throw StateError('Invalid matching response.');
      }

      final count = matches.where((match) {
        return match is Map && match['rideShareId'] == id;
      }).length;

      setState(() {
        matchingRiders = count;

        matchesLimited = result['candidateLimitReached'] == true;

        matchingError = null;
      });
    } catch (_) {
      if (sessionInvalid) {
        invalidateSession();
        return;
      }

      if (!validResponse(currentGeneration)) return;

      setState(() {
        matchingRiders = null;
        matchesLimited = false;

        matchingError = 'Matching temporarily unavailable.';
      });
    } finally {
      refreshingMatches = false;
    }
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    foreground = state == AppLifecycleState.resumed;

    generation++;

    if (!foreground) {
      stopWaitingUpdates();

      setState(() {
        financialSummary = null;
        // Background se return par fresh state chahiye.
        confirmedPassengers = null;
        pendingRequests = null;
        matchingRiders = null;
        matchingAvailable = false;
      });

      lastMatchingCheck = null;
    } else if (isPublished) {
      startWaitingUpdates();
    } else if (estimatedJourneyCost == null &&
        !publicationUncertain &&
        !isPublishing &&
        !sessionInvalid) {
      loadEstimatedCost();
    }
  }

  @override
  void dispose() {
    generation++;

    stopWaitingUpdates();

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }

  // ==========================================
  // OPEN PUBLISHED RIDE PAGES
  // ==========================================

  Future<void> openPublishedPage(Widget page) async {
    if (!canRefreshWaiting || openingResponsePage) {
      return;
    }

    generation++;

    setState(() {
      openingResponsePage = true;
      financialSummary = null;
    });

    stopWaitingUpdates();

    try {
      await verifySession();

      if (!mounted || !foreground) return;

      await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    } catch (_) {
      if (sessionInvalid) {
        invalidateSession();
      }
    } finally {
      if (mounted) {
        setState(() {
          openingResponsePage = false;

          // Child screen se return par latest booking
          // information retrieve karni hai.
          confirmedPassengers = null;
          matchingAvailable = false;
          matchingRiders = null;
        });

        lastMatchingCheck = null;

        if (!sessionInvalid) {
          startWaitingUpdates();
        }
      }
    }
  }

  void openResponses() {
    final id = publishedRideId;

    if (id == null) return;

    openPublishedPage(DriverLiveResponsesScreen(rideId: id));
  }

  void openMatches() {
    final id = publishedRideId;

    if (id == null || !matchingAvailable) return;

    openPublishedPage(DriverLiveResponsesScreen(rideId: id, initialTab: 1));
  }

  void openJourney() {
    final id = publishedRideId;

    if (id == null || !canManageJourney) return;

    openPublishedPage(DriverJourneyScreen(rideId: id));
  }

  void openRideDetails() {
    final id = publishedRideId;

    if (id == null) return;

    openPublishedPage(DriverRideDetailsScreen(rideId: id));
  }

  // ==========================================
  // RETURN TO PREVIOUS FLOW
  // ==========================================

  void returnHome() {
    if (!mounted ||
        isPublishing ||
        openingResponsePage ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    // Existing parent navigation contract preserve karo.
    Navigator.pop(context, true);
  }

  void goBack() {
    if (!mounted || isPublishing || openingResponsePage) {
      return;
    }

    if (isPublished || publicationUncertain) {
      returnHome();
    } else {
      Navigator.pop(context);
    }
  }

  // ==========================================
  // FORMAT VALUES
  // ==========================================

  DateTime? parseDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) return null;

    if (date.isUtc) return date;

    // Existing backend timezone-less values UTC hain.
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  String formatDeparture(dynamic value) {
    final utc = parseDate(value);
    final isGroupRide = widget.rideData['groupScheduleId'] != null;
    final date = isGroupRide
        ? utc?.add(const Duration(hours: 5))
        : utc?.toLocal();

    if (date == null) return 'Not specified';

    final dateText = MaterialLocalizations.of(context).formatMediumDate(date);

    final timeText = TimeOfDay.fromDateTime(date).format(context);

    return '$dateText, $timeText${isGroupRide ? ' PKT' : ''}';
  }

  String get departureText {
    if (isPublished) {
      return formatDeparture(latestRide?['departureTime']);
    }

    if (widget.rideData['rideMode'] == 'Instant') {
      return 'Calculated when published';
    }

    return formatDeparture(widget.rideData['departureTime']);
  }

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

  String formatKm(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) {
      return 'Unavailable';
    }

    return '${value.toStringAsFixed(1)} km';
  }

  // ==========================================
  // REUSABLE UI COMPONENTS
  // ==========================================

  Widget title(String text, {double size = 16}) {
    return Text(
      text,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: ink),
    );
  }

  Widget label(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, color: muted, height: 1.4),
    );
  }

  Widget sectionCard(List<Widget> children) {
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

  Widget summaryRow(String name, String value) {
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
                fontSize: 13,
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget locationRow(String name, dynamic location, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: accent),

          const SizedBox(width: 10),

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
      ),
    );
  }

  Widget messageCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(10),
      ),

      child: Text(
        message,
        style: const TextStyle(color: Color(0xFFB94B39), fontSize: 13),
      ),
    );
  }

  // ==========================================
  // REVIEW ROUTE CARD
  // ==========================================

  Widget buildRouteCard() {
    final data = widget.rideData;

    return sectionCard([
      title('Journey route'),

      const SizedBox(height: 10),

      locationRow('Pickup', data['origin'], Icons.radio_button_unchecked),

      // Actual selected stopovers preserve karo.
      for (int i = 0; i < widget.stopovers.length; i++)
        locationRow(
          'Stopover ${i + 1}',
          widget.stopovers[i].name,
          Icons.more_vert,
        ),

      locationRow(
        'Destination',
        data['destination'],
        Icons.location_on_outlined,
      ),

      const SizedBox(height: 10),

      // Existing offline MapLibre route widget.
      SizedBox(
        height: 200,

        child: RouteMap(
          pickupPoint: widget.pickupPoint,
          destinationPoint: widget.destinationPoint,
          stopovers: widget.stopovers,
          routes: reviewRoutes,
          selectedRouteIndex: 0,
        ),
      ),

      const Divider(height: 24),

      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Distance'),

                title(formatKm(widget.selectedRoute.distanceKm), size: 20),
              ],
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Estimated duration'),

                title(
                  '${widget.selectedRoute.durationMinutes.round()} min',
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),

      const SizedBox(height: 8),

      summaryRow(
        'Allowed passenger detour',
        formatKm(data['detourToleranceKm']),
      ),
    ]);
  }

  // ==========================================
  // VEHICLE AND RIDE DETAILS
  // ==========================================

  String visibilityLabel(dynamic value) {
    if (value == 'GroupOnly') return 'Group Only';
    if (value == 'GroupFirst') return 'Group First';
    if (value == 'Public') return 'Public';
    return 'Not specified';
  }

  Widget buildRideDetails() {
    final data = widget.rideData;

    return sectionCard([
      Row(
        children: [
          const Icon(Icons.directions_car_outlined, color: accent, size: 32),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title(widget.vehicleName), label('Selected vehicle')],
            ),
          ),
        ],
      ),

      const Divider(height: 24),

      summaryRow('Available seats', valueText(data['availableSeats'])),

      summaryRow(
        'Luggage capacity',
        '${valueText(data['luggageCapacity'])} bag(s)',
      ),

      summaryRow('Ride mode', valueText(data['rideMode'])),

      summaryRow('Departure', departureText),

      summaryRow('Visibility', visibilityLabel(data['visibility'])),
      if (data['groupId'] != null)
        summaryRow('Group', widget.groupName ?? 'Group #${data['groupId']}'),
      if (data['groupScheduleId'] != null)
        summaryRow('Schedule ID', valueText(data['groupScheduleId'])),
      if (data['visibility'] == 'GroupFirst')
        const Text(
          'Group priority lasts 30 minutes after publication.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
    ]);
  }

  // ==========================================
  // PREFERENCE SUMMARY
  // ==========================================

  Widget buildPreferencesCard() {
    final raw = widget.rideData['preferences'];

    final preferences = raw is List ? raw.whereType<Map>().toList() : <Map>[];

    return sectionCard([
      title('Ride preferences'),

      const SizedBox(height: 10),

      if (preferences.isEmpty) label('No specific preferences selected.'),

      for (final preference in preferences)
        summaryRow(
          widget.preferenceNames[preference['preferenceId']] ?? 'Preference',

          '${preference['booleanValue'] == true ? 'Allowed' : 'Not allowed'}'
          '${preference['allowCompromise'] == true ? ' (Flexible)' : ' (Strict)'}',
        ),

      const SizedBox(height: 8),

      label('These preferences apply to your current ride.'),
    ]);
  }

  // ==========================================
  // ESTIMATED COST
  // ==========================================

  Widget buildCostCard() {
    final estimate = journeyCostEstimate;

    return sectionCard([
      title('Estimated journey cost'),

      const SizedBox(height: 12),

      if (isCostLoading)
        const Center(child: CircularProgressIndicator(color: accent))
      else if (costError != null) ...[
        label(costError!),

        TextButton(onPressed: loadEstimatedCost, child: const Text('Retry')),
      ] else
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(12),
          ),

          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: accent,
                size: 30,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label('Estimated expense travelling alone'),

                    const SizedBox(height: 4),

                    Text(
                      formatAmount(estimatedJourneyCost),
                      style: const TextStyle(
                        color: accent,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

      // Sirf verified backend response ki breakdown show karo.
      if (!isCostLoading && costError == null && estimate != null) ...[
        const Divider(height: 24),

        summaryRow('Route distance', formatKm(estimate['distanceKm'])),

        summaryRow(
          'Fuel price',
          '${formatAmount(estimate['fuelPricePerLiter'])}/L',
        ),

        summaryRow(
          'Configured fuel average',
          '${(estimate['fuelEfficiencyKmPerLiter'] as num).toStringAsFixed(2)} km/L',
        ),

        summaryRow(
          'Estimated fuel required',
          '${(estimate['estimatedFuelLiters'] as num).toStringAsFixed(2)} L',
        ),

        const SizedBox(height: 8),

        label('Fuel average is the configured HumRah default.'),
      ],

      const SizedBox(height: 12),

      label(
        'Passenger contributions depend on their '
        'shared travel segments.',
      ),
    ]);
  }

  // ==========================================
  // REVIEW CONTENT
  // ==========================================

  Widget buildReviewContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        title('Review your ride', size: 23),

        const SizedBox(height: 5),

        label('Check your journey details before publishing.'),

        const SizedBox(height: 16),

        if (errorMessage != null) ...[
          messageCard(errorMessage!),

          const SizedBox(height: 12),
        ],

        buildRouteCard(),

        const SizedBox(height: 12),

        buildRideDetails(),

        const SizedBox(height: 12),

        buildPreferencesCard(),

        const SizedBox(height: 12),

        buildCostCard(),
      ],
    );
  }

  // ==========================================
  // PUBLISHING CONTENT
  // ==========================================

  Widget buildPublishingContent() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),

      child: Column(
        children: [
          CircularProgressIndicator(color: accent, strokeWidth: 3),

          SizedBox(height: 24),

          Text(
            'Publishing your ride...',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Preparing your ride for eligible passengers.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PUBLISHED HEADING
  // ==========================================

  String get publishedHeading {
    if (rideStatus == 'Cancelled') {
      return 'Ride cancelled';
    }

    if (rideStatus == 'Completed') {
      return 'Journey completed!';
    }

    if (rideStatus == 'InProgress') {
      return 'Your ride is in progress';
    }

    if (canManageJourney) {
      return 'Passenger confirmed!';
    }

    return 'Your ride is published!';
  }

  String get publishedSubtitle {
    if (rideStatus == 'Cancelled') {
      return 'This journey is no longer active.';
    }

    if (rideStatus == 'Completed') {
      return 'View your completed journey details.';
    }

    if (rideStatus == 'InProgress') {
      return 'Continue managing your active journey.';
    }

    if (canManageJourney) {
      return 'Manage your confirmed passenger bookings.';
    }

    return 'Your ride is available to eligible riders.';
  }

  String get publishedStatus {
    switch (rideStatus) {
      case 'Scheduled':
        return 'Published';

      case 'InProgress':
        return 'In progress';

      default:
        return rideStatus.isEmpty ? 'Unavailable' : rideStatus;
    }
  }

  // ==========================================
  // PUBLISHED JOURNEY SUMMARY
  // ==========================================

  Widget buildPublishedSummary() {
    final data = latestRide ?? publishedRide!;

    return sectionCard([
      Row(
        children: [
          Expanded(child: title('Your journey')),

          Text(
            publishedStatus,
            style: TextStyle(
              color: rideStatus == 'Cancelled'
                  ? Colors.red.shade700
                  : rideStatus == 'Completed'
                  ? green
                  : accent,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),

      const SizedBox(height: 10),

      locationRow('From', data['origin'], Icons.radio_button_unchecked),

      locationRow(
        'Destination',
        data['destination'],
        Icons.location_on_outlined,
      ),

      const Divider(height: 24),

      summaryRow('Departure', formatDeparture(data['departureTime'])),

      summaryRow('Available seats', valueText(data['availableSeats'])),

      summaryRow('Vehicle', widget.vehicleName),
      summaryRow('Visibility', visibilityLabel(data['visibility'])),
      if (data['groupId'] != null)
        summaryRow('Group', widget.groupName ?? 'Group #${data['groupId']}'),
    ]);
  }

  // ==========================================
  // LIVE RESPONSE METRIC
  // ==========================================

  Widget responseMetric(
    String name,
    int? count,
    VoidCallback? action, {
    bool confirmed = false,
  }) {
    final highlighted = confirmed && count != null && count > 0;

    return Expanded(
      child: Material(
        color: highlighted ? const Color(0xFFE4F3E8) : pageColor,

        borderRadius: BorderRadius.circular(10),

        child: InkWell(
          borderRadius: BorderRadius.circular(10),

          onTap: openingResponsePage || !foreground || sessionInvalid
              ? null
              : action,

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),

            child: Column(
              children: [
                Text(
                  count?.toString() ?? '—',
                  style: TextStyle(
                    color: highlighted ? green : accent,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // LIVE RESPONSES CARD
  // ==========================================

  Widget buildResponsesCard() {
    return sectionCard([
      title('Ride responses'),

      const SizedBox(height: 14),

      Row(
        children: [
          responseMetric('Requests', pendingRequests, openResponses),

          const SizedBox(width: 7),

          responseMetric(
            'Matches',
            matchingRiders,
            matchingAvailable ? openMatches : null,
          ),

          const SizedBox(width: 7),

          responseMetric(
            'Confirmed',
            confirmedPassengers,
            canManageJourney ? openJourney : null,
            confirmed: true,
          ),
        ],
      ),

      const SizedBox(height: 12),

      if (waitingError != null)
        label(waitingError!)
      else if (canManageJourney)
        label('You can manage your journey now.')
      else if (rideStatus == 'Scheduled')
        label('Checking for new responses automatically.')
      else
        label('View the latest ride responses.'),

      if (requestError != null) ...[
        const SizedBox(height: 6),
        label(requestError!),
      ],

      if (matchingError != null) ...[
        const SizedBox(height: 6),
        label(matchingError!),
      ],

      if (matchesLimited) ...[
        const SizedBox(height: 6),
        label('Showing matches found in the current search.'),
      ],
    ]);
  }

  // ==========================================
  // SUCCESSFULLY PUBLISHED CONTENT
  // ==========================================

  Widget buildSuccessContent() {
    final cancelled = rideStatus == 'Cancelled';

    return Column(
      children: [
        const SizedBox(height: 10),

        Container(
          width: 66,
          height: 66,

          decoration: BoxDecoration(
            color: cancelled
                ? const Color(0xFFFFEBEE)
                : const Color(0xFFE4F3E8),
            shape: BoxShape.circle,
          ),

          child: Icon(
            cancelled ? Icons.cancel_outlined : Icons.check_circle_outline,

            color: cancelled ? Colors.red : green,
            size: 43,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          publishedHeading,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: ink,
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          publishedSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted, fontSize: 13),
        ),

        const SizedBox(height: 20),

        buildPublishedSummary(),

        const SizedBox(height: 12),

        DriverFinancialSummaryWidget(
          summary: foreground && !openingResponsePage && waitingError == null
              ? financialSummary
              : null,
        ),

        if (!terminalRide) ...[
          const SizedBox(height: 12),

          buildResponsesCard(),
        ],

        const SizedBox(height: 12),
      ],
    );
  }

  // ==========================================
  // FIXED FOOTER
  // ==========================================

  Widget buildBottomButton() {
    if (sessionInvalid) {
      return AppButton(
        title: 'Go Back',
        height: 50,
        borderRadius: 12,
        onPressed: goBack,
      );
    }

    // Published ride ke actions.
    if (isPublished) {
      final disabled = openingResponsePage || !foreground;

      return Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            AppButton(
              title: terminalRide
                  ? 'View Ride Details'
                  : canManageJourney
                  ? (rideStatus == 'InProgress'
                        ? 'Continue Journey'
                        : 'Manage Journey')
                  : 'View Live Responses',

              height: 50,
              borderRadius: 12,

              onPressed: disabled
                  ? null
                  : terminalRide
                  ? openRideDetails
                  : canManageJourney
                  ? openJourney
                  : openResponses,
            ),

            if (canManageJourney)
              SizedBox(
                width: double.infinity,

                child: TextButton(
                  onPressed: disabled ? null : openResponses,

                  child: const Text(
                    'View Live Responses',
                    style: TextStyle(color: accent),
                  ),
                ),
              ),

            if (!terminalRide)
              SizedBox(
                width: double.infinity,

                child: TextButton(
                  onPressed: disabled ? null : openRideDetails,

                  child: const Text(
                    'View Ride Details',
                    style: TextStyle(color: ink),
                  ),
                ),
              ),

            if (terminalRide)
              TextButton(
                onPressed: disabled ? null : returnHome,

                child: const Text('Done'),
              ),
          ],
        ),
      );
    }

    // Publication uncertain ho to duplicate POST block karo.
    if (publicationUncertain) {
      return AppButton(
        title: 'Return to Home',
        height: 50,
        borderRadius: 12,
        onPressed: returnHome,
      );
    }

    if (needsReview) {
      return AppButton(
        title: 'Go Back and Review',
        height: 50,
        borderRadius: 12,
        onPressed: goBack,
      );
    }

    return AppButton(
      title: 'Publish Ride',
      height: 54,
      borderRadius: 12,

      onPressed: canPublish ? publishRide : null,
    );
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop:
          !isPublishing &&
          !isPublished &&
          !publicationUncertain &&
          !openingResponsePage,

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop &&
            !isPublishing &&
            !openingResponsePage &&
            (isPublished || publicationUncertain)) {
          returnHome();
        }
      },

      child: Scaffold(
        backgroundColor: pageColor,

        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),

                child: HumRahTopBar(
                  showBackButton: true,
                  safetyIconOnly: true,
                  onMenuTap: goBack,

                  onSafetyTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Safety features coming later'),
                      ),
                    );
                  },
                ),
              ),

              // Background refresh par loader nahi dikhana.
              SizedBox(
                height: 3,

                child: isPublishing
                    ? const LinearProgressIndicator(color: accent)
                    : null,
              ),

              Expanded(
                child: sessionInvalid
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Session unavailable. '
                            'Please reopen your ride.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),

                        child: isPublishing
                            ? buildPublishingContent()
                            : isPublished
                            ? buildSuccessContent()
                            : buildReviewContent(),
                      ),
              ),

              if (!isPublishing)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),

                  child: buildBottomButton(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
