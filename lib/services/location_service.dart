import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/place_result.dart';

class LocationService {
  // API key runtime configuration se aayegi
  static const String _apiKey = '664beec222d449ca85b9fe4d87c044e0';

  // Web par native plugin available nahi; fallback ko construct hone do.
  late final Geocoding _native = Geocoding();
  final http.Client _client = http.Client();

  // =========================================
  // 1. NATIVE GEOCODING ONLY
  // Address -> Coordinates
  // =========================================

  Future<PlaceResult?> geocodeNative(String address) async {
    final query = address.trim();
    if (query.isEmpty || kIsWeb) return null;

    try {
      // Sirf Android/iOS native geocoder use hoga
      // Geoapify yahan call nahi hogi
      final locations = await _native.locationFromAddress(query);

      if (locations.isEmpty) return null;

      final first = locations.first;

      return PlaceResult(
        address: query,
        point: LatLng(first.latitude, first.longitude),
        source: 'native',
      );
    } catch (e) {
      debugPrint('Native geocoding failed: $e');
      return null;
    }
  }

  // =========================================
  // 2. GEOAPIFY GEOCODING ONLY
  // Address -> Coordinates
  // =========================================

  Future<PlaceResult?> geocodeGeoapify(String address) async {
    final query = address.trim();
    if (query.isEmpty) return null;

    // Native geocoding yahan use nahi hogi
    final results = await _requestGeoapify('/v1/geocode/search', {
      'text': query,
      'limit': '1',
      'filter': 'countrycode:pk',
    });

    if (results.isEmpty) return null;

    return results.first;
  }

  // =========================================
  // 3. OPTIONAL FALLBACK METHOD
  // Native -> Geoapify
  // =========================================

  Future<PlaceResult?> resolveAddress(String address) async {
    final query = address.trim();
    if (query.isEmpty) return null;

    // Direct coordinates input handle karo
    final coordinates = _parseCoordinates(query);

    if (coordinates != null) {
      return PlaceResult(
        address: query,
        point: coordinates,
        source: 'coordinates',
      );
    }

    try {
      final result = await geocodeGeoapify(query);
      if (result != null) return result;
    } catch (error) {
      debugPrint('Geoapify search failed: $error');
    }
    return geocodeNative(query);
  }

  // =========================================
  // 4. NATIVE REVERSE GEOCODING ONLY
  // Coordinates -> Address
  // =========================================

