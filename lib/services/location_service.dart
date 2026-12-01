import 'dart:convert';

import 'package:latlong2/latlong.dart';

import 'package:fyp/models/location_result.dart';
import 'package:fyp/services/protected_api_service.dart';

class LocationService {
  final ProtectedApiService protectedApi;

  LocationService({required this.protectedApi});

  // ==========================================
  // FORWARD GEOCODING
  // ==========================================

  Future<List<LocationResult>> searchLocations(String query) async {
    final text = query.trim();

    // Backend ki search validation follow karo
    if (text.length < 2 || text.length > 100) {
      return [];
    }

    // Query parameters ko safely encode karo
    final path = Uri(
      path: '/api/locations/search',

      queryParameters: {'query': text},
    ).toString();

    // JWT ke saath protected GET request bhejo
    final response = await protectedApi.get(path);

    if (response.statusCode == 200) {
      // UTF-8 decode karo taake Urdu names bhi correct hon
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));

      // Har JSON object ko LocationResult mein convert karo
      return data.map((item) {
        return LocationResult.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 400) {
      throw StateError('Invalid location search.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    if (response.statusCode == 503) {
      throw StateError('Location search is temporarily unavailable.');
    }

    throw StateError('Unable to search locations.');
  }

  // ==========================================
  // REVERSE GEOCODING
  // ==========================================

  Future<LocationResult?> reverseGeocode(LatLng point) async {
    final path = Uri(
      path: '/api/locations/reverse',

      queryParameters: {
        'latitude': point.latitude.toString(),

        'longitude': point.longitude.toString(),
      },
    ).toString();

    // Actual selected coordinates backend ko bhejo
    final response = await protectedApi.get(path);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      return LocationResult.fromJson(data);
    }

    // Nearby named location available nahi hai
    if (response.statusCode == 404) {
      return null;
    }

    if (response.statusCode == 400) {
      throw StateError('Invalid location coordinates.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    if (response.statusCode == 503) {
      throw StateError('Reverse geocoding is temporarily unavailable.');
    }

    throw StateError('Unable to identify location.');
  }
}
