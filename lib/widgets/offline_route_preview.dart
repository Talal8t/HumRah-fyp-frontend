import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:fyp/models/route_result.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/routing_service.dart';

import 'offline_map.dart';

LatLng? readRoutePoint(dynamic value) {
  if (value is! Map) return null;
  final point = value['location'] is Map ? value['location'] as Map : value;
  final lat = point['latitude'], lon = point['longitude'];
  if (lat is! num ||
      lon is! num ||
      !lat.isFinite ||
      !lon.isFinite ||
      lat.abs() > 90 ||
      lon.abs() > 180) {
    return null;
  }
  return LatLng(lat.toDouble(), lon.toDouble());
}

class OfflineRoutePreview extends StatefulWidget {
  final dynamic origin;
  final dynamic destination;
  final List<dynamic> stopovers;
  final String expectedSessionId;
  final bool autoLoad;
  final ValueChanged<bool>? onValidated;
  const OfflineRoutePreview({
    super.key,
    required this.origin,
    required this.destination,
    this.stopovers = const [],
    required this.expectedSessionId,
    this.autoLoad = true,
    this.onValidated,
  });
  @override
  State<OfflineRoutePreview> createState() => _OfflineRoutePreviewState();
}

class _OfflineRoutePreviewState extends State<OfflineRoutePreview> {
  final api = ApiService();
  final session = SessionService();
  late final routing = RoutingService(
    protectedApi: ProtectedApiService(api: api, session: session),
  );
  RouteOption? route;
  bool loading = false;
  String? error;
  int generation = 0;
  String signature(OfflineRoutePreview w) =>
      [
            readRoutePoint(w.origin),
            ...w.stopovers.map(readRoutePoint),
            readRoutePoint(w.destination),
          ]
          .map(
            (point) => point == null
                ? 'missing'
                : '${point.latitude},${point.longitude}',
          )
          .join('|');
  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) load();
  }

  @override
  void didUpdateWidget(covariant OfflineRoutePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (signature(oldWidget) != signature(widget) ||
        oldWidget.expectedSessionId != widget.expectedSessionId) {
      generation++;
      route = null;
      error = null;
      loading = false;
      if (widget.autoLoad) load();
    }
  }

  Future<void> load() async {
    final start = readRoutePoint(widget.origin),
        end = readRoutePoint(widget.destination);
    if (start == null || end == null) return;
    final version = ++generation;
    setState(() {
      loading = true;
      route = null;
      error = null;
    });
    try {
      if (await session.getSessionId() != widget.expectedSessionId) {
        throw StateError('Session changed. Reopen this screen.');
      }
      final stops = widget.stopovers.map(readRoutePoint).toList();
      if (stops.any((point) => point == null)) {
        throw StateError('Select each stopover first.');
      }
      final result = await routing.getRoutes(
        pickup: start,
        destination: end,
        stopovers: stops.cast<LatLng>(),
        includeAlternatives: false,
      );
      if (!mounted || version != generation) return;
      if (await session.getSessionId() != widget.expectedSessionId) {
        throw StateError('Session changed. Reopen this screen.');
      }
      if (!mounted || version != generation) return;
      if (result.routes.isEmpty) {
        throw StateError('No drivable offline route found.');
      }
      setState(() => route = result.routes.first);
      widget.onValidated?.call(true);
    } catch (e) {
      if (mounted && version == generation) {
        setState(() => error = e.toString().replaceFirst('Bad state: ', ''));
        widget.onValidated?.call(false);
      }
    } finally {
      if (mounted && version == generation) setState(() => loading = false);
    }
  }

  Future<void> openMap() async {
    if (route == null) return;
    final id = await session.getSessionId();
    if (!mounted || id != widget.expectedSessionId) return;
    final markers = <OfflineMapMarker>[
      OfflineMapMarker(
        point: readRoutePoint(widget.origin)!,
        color: '#278347',
        label: 'Start',
      ),
      for (int i = 0; i < widget.stopovers.length; i++)
        OfflineMapMarker(
          point: readRoutePoint(widget.stopovers[i])!,
          color: '#E86A2A',
          label: (i + 1).toString(),
        ),
      OfflineMapMarker(
        point: readRoutePoint(widget.destination)!,
        color: '#E86A2A',
        label: 'End',
      ),
    ];
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _RouteMapPage(route: route!, markers: markers),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (readRoutePoint(widget.origin) == null ||
        readRoutePoint(widget.destination) == null) {
      return const SizedBox.shrink();
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Offline road route',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(12),
                child: LinearProgressIndicator(),
              ),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            if (route != null) ...[
              // List mein native maps ki jagah asal OSRM geometry ka halka preview rakhein.
              SizedBox(
                height: 100,
                width: double.infinity,
                child: CustomPaint(
                  painter: RouteOutlinePainter(route!.coordinates),
                ),
              ),
              Text(
                '${route!.distanceKm.toStringAsFixed(1)} km · ${route!.durationMinutes.toStringAsFixed(0)} min',
              ),
              TextButton.icon(
                onPressed: openMap,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Open offline map'),
              ),
            ] else if (!loading)
              TextButton.icon(
                onPressed: load,
                icon: const Icon(Icons.route_outlined),
                label: Text(
                  error == null ? 'Preview road route' : 'Retry preview',
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    generation++;
    api.close();
    super.dispose();
  }
}

class _RouteMapPage extends StatefulWidget {
  final RouteOption route;
  final List<OfflineMapMarker> markers;
  const _RouteMapPage({required this.route, required this.markers});
  @override
  State<_RouteMapPage> createState() => _RouteMapPageState();
}

class _RouteMapPageState extends State<_RouteMapPage>
    with WidgetsBindingObserver {
  bool foreground = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) {
      setState(() => foreground = state == AppLifecycleState.resumed);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Offline route preview')),
    body: foreground
        ? OfflineMap(
            center: widget.route.coordinates.first,
            routes: [widget.route],
            markers: widget.markers,
          )
        : const Center(child: Text('Map paused')),
  );
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

class RouteOutlinePainter extends CustomPainter {
  final List<LatLng> points;
  RouteOutlinePainter(this.points);
  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 24 || size.height <= 24) return;
    final factor = math
        .cos(points.first.latitude * math.pi / 180)
        .abs()
        .clamp(0.01, 1.0);
    final xs = points.map((p) => p.longitude * factor).toList();
    final ys = points.map((p) => -p.latitude).toList();
    final minX = xs.reduce(math.min), maxX = xs.reduce(math.max);
    final minY = ys.reduce(math.min), maxY = ys.reduce(math.max);
    final scale = math.min(
      (size.width - 24) / math.max(maxX - minX, 0.00001),
      (size.height - 24) / math.max(maxY - minY, 0.00001),
    );
    Offset project(int i) => Offset(
      (xs[i] - (minX + maxX) / 2) * scale + size.width / 2,
      (ys[i] - (minY + maxY) / 2) * scale + size.height / 2,
    );
    final path = Path()..moveTo(project(0).dx, project(0).dy);
    for (int i = 1; i < points.length; i++) {
      final p = project(i);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFE86A2A)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(project(0), 5, Paint()..color = const Color(0xFF278347));
    canvas.drawCircle(
      project(points.length - 1),
      5,
      Paint()..color = const Color(0xFFE86A2A),
    );
  }

  @override
  bool shouldRepaint(covariant RouteOutlinePainter oldDelegate) =>
      oldDelegate.points != points;
}
