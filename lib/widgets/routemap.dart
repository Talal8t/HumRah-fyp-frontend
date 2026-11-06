import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/theme/app_colors.dart';

class RouteMap extends StatelessWidget {
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;
  final LatLng? selectedPoint;

  final List<Stopover> stopovers;

  final ValueChanged<LatLng>? onMapTap;
  final VoidCallback? onExpand;

  const RouteMap({
    super.key,
    this.pickupPoint,
    this.destinationPoint,
    this.selectedPoint,
    this.stopovers = const [],
    this.onMapTap,
    this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    // Choose initial map center
    final LatLng mapCenter =
        selectedPoint ??
        pickupPoint ??
        (stopovers.isNotEmpty ? stopovers.first.point : null) ??
        destinationPoint ??
        const LatLng(33.5651, 73.0479);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),

      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: mapCenter,
              initialZoom: 13,
              minZoom: 3,
              maxZoom: 19,

              // Receive coordinates when user taps map
              onTap: onMapTap == null
                  ? null
                  : (tapPosition, point) {
                      onMapTap!(point);
                    },
            ),

            children: [
              // REAL OPENSTREETMAP TILES
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                // Replace with your real Android applicationId
                userAgentPackageName: 'com.example.fyp',
              ),

              // ALL MARKERS
              MarkerLayer(
                markers: [
                  // PICKUP: GREEN
                  if (pickupPoint != null)
                    Marker(
                      point: pickupPoint!,
                      width: 42,
                      height: 42,
                      child: const Icon(
                        Icons.location_on,
                        size: 38,
                        color: Colors.green,
                      ),
                    ),

                  // DESTINATION: ORANGE
                  if (destinationPoint != null)
                    Marker(
                      point: destinationPoint!,
                      width: 42,
                      height: 42,
                      child: const Icon(
                        Icons.location_on,
                        size: 38,
                        color: AppColors.orange,
                      ),
                    ),

                  // MULTIPLE STOPS: NUMBERED MARKERS
                  for (int i = 0; i < stopovers.length; i++)
                    Marker(
                      point: stopovers[i].point,
                      width: 34,
                      height: 34,

                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  // CURRENTLY SELECTED STOPOVER
                  if (selectedPoint != null)
                    Marker(
                      point: selectedPoint!,
                      width: 46,
                      height: 46,
                      child: const Icon(
                        Icons.add_location_alt,
                        size: 42,
                        color: AppColors.orange,
                      ),
                    ),
                ],
              ),

              // OSM attribution
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          // EXPAND MAP BUTTON
          if (onExpand != null)
            Positioned(
              top: 10,
              right: 10,
              child: Material(
                color: Colors.white,
                elevation: 2,
                borderRadius: BorderRadius.circular(12),

                child: IconButton(
                  tooltip: 'Expand map',
                  icon: const Icon(Icons.open_in_full),
                  onPressed: onExpand,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
