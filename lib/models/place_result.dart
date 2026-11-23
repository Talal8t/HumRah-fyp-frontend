import 'package:latlong2/latlong.dart';

class PlaceResult {
  final String address;
  final LatLng point;
  final String source;

  const PlaceResult({
    required this.address,
    required this.point,
    required this.source,
  });
}
