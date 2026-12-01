import 'package:latlong2/latlong.dart';

// ==========================================
// COMPLETE ROUTING RESPONSE
// ==========================================

class RouteResult {
  final double straightLineDistanceMeters;

  final bool alternativesRequested;

  final List<RouteOption> routes;

  final List<RouteWaypoint> waypoints;

  RouteResult({
    required this.straightLineDistanceMeters,
    required this.alternativesRequested,
    required this.routes,
    required this.waypoints,
  });

  // Backend JSON ko Dart object mein convert karo
  factory RouteResult.fromJson(Map<String, dynamic> json) {
    return RouteResult(
      straightLineDistanceMeters: (json['straightLineDistanceMeters'] as num)
          .toDouble(),

      alternativesRequested: json['alternativesRequested'] as bool,

      // Backend ke tamam available routes
      routes: (json['routes'] as List).map((item) {
        return RouteOption.fromJson(item as Map<String, dynamic>);
      }).toList(),

      // Road par adjusted locations
      waypoints: (json['waypoints'] as List).map((item) {
        return RouteWaypoint.fromJson(item as Map<String, dynamic>);
      }).toList(),
    );
  }
}

// ==========================================
// INDIVIDUAL ROUTE OPTION
// ==========================================

class RouteOption {
  final int routeIndex;

  final double distanceMeters;

  final double durationSeconds;

  // Actual road geometry
  final List<LatLng> coordinates;

  final List<RouteLeg> legs;

  RouteOption({
    required this.routeIndex,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.coordinates,
    required this.legs,
  });

  factory RouteOption.fromJson(Map<String, dynamic> json) {
    // Backend se GeoJSON geometry hasil karo
    final geometry = json['geometry'] as Map<String, dynamic>;

    if (geometry['type'] != 'LineString') {
      throw FormatException('Invalid route geometry.');
    }

    // GeoJSON coordinates ki list
    final rawCoordinates = geometry['coordinates'] as List;

    final List<LatLng> points = [];

    // Har coordinate ko Flutter LatLng mein convert karo
    for (final coordinate in rawCoordinates) {
      // GeoJSON mein longitude pehle hoti hai
      final longitude = (coordinate[0] as num).toDouble();

      final latitude = (coordinate[1] as num).toDouble();

      points.add(LatLng(latitude, longitude));
    }

    // Route draw karne ke liye minimum 2 points
    if (points.length < 2) {
      throw FormatException('Incomplete route geometry.');
    }

    return RouteOption(
      routeIndex: json['routeIndex'] as int,

      distanceMeters: (json['distanceMeters'] as num).toDouble(),

      durationSeconds: (json['durationSeconds'] as num).toDouble(),

      coordinates: points,

      legs: (json['legs'] as List).map((item) {
        return RouteLeg.fromJson(item as Map<String, dynamic>);
      }).toList(),
    );
  }

  // Meters ko kilometers mein convert karo
  double get distanceKm {
    return distanceMeters / 1000;
  }

  // Seconds ko minutes mein convert karo
  double get durationMinutes {
    return durationSeconds / 60;
  }
}

// ==========================================
// ROUTE LEG
// ==========================================

class RouteLeg {
  final double distanceMeters;

  final double durationSeconds;

  RouteLeg({required this.distanceMeters, required this.durationSeconds});

  factory RouteLeg.fromJson(Map<String, dynamic> json) {
    return RouteLeg(
      distanceMeters: (json['distanceMeters'] as num).toDouble(),

      durationSeconds: (json['durationSeconds'] as num).toDouble(),
    );
  }
}

// ==========================================
// SNAPPED WAYPOINT
// ==========================================

class RouteWaypoint {
  final double latitude;

  final double longitude;

  final double snapDistanceMeters;

  RouteWaypoint({
    required this.latitude,
    required this.longitude,
    required this.snapDistanceMeters,
  });

  factory RouteWaypoint.fromJson(Map<String, dynamic> json) {
    return RouteWaypoint(
      latitude: (json['latitude'] as num).toDouble(),

      longitude: (json['longitude'] as num).toDouble(),

      snapDistanceMeters: (json['snapDistanceMeters'] as num).toDouble(),
    );
  }

  // Road par snapped coordinates
  LatLng get point {
    return LatLng(latitude, longitude);
  }
}
