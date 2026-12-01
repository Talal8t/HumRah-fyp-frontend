import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/models/route_result.dart';
import 'package:fyp/widgets/offline_map.dart';

class RouteMap extends StatelessWidget {
  final LatLng? pickupPoint;

  final LatLng? destinationPoint;

  final LatLng? selectedPoint;

  final List<Stopover> stopovers;

  // Actual OSRM routes
  final List<RouteOption> routes;

  final int selectedRouteIndex;

  final ValueChanged<LatLng>? onMapTap;

  final VoidCallback? onExpand;

  const RouteMap({
    super.key,
    this.pickupPoint,
    this.destinationPoint,
    this.selectedPoint,
    this.stopovers = const [],
    this.routes = const [],
    this.selectedRouteIndex = 0,
    this.onMapTap,
    this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    // Initial camera location
    final LatLng mapCenter =
        selectedPoint ??
        pickupPoint ??
        destinationPoint ??
        const LatLng(33.5651, 73.0479);

    return OfflineMap(
      center: mapCenter,

      zoom: 13,

      // Actual road routes shared map ko do
      routes: routes,

      selectedRouteIndex: selectedRouteIndex,

      markers: [
        // Pickup marker
        if (pickupPoint != null)
          OfflineMapMarker(point: pickupPoint!, color: '#16A34A', label: 'P'),

        // Destination marker
        if (destinationPoint != null)
          OfflineMapMarker(
            point: destinationPoint!,
            color: '#E86A2A',
            label: 'D',
          ),

        // Numbered stopover markers
        for (int i = 0; i < stopovers.length; i++)
          OfflineMapMarker(
            point: stopovers[i].point,

            color: '#673AB7',

            label: '${i + 1}',
          ),

        // Currently selected stopover
        if (selectedPoint != null)
          OfflineMapMarker(point: selectedPoint!, color: '#E86A2A', label: '+'),
      ],

      onMapTap: onMapTap,

      onExpand: onExpand,
    );
  }
}
