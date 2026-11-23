import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/theme/app_colors.dart';

class AppOsmMap extends StatefulWidget {
  final LatLng? currentLocation;
  final LatLng? destination;
  final LatLng? pickup;
  final ValueChanged<LatLng> onDestinationSelected;
  final VoidCallback onFindLocation;
  final VoidCallback? onExpand;
  // Road route ke points parent screen se milenge
  final List<LatLng> routePoints;
  const AppOsmMap({
    super.key,
    this.currentLocation,
    this.destination,
    this.pickup,
    required this.onDestinationSelected,
    required this.onFindLocation,
    this.onExpand,
    this.routePoints = const [],
  });

  @override
  State<AppOsmMap> createState() => _AppOsmMapState();
}

class _AppOsmMapState extends State<AppOsmMap> {
  final MapController mapController = MapController();

  bool _ready = false;

  void _fitTrip() {
    if (!mounted || !_ready) return;
    final points = {
      ?(widget.pickup ?? widget.currentLocation),
      ...widget.routePoints,
      ?widget.destination,
    }.toList();
    if (points.length > 1) {
      mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.all(48),
          maxZoom: 16,
        ),
      );
    } else if (points.isNotEmpty) {
      mapController.move(points.first, 15);
    }
  }

  @override
  void didUpdateWidget(covariant AppOsmMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentLocation != widget.currentLocation ||
        oldWidget.pickup != widget.pickup ||
        oldWidget.destination != widget.destination ||
        !listEquals(oldWidget.routePoints, widget.routePoints)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitTrip());
    }
  }

  // Starting map area until GPS is available
  final LatLng defaultLocation = const LatLng(33.5651, 73.0479);

  void centerOnMyLocation() {
    if (widget.currentLocation != null) {
      mapController.move(widget.currentLocation!, 15);
    } else {
      widget.onFindLocation();
    }
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),

      child: Stack(
        children: [
          // OpenStreetMap
          FlutterMap(
            mapController: mapController,

            options: MapOptions(
              initialCenter: widget.currentLocation ?? defaultLocation,
              initialZoom: 14,
              onMapReady: () {
                _ready = true;
                WidgetsBinding.instance.addPostFrameCallback((_) => _fitTrip());
              },
              minZoom: 3,
              maxZoom: 19,

              // Tap anywhere to select a destination
              onTap: (tapPosition, point) {
                widget.onDestinationSelected(point);
              },
            ),

            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                // Replace with your actual Android applicationId
                userAgentPackageName: 'com.example.fyp',
              ),
              PolylineLayer(
                polylines: [
                  if (widget.routePoints.length >= 2)
                    Polyline(
                      points: widget.routePoints,
                      color: AppColors.orange,
                      strokeWidth: 5,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  // Current location marker
                  if (widget.currentLocation != null)
                    Marker(
                      point: widget.currentLocation!,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 6),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_pin_circle,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),

                  if (widget.pickup case final pickup?
                      when pickup != widget.currentLocation)
                    Marker(
                      point: pickup,
                      width: 36,
                      height: 36,
                      child: const Icon(
                        Icons.location_on,
                        size: 34,
                        color: Colors.green,
                      ),
                    ),
                  // Destination marker
                  if (widget.destination != null)
                    Marker(
                      point: widget.destination!,
                      width: 45,
                      height: 45,
                      child: const Icon(
                        Icons.location_on,
                        color: AppColors.orange,
                        size: 42,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Map controls
          Positioned(
            top: 10,
            right: 10,
            child: Column(
              children: [
                if (widget.onExpand != null)
                  mapControlButton(Icons.open_in_full, widget.onExpand!),

                const SizedBox(height: 8),

                mapControlButton(Icons.my_location, centerOnMyLocation),
              ],
            ),
          ),

          // Visible OSM attribution
          Positioned(
            bottom: 5,
            left: 6,
            child: Container(
              padding: const EdgeInsets.all(3),
              color: Colors.white.withValues(alpha: 0.85),
              child: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 9, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable small map control button
  Widget mapControlButton(IconData icon, VoidCallback onPressed) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 3,

      child: IconButton(
        icon: Icon(icon, size: 20),
        color: AppColors.black,
        onPressed: onPressed,
      ),
    );
  }
}
