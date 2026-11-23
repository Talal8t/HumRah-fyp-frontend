import 'package:fyp/services/humrah_api.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/road_route.dart';

class RoutingService {
  final bool sampleRoutes;
  RoutingService({bool? sampleRoutes})
    : sampleRoutes = sampleRoutes ?? const bool.fromEnvironment('HUMRAH_DEMO');
  Future<List<RoadRoute>> getRoutes({
    required LatLng pickup,
    required LatLng destination,

    // Optional stopovers, in travel order
    List<LatLng> stopovers = const [],

    // OSRM se alternative routes bhi request karo
    bool alternatives = true,
  }) async {
    // Route ke sab points sequence mein rakho
    final waypoints = [pickup, ...stopovers, destination];

    if (sampleRoutes) {
      // Fixed sample metrics hain; yeh actual road distance ya duration nahi.
      return [
        RoadRoute(
          points: List.unmodifiable(waypoints),
          distanceKm: 18.5,
          durationMinutes: 35,
          isSample: true,
        ),
        if (alternatives)
          RoadRoute(
            points: List.unmodifiable([
              pickup,
              LatLng(pickup.latitude + 0.005, pickup.longitude + 0.005),
              ...stopovers,
              destination,
            ]),
            distanceKm: 21,
            durationMinutes: 42,
            isSample: true,
          ),
      ];
    }

    // Route preview IIS se lo, phir map ke liye metres ko kilometres mein badlo.
    Map<String, double> point(LatLng location) => {
      'latitude': location.latitude,
      'longitude': location.longitude,
    };
    final data = await HumrahApi.instance.request(
      'POST',
      '/api/routing/preview',
      body: {
        'origin': point(pickup),
        'destination': point(destination),
        'stopovers': stopovers.map(point).toList(),
        'routePreference': 'fastest',
        'includeAlternatives': alternatives,
      },
    ) as Map<String, dynamic>;
    final routes = <RoadRoute>[];
    for (final route in (data['routes'] as List).cast<Map<String, dynamic>>()) {
      final points = <LatLng>[];
      for (final location
          in (route['geometry'] as List).cast<Map<String, dynamic>>()) {
        points.add(
          LatLng(
            (location['latitude'] as num).toDouble(),
            (location['longitude'] as num).toDouble(),
          ),
        );
      }
      if (points.length < 2) continue;
      routes.add(
        RoadRoute(
          id: route['id'] as String,
          points: points,
          distanceKm: (route['distanceMeters'] as num) / 1000,
          durationMinutes: (route['durationSeconds'] as num) / 60,
        ),
      );
    }
    final selected = routes.indexWhere(
      (route) => route.id == data['selectedRouteId'],
    );
    if (selected > 0) routes.insert(0, routes.removeAt(selected));
    return routes;
  }

  void dispose() {}
}
