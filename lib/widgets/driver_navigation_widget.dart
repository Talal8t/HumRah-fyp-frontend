import 'dart:async';
import 'dart:convert';

import 'package:latlong2/latlong.dart';
import 'package:fyp/models/route_result.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_navigation_service.dart';
import 'package:fyp/theme/app_colors.dart';

class DriverNavigationWidget extends StatefulWidget {
  final int rideId;
  final bool enabled;

  const DriverNavigationWidget({
    super.key,
    required this.rideId,
    this.enabled = true,
  });

  @override
  State<DriverNavigationWidget> createState() => _DriverNavigationWidgetState();
}

class _DriverNavigationWidgetState extends State<DriverNavigationWidget>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final navigation = RideNavigationService(protectedApi: protectedApi);

  Map<String, dynamic>? data;
  String? errorMessage;
  Timer? timer;
  bool isLoading = false;
  bool foreground = true;
  int generation = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    foreground = state == null || state == AppLifecycleState.resumed;
    if (foreground && widget.enabled) startReading();
  }

  // Lifecycle command ke waqt navigation processing temporarily pause karo.
  @override
  void didUpdateWidget(covariant DriverNavigationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.rideId != widget.rideId) {
      stopReading();
      if (foreground && widget.enabled) startReading();
    }
  }

  void startReading() {
    timer?.cancel();
    loadNavigation();
    timer = Timer.periodic(const Duration(seconds: 10), (_) {
      loadNavigation();
    });
  }

  // Purane asynchronous result ko naye screen state par apply na karo.
  void stopReading() {
    timer?.cancel();
    timer = null;
    generation++;
    data = null;
    errorMessage = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    foreground = state == AppLifecycleState.resumed;
    if (!foreground) {
      setState(stopReading);
    } else if (widget.enabled) {
      startReading();
    }
  }

  @override
  void dispose() {
    stopReading();
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  bool canApply(int currentGeneration) {
    return mounted &&
        foreground &&
        widget.enabled &&
        currentGeneration == generation;
  }

  // Pehle GET se GPS freshness dekho, phir zaroorat par POST karo.
  Future<void> loadNavigation() async {
    if (!mounted || !foreground || !widget.enabled || isLoading) return;
    final currentGeneration = generation;
    final rideId = widget.rideId;
    setState(() {
      isLoading = true;
      errorMessage = null;
      // Refresh ke dauran last verified route mounted rakho.
    });
    try {
      var result = await navigation.getNavigation(rideId);
      if (!canApply(currentGeneration)) return;
      if (result['hasFreshDriverLocation'] == true) {
        // GPS dobara collect nahi karni; backend saved sample process karta hai.
        result = await navigation.processNavigation(rideId);
      }
      if (!canApply(currentGeneration)) return;
      setState(() => data = result);
    } catch (e) {
      if (!canApply(currentGeneration)) return;
      // Failure par purani instruction display ya immediate POST retry na karo.
      setState(() {
        data = null;
        errorMessage = e is StateError
            ? e.message.toString()
            : 'Navigation unavailable. Check your local connection.';
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String formatDistance(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) return 'Unavailable';
    if (value < 1000) return '${value.round()} m';
    return '${(value / 1000).toStringAsFixed(1)} km';
  }

  String formatDuration(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) return 'Unavailable';
    return '${(value / 60).ceil()} min';
  }

  Widget detail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(color: AppColors.grey)),
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  List<Widget> buildGuidance() {
    if (!foreground || !widget.enabled) {
      return [const Text('Navigation paused.')];
    }
    if (isLoading) {
      return [const LinearProgressIndicator(color: AppColors.orange)];
    }
    if (errorMessage != null) return [Text(errorMessage!)];
    final result = data;
    if (result == null) return [const Text('Waiting for navigation state.')];
    if (result['hasFreshDriverLocation'] != true) {
      return [
        const Text('Enable location sharing and wait for a fresh GPS sample.'),
      ];
    }
    if (result['isReroutingRequired'] == true) {
      return [
        const Text('Route deviation detected. Waiting for updated guidance.'),
      ];
    }
    if (result['isRouteUsable'] != true) {
      return [const Text('A usable navigation route is not available yet.')];
    }
    final guidance = result['guidance'];
    if (guidance is! Map ||
        guidance['instruction'] is! String ||
        (guidance['instruction'] as String).trim().isEmpty) {
      return [const Text('Driving instruction unavailable.')];
    }
    // Sirf backend ki actual instruction aur distances show karo.
    return [
      Text(
        guidance['instruction'] as String,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      if (guidance['roadName'] is String &&
          (guidance['roadName'] as String).trim().isNotEmpty)
        Text(guidance['roadName'] as String),
      const SizedBox(height: 8),
      detail(
        'Next maneuver',
        formatDistance(guidance['distanceToManeuverMeters']),
      ),
      const Divider(),
      detail(
        'Remaining distance',
        formatDistance(result['remainingDistanceMeters']),
      ),
      detail(
        'Driving time',
        formatDuration(guidance['remainingDrivingSeconds']),
      ),
      detail('Route progress', formatDistance(result['progressMeters'])),
      if (guidance['nextStopType'] is String &&
          (guidance['nextStopType'] as String).isNotEmpty)
        detail('Next stop', guidance['nextStopType'] as String),
    ];
  }

  // Backend ki actual active route geometry map par show karo.
  Widget buildActiveRouteMap() {
    if (!foreground || !widget.enabled || errorMessage != null) {
      return const SizedBox.shrink();
    }
    final result = data;
    if (result == null ||
        result['hasFreshDriverLocation'] != true ||
        result['isRouteUsable'] != true ||
        result['isReroutingRequired'] != false) {
      return const SizedBox.shrink();
    }

    final routeId = result['routeId'];
    final route = result['route'];
    if (routeId is! String || routeId.isEmpty || route is! Map) {
      return const Text('Active route unavailable.');
    }
    final geometry = route['geometry'];
    if (geometry is! Map || geometry['type'] != 'LineString') {
      return const Text('Active route geometry unavailable.');
    }
    final coordinates = geometry['coordinates'];
    if (coordinates is! List || coordinates.length < 2) {
      return const Text('Active route geometry unavailable.');
    }

    // GeoJSON ka order longitude, latitude hota hai.
    // Flutter LatLng ka order latitude, longitude hota hai.
    final points = <LatLng>[];
    for (final pair in coordinates) {
      if (pair is! List ||
          pair.length < 2 ||
          pair[0] is! num ||
          pair[1] is! num) {
        return const Text('Invalid route coordinates.');
      }
      final longitude = (pair[0] as num).toDouble();
      final latitude = (pair[1] as num).toDouble();
      if (!latitude.isFinite ||
          !longitude.isFinite ||
          latitude.abs() > 90 ||
          longitude.abs() > 180) {
        return const Text('Invalid route coordinates.');
      }
      points.add(LatLng(latitude, longitude));
    }

    // Existing routing model aur offline RouteMap reuse karo.
    // RouteOption.fromJson ko existing route_result.dart se verify karna hai.
    try {
      final option = RouteOption.fromJson(Map<String, dynamic>.from(route));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const Text(
            'Active navigation route',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            isLoading
                ? 'Last verified route — refreshing. Not live guidance.'
                : 'Route preview from the local OSRM backend.',
            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RouteMap(
              // Route change ho to map nayi geometry render kare.
              key: ValueKey('$routeId:${jsonEncode(coordinates)}'),
              pickupPoint: points.first,
              destinationPoint: points.last,
              stopovers: const [],
              routes: [option],
              selectedRouteIndex: 0,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Map endpoints show the active route start and end, '
            'not necessarily passenger pickup/drop-off. '
            'Live GPS is shown separately.',
            style: TextStyle(fontSize: 11, color: AppColors.grey),
          ),
        ],
      );
    } catch (_) {
      // Invalid geometry ko straight line bana kar display nahi karna.
      return const Text('Unable to read active route geometry.');
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.navigation_outlined, color: AppColors.orange),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Offline Navigation',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Refresh navigation while parked',
                onPressed: isLoading || !foreground || !widget.enabled
                    ? null
                    : loadNavigation,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const Divider(),
          ...buildGuidance(),
          buildActiveRouteMap(),
          const SizedBox(height: 8),
          const Text(
            'Follow road signs. Do not operate the phone while driving.',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}
