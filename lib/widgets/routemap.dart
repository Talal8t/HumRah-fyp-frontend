import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/theme/app_colors.dart';

class RouteMap extends StatefulWidget {
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;

  final List<Stopover> stopovers;

  // Sirf sample ya backend tracking position parent se aayegi.
  final LatLng? vehiclePoint;

  // Calculated routing geometry
  final List<LatLng> routePoints;

  final VoidCallback? onExpand;

  const RouteMap({
    super.key,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.stopovers,
    this.routePoints = const [],
    this.vehiclePoint,
    this.onExpand,
  });

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  final MapController _mapController = MapController();

  bool _mapReady = false;

  static const LatLng _defaultCenter = LatLng(33.5651, 73.0479);

  static const String _osmAppId = String.fromEnvironment(
    'OSM_APP_ID',
    defaultValue: 'com.example.fyp',
  );

  // ========================================
  // ALL POINTS THAT MAP SHOULD DISPLAY
  // ========================================

  List<LatLng> get _visiblePoints {
    // Actual road geometry mil rahi ho
    // to us route ki boundaries fit karo
    if (widget.routePoints.length >= 2) {
      return widget.routePoints;
    }

    return [
      if (widget.pickupPoint != null) widget.pickupPoint!,

      for (final stop in widget.stopovers) stop.point,

      if (widget.destinationPoint != null) widget.destinationPoint!,
    ];
  }

  // ========================================
  // FIT MAP TO ROUTE
  // ========================================

  void _fitMap() {
    if (!_mapReady) return;

    final points = _visiblePoints;

    if (points.isEmpty) return;

    if (points.length == 1) {
      _mapController.move(points.first, 14);
      return;
    }

    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(40),
        maxZoom: 15,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant RouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    final changed =
        widget.pickupPoint != oldWidget.pickupPoint ||
        widget.destinationPoint != oldWidget.destinationPoint ||
        !listEquals(widget.routePoints, oldWidget.routePoints) ||
        !listEquals(widget.stopovers, oldWidget.stopovers);

    if (changed) {
      // Build complete hone ke baad camera update karo
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitMap();
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // ========================================
  // PICKUP / DESTINATION MARKER
  // ========================================

  Marker _buildPin({
    required LatLng point,
    required Color color,
    required String label,
  }) {
    return Marker(
      point: point,
      width: 48,
      height: 48,

      child: Tooltip(
        message: label,

        child: Icon(Icons.location_pin, color: color, size: 45),
      ),
    );
  }

  // ========================================
  // ALL MARKERS
  // ========================================

  List<Marker> _buildMarkers() {
    return [
      if (widget.vehiclePoint != null)
        Marker(
          point: widget.vehiclePoint!,
          width: 44,
          height: 44,
          child: const Tooltip(
            message: 'Vehicle position',
            child: CircleAvatar(
              backgroundColor: AppColors.orange,
              child: Icon(Icons.directions_car, color: Colors.white),
            ),
          ),
        ),
      // Pickup marker
      if (widget.pickupPoint != null)
        _buildPin(
          point: widget.pickupPoint!,
          color: Colors.green,
          label: 'Pickup',
        ),

      // Numbered stopover markers
      for (int i = 0; i < widget.stopovers.length; i++)
        Marker(
          point: widget.stopovers[i].point,
          width: 42,
          height: 42,

          child: Tooltip(
            message: widget.stopovers[i].name,

            child: CircleAvatar(
              radius: 17,
              backgroundColor: Colors.deepPurple,

              child: Text(
                '${i + 1}',

                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

      // Destination marker
      if (widget.destinationPoint != null)
        _buildPin(
          point: widget.destinationPoint!,
          color: AppColors.orange,
          label: 'Destination',
        ),
    ];
  }

  // ========================================
  // ZOOM CONTROLS
  // ========================================

  void _changeZoom(double delta) {
    if (!_mapReady) return;

    final camera = _mapController.camera;

    final nextZoom = (camera.zoom + delta).clamp(3.0, 18.0).toDouble();

    _mapController.move(camera.center, nextZoom);
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(10),

      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, size: 21),
        color: AppColors.orange,
        onPressed: onPressed,
      ),
    );
  }

  // ========================================
  // MAP UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    final points = _visiblePoints;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),

      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,

              options: MapOptions(
                initialCenter: points.isNotEmpty
                    ? points.first
                    : _defaultCenter,

                initialZoom: 13,

                initialCameraFit: points.length >= 2
                    ? CameraFit.coordinates(
                        coordinates: points,
                        padding: const EdgeInsets.all(40),
                        maxZoom: 15,
                      )
                    : null,

                onMapReady: () {
                  _mapReady = true;
                },
              ),

              children: [
                // Online OSM map
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/'
                      '{z}/{x}/{y}.png',

                  userAgentPackageName: _osmAppId,
                ),

                // IMPORTANT:
                // Sirf real road geometry draw karo
                // Pickup se destination straight line nahi
                if (widget.routePoints.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: widget.routePoints,
                        strokeWidth: 5,
                        color: AppColors.orange,
                      ),
                    ],
                  ),

                // Pickup / destination / stops
                MarkerLayer(markers: _buildMarkers()),

                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),

          // Zoom, fit route, fullscreen
          Positioned(
            top: 10,
            right: 10,

            child: Column(
              children: [
                _controlButton(
                  icon: Icons.add,
                  tooltip: 'Zoom in',
                  onPressed: () => _changeZoom(1),
                ),

                const SizedBox(height: 8),

                _controlButton(
                  icon: Icons.remove,
                  tooltip: 'Zoom out',
                  onPressed: () => _changeZoom(-1),
                ),

                const SizedBox(height: 8),

                _controlButton(
                  icon: Icons.center_focus_strong,
                  tooltip: 'Fit route',
                  onPressed: _fitMap,
                ),

                if (widget.onExpand != null) ...[
                  const SizedBox(height: 8),

                  _controlButton(
                    icon: Icons.fullscreen,
                    tooltip: 'Expand map',
                    onPressed: widget.onExpand!,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