  Future<PlaceResult?> reverseNative(LatLng point) async {
    if (kIsWeb) return null;
    try {
      final places = await _native.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );

      if (places.isEmpty) return null;

      final place = places.first;

      // Address ke empty aur duplicate parts hatao
      final parts = [
        place.name,
        place.street,
        place.subLocality,
        place.locality,
        place.administrativeArea,
        place.country,
      ];

      final address = parts
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .where(
            (value) => !RegExp(r'^[A-Z0-9]{4,8}\+[A-Z0-9]{2,}').hasMatch(value),
          )
          .toSet()
          .take(3)
          .join(', ');

      if (address.isEmpty) return null;

      return PlaceResult(address: address, point: point, source: 'native');
    } catch (e) {
      debugPrint('Native reverse failed: $e');
      return null;
    }
  }

  // =========================================
  // 5. GEOAPIFY REVERSE GEOCODING ONLY
  // Coordinates -> Address
  // =========================================

  Future<PlaceResult?> reverseGeoapify(LatLng point) async {
    final results = await _requestGeoapify('/v1/geocode/reverse', {
      'lat': point.latitude.toString(),
      'lon': point.longitude.toString(),
      'limit': '1',
    });

    if (results.isEmpty) return null;

    return PlaceResult(
      // Original map-tap point preserve karo
      address: results.first.address,
      point: point,
      source: 'geoapify',
    );
  }

  // =========================================
  // 6. OPTIONAL REVERSE FALLBACK
  // Native -> Geoapify -> Coordinates
  // =========================================

  Future<PlaceResult> reverseGeocode(LatLng point) async {
    final nativeResult = await reverseNative(point);

    if (nativeResult != null) {
      return nativeResult;
    }

    try {
      final geoapifyResult = await reverseGeoapify(point);

      if (geoapifyResult != null) {
        return geoapifyResult;
      }
    } catch (e) {
      debugPrint('Geoapify reverse failed: $e');
    }

    // Dono fail ho jayein to coordinates show karo
    return PlaceResult(
      address:
          '${point.latitude.toStringAsFixed(5)}, '
          '${point.longitude.toStringAsFixed(5)}',
      point: point,
      source: 'coordinates',
    );
  }

  // =========================================
  // 7. GEOAPIFY AUTOCOMPLETE ONLY
  // Multiple search suggestions
  // =========================================

  Future<List<PlaceResult>> autocompleteGeoapify(String text) async {
    final query = text.trim();

    if (query.length < 3) return [];

    return _requestGeoapify('/v1/geocode/autocomplete', {
      'text': query,
      'limit': '5',
      'filter': 'countrycode:pk',
    });
  }

  // =========================================
  // 8. AUTOCOMPLETE WITH NATIVE BACKUP
  // Existing Driver Home compatible
  // =========================================

  Future<List<PlaceResult>> searchSuggestions(String text) async {
    final query = text.trim();

    if (query.length < 3) return [];

    try {
      final suggestions = await autocompleteGeoapify(query);

      if (suggestions.isNotEmpty) {
        return suggestions;
      }
    } catch (e) {
      debugPrint('Geoapify autocomplete failed: $e');
    }

    // Native multiple autocomplete nahi deta
    // Sirf aik resolved result fallback mein do
    final native = await geocodeNative(query);

    if (native != null) return [native];

    return [];
  }

  // =========================================
  // 9. GEOAPIFY SHARED HTTP HELPER
  // Sirf Geoapify methods ye use karenge
  // =========================================

  Future<List<PlaceResult>> _requestGeoapify(
    String path,
    Map<String, String> parameters,
  ) async {
    if (_apiKey.isEmpty) {
      throw StateError('GEOAPIFY_API_KEY is missing');
    }

    final uri = Uri.https('api.geoapify.com', path, {
      ...parameters,
      'format': 'geojson',
      'apiKey': _apiKey,
    });

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw StateError('Geoapify HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    final features = data['features'] as List<dynamic>? ?? [];

    final results = <PlaceResult>[];

    for (final feature in features) {
      if (feature is! Map) continue;

      final properties = feature['properties'];
      final geometry = feature['geometry'];

      if (properties is! Map || geometry is! Map) {
        continue;
      }

      final rawCoordinates = geometry['coordinates'];

      if (rawCoordinates is! List || rawCoordinates.length < 2) {
        continue;
      }

      // GeoJSON longitude pehle, latitude baad mein
      final longitude = rawCoordinates[0];
      final latitude = rawCoordinates[1];

      if (longitude is! num || latitude is! num) {
        continue;
      }

      final parts = <String>{};
      for (final key in ['name', 'street', 'suburb', 'city']) {
        final part = properties[key]?.toString().trim() ?? '';
        if (part.isNotEmpty &&
            !RegExp(r'^[A-Z0-9]{4,8}\+[A-Z0-9]{2,}').hasMatch(part)) {
          parts.add(part);
        }
      }
      final address = parts.isEmpty
          ? (properties['formatted']?.toString().split(',').take(2).join(',') ??
                '')
          : parts.take(3).join(', ');

      if (address.isEmpty) continue;

      results.add(
        PlaceResult(
          address: address,
          point: LatLng(latitude.toDouble(), longitude.toDouble()),
          source: 'geoapify',
        ),
      );
    }

    return results;
  }

  // =========================================
  // 10. CURRENT GPS LOCATION
  // =========================================

  Future<LatLng> getCurrentLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();

    if (!enabled) {
      throw StateError('Please enable GPS');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError('Location permission not granted');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    return LatLng(position.latitude, position.longitude);
  }

  // =========================================
  // 11. DIRECT LAT,LNG INPUT
  // =========================================

  LatLng? _parseCoordinates(String value) {
    final match = RegExp(r'^(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)$')
        .firstMatch(value);

    if (match == null) return null;

    final lat = double.tryParse(match.group(1)!);
    final lon = double.tryParse(match.group(2)!);

    if (lat == null || lon == null) return null;

    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
      return null;
    }

    return LatLng(lat, lon);
  }

  void dispose() {
    _client.close();
  }
}
