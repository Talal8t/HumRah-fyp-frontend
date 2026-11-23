import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

class RouteCorridorResult {
  final double distanceMeters;
  final LatLng nearestRoutePoint;

  const RouteCorridorResult({
    required this.distanceMeters,
    required this.nearestRoutePoint,
  });

  bool isWithin(double limitMeters) {
    return distanceMeters <= limitMeters;
  }
}

class RouteCorridorValidator {
  // HumRah ki strict stopover limit
  static const double maxDistanceMeters = 500.0;

  static const double _earthRadius = 6371000.0;
  static const double _toRadians = math.pi / 180.0;

  // ===========================================
  // SELECTED POINT SE ROAD ROUTE KI DISTANCE
  // ===========================================

  static RouteCorridorResult? measure({
    required LatLng point,
    required List<LatLng> routePoints,
  }) {
    // Road geometry zaroori hai.
    // Sirf pickup/destination ka straight line
    // acceptable route nahi hai.
    if (routePoints.length < 2) return null;

    final latitudeRadians = point.latitude * _toRadians;

    // Rawalpindi/Islamabad ke regional distances
    // ke liye local meter projection use karte hain.
    final cosLatitude = math
        .cos(latitudeRadians)
        .abs()
        .clamp(0.000001, 1.0)
        .toDouble();

    double xMeters(LatLng p) {
      return (p.longitude - point.longitude) *
          _toRadians *
          _earthRadius *
          cosLatitude;
    }

    double yMeters(LatLng p) {
      return (p.latitude - point.latitude) * _toRadians * _earthRadius;
    }

    double minimumDistance = double.infinity;

    // Closest point ki coordinates
    LatLng? nearestPoint;

    // Har consecutive road segment check karo.
    for (int i = 0; i < routePoints.length - 1; i++) {
      final a = routePoints[i];
      final b = routePoints[i + 1];

      final ax = xMeters(a);
      final ay = yMeters(a);

      final bx = xMeters(b);
      final by = yMeters(b);

      final dx = bx - ax;
      final dy = by - ay;

      final segmentLengthSquared = dx * dx + dy * dy;

      double t = 0;

      if (segmentLengthSquared > 0) {
        // Selected point ka nearest projection
        // road segment par find karo.
        t = ((-ax * dx - ay * dy) / segmentLengthSquared)
            .clamp(0.0, 1.0)
            .toDouble();
      }

      final nearestX = ax + t * dx;
      final nearestY = ay + t * dy;

      final distance = math.sqrt(nearestX * nearestX + nearestY * nearestY);

      if (distance < minimumDistance) {
        minimumDistance = distance;

        // Nearest point ko LatLng mein convert karo.
        nearestPoint = LatLng(
          point.latitude + nearestY / (_earthRadius * _toRadians),
          point.longitude +
              nearestX / (_earthRadius * _toRadians * cosLatitude),
        );
      }
    }

    if (nearestPoint == null) return null;

    return RouteCorridorResult(
      distanceMeters: minimumDistance,
      nearestRoutePoint: nearestPoint,
    );
  }

  // ===========================================
  // ALLOWED OR NOT ALLOWED
  // ===========================================

  static bool isAllowed({
    required LatLng point,
    required List<LatLng> routePoints,
  }) {
    final result = measure(point: point, routePoints: routePoints);

    if (result == null) return false;

    // Exactly 500m allowed, 500m se zyada not allowed
    return result.isWithin(maxDistanceMeters);
  }
}
