import 'package:latlong2/latlong.dart';

class RoadRoute {
  final bool isSample;
  final String? id;
  // Road ki actual geometry / polyline points
  final List<LatLng> points;

  // OSRM se aane wale actual distance aur time
  final double distanceKm;
  final double durationMinutes;

  const RoadRoute({
    this.isSample = false,
    this.id,
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
  });
}
