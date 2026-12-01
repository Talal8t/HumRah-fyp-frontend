import 'package:latlong2/latlong.dart';

class LocationResult {
  final int id;
  final String name;
  final String category;

  final double latitude;
  final double longitude;

  final double? distanceMeters;

  LocationResult({
    required this.id,
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.distanceMeters,
  });

  // Backend JSON ko Dart object mein convert karo
  factory LocationResult.fromJson(Map<String, dynamic> json) {
    return LocationResult(
      id: json['id'] as int,

      name: json['name'] as String,

      category: json['category'] as String,

      latitude: (json['latitude'] as num).toDouble(),

      longitude: (json['longitude'] as num).toDouble(),

      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
    );
  }

  // Latitude aur longitude ko LatLng object mein convert karo
  LatLng get point {
    return LatLng(latitude, longitude);
  }
}
