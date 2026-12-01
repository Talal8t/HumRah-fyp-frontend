import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/route_result.dart';
import 'package:fyp/widgets/offline_map.dart';

class AppOsmMap extends StatelessWidget {
  final LatLng? currentLocation;

  final LatLng? pickupPoint;

  final LatLng? destination;

  final LatLng? focusPoint;

  // Backend se received actual road routes
  final List<RouteOption> routes;

  // Currently selected route
  final int selectedRouteIndex;

  final ValueChanged<LatLng> onDestinationSelected;

  final VoidCallback onFindLocation;

  final VoidCallback? onExpand;

  const AppOsmMap({
    super.key,
    this.currentLocation,
    this.pickupPoint,
    this.destination,
    this.focusPoint,
    this.routes = const [],
    this.selectedRouteIndex = 0,
    required this.onDestinationSelected,
    required this.onFindLocation,
    this.onExpand,
  });

  static const LatLng defaultLocation = LatLng(33.5651, 73.0479);

  @override
  Widget build(BuildContext context) {
    return OfflineMap(
      center: focusPoint ?? pickupPoint ?? currentLocation ?? defaultLocation,

      zoom: 14,

      currentLocation: currentLocation,

      // Actual OSRM routes shared map ko pass karo
      routes: routes,

      selectedRouteIndex: selectedRouteIndex,

      markers: [
        // Actual GPS location
        if (currentLocation != null)
          OfflineMapMarker(point: currentLocation!, color: '#2563EB'),

        // Selected pickup
        if (pickupPoint != null)
          OfflineMapMarker(point: pickupPoint!, color: '#16A34A', label: 'P'),

        // Selected destination
        if (destination != null)
          OfflineMapMarker(point: destination!, color: '#E86A2A', label: 'D'),
      ],

      onMapTap: onDestinationSelected,

      onFindLocation: onFindLocation,

      onExpand: onExpand,
    );
  }
}
