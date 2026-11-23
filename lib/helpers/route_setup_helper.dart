import 'package:latlong2/latlong.dart';

import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/road_route.dart';
import 'package:fyp/models/stopover.dart';

import 'package:fyp/services/location_service.dart';
import 'package:fyp/services/routing_service.dart';

class RouteSetupHelper {
  // Existing reusable services
  final LocationService _locationService = LocationService();

  final RoutingService _routingService = RoutingService();

  // ========================================
  // ADDRESS -> COORDINATES
  // ========================================

  Future<PlaceResult?> resolveAddress(String address) {
    // Native first, Geoapify fallback
    return _locationService.resolveAddress(address);
  }

  // ========================================
  // AUTOCOMPLETE SUGGESTIONS
  // ========================================

  Future<List<PlaceResult>> searchSuggestions(String text) {
    // Geoapify primary, Native fallback
    return _locationService.searchSuggestions(text);
  }

  // ========================================
  // COORDINATES -> ADDRESS
  // ========================================

  Future<PlaceResult> reverseGeocode(LatLng point) {
    // Native first, Geoapify fallback
    return _locationService.reverseGeocode(point);
  }

  // ========================================
  // DEVICE GPS
  // ========================================

  Future<LatLng> getCurrentLocation() {
    return _locationService.getCurrentLocation();
  }

  // ========================================
  // CALCULATE FASTEST ROAD ROUTE
  // ========================================

  Future<RoadRoute?> calculateBestRoute({
    required LatLng pickup,
    required LatLng destination,
    required List<Stopover> stopovers,
  }) async {
    // User ne jis order mein stops choose kiye hain
    // usi order mein routing service ko bhejo.
    final orderedPoints = stopovers.map((stop) => stop.point).toList();

    final results = await _routingService.getRoutes(
      pickup: pickup,
      destination: destination,
      stopovers: orderedPoints,
      alternatives: true,
    );

    if (results.isEmpty) return null;

    // Sabse kam estimated time wali route choose karo
    final sortedRoutes = List<RoadRoute>.from(results)
      ..sort((a, b) {
        final byTime = a.durationMinutes.compareTo(b.durationMinutes);

        if (byTime != 0) return byTime;

        // Same time ho to shorter distance
        return a.distanceKm.compareTo(b.distanceKm);
      });

    return sortedRoutes.first;
  }

  // ========================================
  // CLEANUP
  // ========================================

  void dispose() {
    _locationService.dispose();
    _routingService.dispose();
  }
}
