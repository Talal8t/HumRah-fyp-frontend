import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/route_result.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/journey_map_data_service.dart';

import 'package:fyp/widgets/offline_map.dart';

class JourneyLiveMap extends StatefulWidget {
  final int rideId;
  final int? bookingId;
  final bool driverMode;
  final bool enabled;

  const JourneyLiveMap({
    super.key,
    required this.rideId,
    required this.driverMode,
    this.bookingId,
    this.enabled = true,
  });

  @override
  State<JourneyLiveMap> createState() => _JourneyLiveMapState();
}

class _JourneyLiveMapState extends State<JourneyLiveMap>
    with WidgetsBindingObserver {
  // ==========================================
  // COLORS
  // ==========================================

  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const accent = Color(0xFFE86A2A);
  static const green = Color(0xFF278347);
  static const blue = Color(0xFF2563EB);
  static const border = Color(0xFFDED8D0);
  static const pageColor = Color(0xFFF6F4F0);
  static const softOrange = Color(0xFFFCEDE3);

  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  JourneyMapDataService? trackingData;
  JourneyMapDataService? navigationData;

  JourneyMapDataService createDataService() {
    return JourneyMapDataService(protectedApi: protectedApi);
  }

  // ==========================================
  // SCREEN STATE
  // ==========================================

  Timer? timer;
  VoidCallback? unsubscribeRealtime;

  bool foreground = true;
  bool isReading = false;
  bool refreshQueued = false;
  bool wasVisible = false;
  bool sessionInvalid = false;

  int generation = 0;

  String? sessionId;
  String? trackingError;

  DateTime? lastTrackingCheck;
  DateTime? lastNavigationCheck;

  // ==========================================
  // MAP STATE
  // ==========================================

  List<RouteOption> displayedRoutes = [];

  List<OfflineMapMarker> displayedMarkers = [];

  LatLng? mapCenter;
  LatLng? ownLocation;

  String? instruction;
  double? maneuverMeters;
  double? remainingKm;
  int? remainingMinutes;

  String mapStatus = 'Checking live locations...';

  // Passenger marker labels stable rakhne ke liye.
  final Map<int, int> passengerLabels = {};

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  bool get visible =>
      mounted &&
      foreground &&
      widget.enabled &&
      (widget.driverMode ||
          (widget.bookingId != null && widget.bookingId! > 0)) &&
      ModalRoute.of(context)?.isCurrent == true;

  bool get hasLocations => displayedMarkers.isNotEmpty;

  bool get hasGuidance =>
      widget.driverMode &&
      (instruction != null || remainingKm != null || remainingMinutes != null);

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
  // AUTOMATIC MAP UPDATES
  // ==========================================

  void startReading() {
    timer?.cancel();
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((_) {
      if (visible) refreshData();
    }, resources: {'Tracking', 'Navigation', 'Lifecycle'});

    if (!mounted || !foreground || !widget.enabled) {
      return;
    }

    checkUpdates();

    // Har second GPS freshness check karo.
    // Har second backend API call nahi karni.
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      checkUpdates();
    });
  }

  void checkUpdates() {
    if (!mounted) return;

    if (!visible) {
      // Hidden screen par private map data remove karo.
      if (wasVisible) {
        wasVisible = false;

        setState(() {
          resetMapData();
        });
      }

      return;
    }

    if (!wasVisible) {
      wasVisible = true;

      lastTrackingCheck = null;
      lastNavigationCheck = null;
    }

    // GPS expired ho jaye to marker remove karo.
    updateMap();

    if (sessionInvalid) return;

    final now = DateTime.now();

    final trackingDue =
        lastTrackingCheck == null ||
        now.difference(lastTrackingCheck!).inSeconds >= 5;

    if (trackingDue && !isReading) {
      refreshData();
    }
  }

  // ==========================================
  // VALIDATE REQUEST
  // ==========================================

  bool validResponse(int currentGeneration) {
    return visible && currentGeneration == generation;
  }

  // ==========================================
  // VERIFY SESSION
  // ==========================================

  Future<void> verifySession() async {
    final currentSession = await session.getSessionId();

    if (currentSession == null) {
      if (sessionId != null) {
        sessionInvalid = true;
      }

      throw StateError('Session unavailable.');
    }

    if (sessionId != null && sessionId != currentSession) {
      sessionInvalid = true;

      throw StateError('Session changed.');
    }

    sessionId = currentSession;
  }

  // ==========================================
  // REFRESH LIVE JOURNEY DATA
  // ==========================================

  Future<void> refreshData() async {
    if (!visible || sessionInvalid) return;
    if (isReading) {
      refreshQueued = true;
      return;
    }

    isReading = true;

    lastTrackingCheck = DateTime.now();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) {
        return;
      }

      // ======================================
      // LOAD AUTHORIZED GPS LOCATIONS
      // ======================================

      final latestTracking = createDataService();

      await latestTracking.loadTracking(widget.rideId);

      if (!validResponse(currentGeneration)) {
        latestTracking.dispose();
        return;
      }

      await verifySession();

      if (!validResponse(currentGeneration)) {
        latestTracking.dispose();
        return;
      }

      trackingData?.dispose();

      trackingData = latestTracking;

      trackingError = null;

      // ======================================
      // TERMINAL RIDE
      // ======================================

      if (!latestTracking.isActiveRide) {
        navigationData?.dispose();
        navigationData = null;

        // Polling interval reset nahi karna.
        // Completed ride par live markers remove karo.
        updateMap();

        return;
      }

      // ======================================
      // DRIVER NAVIGATION
      // ======================================

      final rideStatus = latestTracking.trackingData?['rideStatus'];

      final canProcessNavigation =
          widget.driverMode &&
          rideStatus == 'InProgress' &&
          latestTracking.driverLocation != null;

      if (!canProcessNavigation) {
        navigationData?.dispose();

        navigationData = null;
      }

      // GPS locations pehle display karo.
      updateMap();

      final navigationDue =
          lastNavigationCheck == null ||
          DateTime.now().difference(lastNavigationCheck!).inSeconds >= 10;

      // Driver-only navigation processing.
      if (canProcessNavigation &&
          navigationDue &&
          validResponse(currentGeneration)) {
        lastNavigationCheck = DateTime.now();

        try {
          final latestNavigation = createDataService();

          await latestNavigation.loadDriverNavigation(widget.rideId);

          if (!validResponse(currentGeneration)) {
            latestNavigation.dispose();
            return;
          }

          await verifySession();

          if (!validResponse(currentGeneration)) {
            latestNavigation.dispose();
            return;
          }

          navigationData?.dispose();

          navigationData = latestNavigation;
        } catch (_) {
          if (!validResponse(currentGeneration)) {
            return;
          }

          navigationData?.dispose();
          navigationData = null;

          // Session change ho to tracking bhi remove karo.
          if (sessionInvalid) {
            rethrow;
          }
        }
      }

      if (validResponse(currentGeneration)) {
        updateMap();
      }
    } catch (_) {
      if (!validResponse(currentGeneration)) {
        return;
      }

      // Failed read par old private GPS data show nahi karna.
      trackingData?.dispose();
      navigationData?.dispose();

      trackingData = null;
      navigationData = null;

      // Last request ka time preserve karo taake
      // connection failure par har second request na jaye.
      trackingError = sessionInvalid
          ? 'Please reopen your journey.'
          : 'Connection interrupted. Reconnecting...';

      updateMap();
    } finally {
      isReading = false;
      if (refreshQueued && visible && !sessionInvalid) {
        refreshQueued = false;
        refreshData();
      }
    }
  }

  // ==========================================
  // COMPARE MAP ROUTES
  // ==========================================

  bool sameRoutes(List<RouteOption> oldRoutes, List<RouteOption> newRoutes) {
    if (oldRoutes.length != newRoutes.length) {
      return false;
    }

    for (int i = 0; i < oldRoutes.length; i++) {
      if (!listEquals(oldRoutes[i].coordinates, newRoutes[i].coordinates)) {
        return false;
      }
    }

    return true;
  }

  // ==========================================
  // COMPARE MAP MARKERS
  // ==========================================

  bool sameMarkers(
    List<OfflineMapMarker> oldMarkers,
    List<OfflineMapMarker> newMarkers,
  ) {
    if (oldMarkers.length != newMarkers.length) {
      return false;
    }

    for (int i = 0; i < oldMarkers.length; i++) {
      final oldMarker = oldMarkers[i];
      final newMarker = newMarkers[i];

      if (oldMarker.point != newMarker.point ||
          oldMarker.color != newMarker.color ||
          oldMarker.label != newMarker.label) {
        return false;
      }
    }

    return true;
  }

  // ==========================================
  // PREPARE MAP DATA
  // ==========================================

  void updateMap() {
    if (!mounted || !visible) return;

    final tracking = sessionInvalid ? null : trackingData;

    final navigation = sessionInvalid ? null : navigationData;

    final markers = <OfflineMapMarker>[];
    final routes = <RouteOption>[];

    LatLng? currentLocation;

    String? nextInstruction;
    double? nextDistance;
    double? distanceKm;
    int? drivingMinutes;

    // ======================================
    // DRIVER MARKER
    // ======================================

    final driverLocation = tracking?.driverLocation;

    if (driverLocation != null) {
      markers.add(
        OfflineMapMarker(point: driverLocation, color: '#E86A2A', label: 'D'),
      );

      if (widget.driverMode) {
        currentLocation = driverLocation;
      }
    }

    // ======================================
    // PASSENGER MARKERS
    // ======================================

    final passengers = tracking?.passengerLocations ?? <int, LatLng>{};

    if (widget.driverMode) {
      final bookingIds = passengers.keys.toList()..sort();

      for (final bookingId in bookingIds) {
        // Marker number seat number nahi hai.
        // Same booking ka label stable rakho.
        final number = passengerLabels.putIfAbsent(
          bookingId,
          () => passengerLabels.length + 1,
        );

        markers.add(
          OfflineMapMarker(
            point: passengers[bookingId]!,
            color: '#16A34A',
            label: 'R$number',
          ),
        );
      }
    } else {
      // Rider ko sirf uski apni booking
      // ki shared location show karni hai.
      final riderLocation = passengers[widget.bookingId];

      if (riderLocation != null) {
        markers.add(
          OfflineMapMarker(point: riderLocation, color: '#16A34A', label: 'R'),
        );

        currentLocation = riderLocation;
      }
    }

    // ======================================
    // ACTUAL OSRM ROUTE
    // ======================================

    if (widget.driverMode &&
        driverLocation != null &&
        navigation?.hasUsableNavigation == true) {
      final route = navigation?.routeOption;

      if (route != null) {
        routes.add(route);
      }

      nextInstruction = navigation?.instruction;

      nextDistance = navigation?.nextManeuverMeters;

      distanceKm = navigation?.remainingDistanceKm;

      drivingMinutes = navigation?.remainingMinutes;
    }

    // ======================================
    // MAP STATUS
    // ======================================

    final String nextStatus;

    if (sessionInvalid) {
      nextStatus = 'Journey session unavailable';
    } else if (trackingError != null) {
      nextStatus = trackingError!;
    } else if (tracking != null && !tracking.isActiveRide) {
      nextStatus = 'Live journey has ended';
    } else if (tracking == null) {
      nextStatus = 'Checking live locations...';
    } else {
      // Missing participant ko sharing off assume nahi karna.
      final data = tracking.trackingData;
      final driver = data?['driver'];
      final driverSharing = driver is Map
          ? driver['locationSharingEnabled']
          : null;
      final scheduled = data?['rideStatus'] == 'Scheduled';

      if (widget.driverMode) {
        final ownStatus = driverLocation != null
            ? 'Your live location is available.'
            : driverSharing == false
            ? 'Your location sharing is off.'
            : driverSharing == true
            ? 'Waiting for your GPS update.'
            : 'Your live location is not available.';
        final raw = data?['riders'];
        final waiting =
            raw is List &&
            raw.any(
              (rider) =>
                  rider is Map && rider['locationSharingEnabled'] == true,
            );
        final passengerStatus = passengers.isNotEmpty
            ? '${passengers.length} passenger location(s) available.'
            : waiting
            ? 'Waiting for shared passenger GPS updates.'
            : 'No shared passenger locations available.';
        nextStatus = '$ownStatus\n$passengerStatus';
      } else {
        final driverStatus = scheduled
            ? 'Waiting for driver to start the ride.'
            : driverLocation != null
            ? 'Driver location is available.'
            : driverSharing == false
            ? 'Driver location sharing is off.'
            : driverSharing == true
            ? 'Waiting for driver GPS update.'
            : 'Driver live location is not available.';
        final raw = data?['riders'];
        dynamic ownSharing;
        if (raw is List) {
          for (final rider in raw) {
            if (rider is Map && rider['bookingId'] == widget.bookingId) {
              ownSharing = rider['locationSharingEnabled'];
              break;
            }
          }
        }
        final ownStatus = currentLocation != null
            ? 'Your live location is available.'
            : ownSharing == false
            ? 'Your location sharing is off.'
            : ownSharing == true
            ? 'Waiting for your GPS update.'
            : 'Your live location is not available.';
        nextStatus = '$driverStatus\n$ownStatus';
      }
    }

    final routeChanged = !sameRoutes(displayedRoutes, routes);

    final markersChanged = !sameMarkers(displayedMarkers, markers);

    final guidanceChanged =
        instruction != nextInstruction ||
        maneuverMeters != nextDistance ||
        remainingKm != distanceKm ||
        remainingMinutes != drivingMinutes;

    // Kuch change nahi hua to rebuild bhi nahi karna.
    if (!routeChanged &&
        !markersChanged &&
        ownLocation == currentLocation &&
        !guidanceChanged &&
        mapStatus == nextStatus) {
      return;
    }

    setState(() {
      // Route geometry same ho to same list preserve karo.
      if (routeChanged) {
        displayedRoutes = routes;
      }

      if (markersChanged) {
        displayedMarkers = markers;
      }

      ownLocation = currentLocation;

      instruction = nextInstruction;
      maneuverMeters = nextDistance;
      remainingKm = distanceKm;
      remainingMinutes = drivingMinutes;

      mapStatus = nextStatus;

      if (markers.isEmpty && routes.isEmpty) {
        mapCenter = null;
      } else {
        // Initial map center actual location se lena hai.
        // Fake default coordinate ko live GPS nahi dikhana.
        mapCenter ??=
            currentLocation ??
            driverLocation ??
            (routes.isNotEmpty
                ? routes.first.coordinates.first
                : markers.first.point);
      }
    });
  }

  // ==========================================
  // RESET PRIVATE MAP DATA
  // ==========================================

  void resetMapData() {
    generation++;

    trackingData?.dispose();
    navigationData?.dispose();

    trackingData = null;
    navigationData = null;

    trackingError = null;

    lastTrackingCheck = null;
    lastNavigationCheck = null;

    displayedRoutes = [];
    displayedMarkers = [];

    mapCenter = null;
    ownLocation = null;

    instruction = null;
    maneuverMeters = null;
    remainingKm = null;
    remainingMinutes = null;

    mapStatus = 'Checking live locations...';
  }

  // ==========================================
  // PARENT WIDGET CHANGES
  // ==========================================

  @override
  void didUpdateWidget(covariant JourneyLiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    final journeyChanged =
        oldWidget.rideId != widget.rideId ||
        oldWidget.bookingId != widget.bookingId ||
        oldWidget.driverMode != widget.driverMode;

    if (journeyChanged || oldWidget.enabled != widget.enabled) {
      timer?.cancel();

      resetMapData();

      wasVisible = false;

      if (journeyChanged) {
        passengerLabels.clear();
      }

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
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    foreground = state == AppLifecycleState.resumed;

    if (!foreground) {
      timer?.cancel();

      timer = null;

      wasVisible = false;

      setState(() {
        resetMapData();
      });
    } else {
      setState(() {});

      startReading();
    }
  }

  // ==========================================
  // CLEANUP
  // ==========================================

  @override
  void dispose() {
    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;
    generation++;

    timer?.cancel();

    trackingData?.dispose();
    navigationData?.dispose();

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }

  // ==========================================
  // FORMAT MANEUVER DISTANCE
  // ==========================================

  String formatMeters(double? meters) {
    if (meters == null) {
      return 'Unavailable';
    }

    if (meters < 1000) {
      return '${meters.round()} m';
    }

    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  // ==========================================
  // COMPACT MAP HEADER
  // ==========================================

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Live journey',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),

          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: hasLocations ? green : muted,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 5),

          Text(
            hasLocations ? 'Location available' : 'No live GPS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: hasLocations ? green : muted,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MAP PLACEHOLDER
  // ==========================================

  Widget buildPlaceholder() {
    return Container(
      constraints: const BoxConstraints(minHeight: 224),
      width: double.infinity,
      color: pageColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_searching, size: 34, color: accent),

          const SizedBox(height: 12),

          Text(
            mapStatus,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (trackingError == null &&
              !sessionInvalid &&
              trackingData?.isActiveRide != false) ...[
            const SizedBox(height: 6),

            const Text(
              'Use the location sharing control below to share your own GPS.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // ACTUAL OFFLINE MAP
  // ==========================================

  Widget buildMap() {
    if (mapCenter == null) {
      return buildPlaceholder();
    }

    return SizedBox(
      height: 224,
      width: double.infinity,

      child: OfflineMap(
        // GPS change par map ki key change nahi karni.
        key: ValueKey('journey-${widget.rideId}-${widget.bookingId}'),

        center: mapCenter!,

        zoom: 14,

        // Existing map ka current location button.
        currentLocation: ownLocation,

        // Actual backend navigation route.
        routes: displayedRoutes,

        selectedRouteIndex: 0,

        // Driver aur authorized passenger markers.
        markers: displayedMarkers,
      ),
    );
  }

  // ==========================================
  // LEGEND ITEM
  // ==========================================

  Widget legendItem(String text, Color color, {bool isRoute = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isRoute ? 15 : 8,
          height: isRoute ? 3 : 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
          ),
        ),

        const SizedBox(width: 5),

        Text(text, style: const TextStyle(color: muted, fontSize: 11)),
      ],
    );
  }

  // ==========================================
  // COMPACT MAP LEGEND
  // ==========================================

  Widget buildLegend() {
    if (mapCenter == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(10),
      child: Center(
        child: Wrap(
          spacing: 14,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            legendItem('Driver', accent),

            legendItem(
              widget.driverMode ? 'Passenger' : 'Your location',
              green,
            ),

            if (displayedRoutes.isNotEmpty)
              legendItem('Route', blue, isRoute: true),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // NAVIGATION METRIC
  // ==========================================

  Widget metric(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: ink,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            label,
            style: const TextStyle(color: muted, fontSize: 12, height: 1.3),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // COMPACT DRIVER NAVIGATION GUIDANCE
  // ==========================================

  Widget buildGuidance() {
    // Rider ko driver-only guidance show nahi karni.
    if (!widget.driverMode) {
      return const SizedBox.shrink();
    }

    if (!hasGuidance) {
      if (!hasLocations) {
        return const SizedBox.shrink();
      }

      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Navigation guidance is not available yet.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: border),

        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================
              // NEXT NAVIGATION INSTRUCTION
              // ==================================

              if (instruction != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: softOrange,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.navigation_outlined,
                        color: accent,
                        size: 25,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            instruction!,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          if (maneuverMeters != null) ...[
                            const SizedBox(height: 3),

                            Text(
                              'In ${formatMeters(maneuverMeters)}',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

              if (instruction != null &&
                  (remainingMinutes != null || remainingKm != null))
                const Divider(height: 22),

              // ==================================
              // REMAINING TIME AND DISTANCE
              // ==================================
              if (remainingMinutes != null || remainingKm != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    metric(
                      remainingMinutes == null ? '—' : '$remainingMinutes min',
                      'Driving time',
                    ),

                    const SizedBox(width: 12),

                    metric(
                      remainingKm == null
                          ? '—'
                          : '${remainingKm!.toStringAsFixed(1)} km',
                      'Remaining distance',
                    ),
                  ],
                ),

              const SizedBox(height: 10),

              const Text(
                'Follow road signs. Do not use '
                'your phone while driving.',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // FINAL COMPACT MAP UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || !foreground) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(14),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(),
            buildMap(),
            buildLegend(),
            // Map visible ho tab bhi dono taraf ka status dikhana hai.
            if (mapCenter != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  mapStatus,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            buildGuidance(),
          ],
        ),
      ),
    );
  }
}
