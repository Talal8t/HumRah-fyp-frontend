import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:fyp/services/protected_api_service.dart';

class SavedPlacesService {
  final ProtectedApiService protectedApi;

  SavedPlacesService({required this.protectedApi});

  // API ke common paths
  static const String locationsPath = '/api/profile/saved-locations';

  static const String routesPath = '/api/profile/saved-routes';

  // ==========================================
  // 1. GET ALL SAVED LOCATIONS
  // ==========================================

  Future<List<Map<String, dynamic>>> getSavedLocations() async {
    final response = await protectedApi.get(locationsPath);

    return readList(response, 'savedLocationId');
  }

  // ==========================================
  // 2. GET SINGLE SAVED LOCATION
  // ==========================================

  Future<Map<String, dynamic>> getSavedLocation(int id) async {
    validateId(id);

    final response = await protectedApi.get('$locationsPath/$id');

    return readRecord(response, 200, 'savedLocationId', expectedId: id);
  }

  // ==========================================
  // 3. CREATE SAVED LOCATION
  // ==========================================

  Future<Map<String, dynamic>> createSavedLocation({
    required String label,
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    // Location ka request body prepare karo
    final body = locationBody(
      label: label,
      address: address,
      latitude: latitude,
      longitude: longitude,
    );

    final response = await protectedApi.post(locationsPath, body);

    return readRecord(response, 201, 'savedLocationId');
  }

  // ==========================================
  // 4. UPDATE SAVED LOCATION
  // ==========================================

  Future<Map<String, dynamic>> updateSavedLocation(
    int id, {
    required String label,
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    validateId(id);

    final body = locationBody(
      label: label,
      address: address,
      latitude: latitude,
      longitude: longitude,
    );

    final response = await protectedApi.put('$locationsPath/$id', body);

    return readRecord(response, 200, 'savedLocationId', expectedId: id);
  }

  // ==========================================
  // 5. DELETE SAVED LOCATION
  // ==========================================

  Future<void> deleteSavedLocation(int id) async {
    validateId(id);

    final response = await protectedApi.delete('$locationsPath/$id');

    // Delete successful hone par 204 milta hai
    if (response.statusCode != 204) {
      throwResponseError(response);
    }
  }

  // ==========================================
  // 6. GET ALL SAVED ROUTES
  // ==========================================

  Future<List<Map<String, dynamic>>> getSavedRoutes() async {
    final response = await protectedApi.get(routesPath);

    return readList(response, 'savedRouteId');
  }

  // ==========================================
  // 7. GET SINGLE SAVED ROUTE
  // ==========================================

  Future<Map<String, dynamic>> getSavedRoute(int id) async {
    validateId(id);

    final response = await protectedApi.get('$routesPath/$id');

    return readRecord(response, 200, 'savedRouteId', expectedId: id);
  }

  // ==========================================
  // 8. CREATE SAVED ROUTE
  // ==========================================

  Future<Map<String, dynamic>> createSavedRoute({
    required String routeName,
    required String origin,
    required String destination,
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
    List<Map<String, dynamic>> stopovers = const [],
  }) async {
    final body = routeBody(
      routeName: routeName,
      origin: origin,
      destination: destination,
      originLatitude: originLatitude,
      originLongitude: originLongitude,
      destinationLatitude: destinationLatitude,
      destinationLongitude: destinationLongitude,
      stopovers: stopovers,
    );

    final response = await protectedApi.post(routesPath, body);

    return readRecord(response, 201, 'savedRouteId');
  }

  // ==========================================
  // 9. UPDATE SAVED ROUTE
  // ==========================================

  Future<Map<String, dynamic>> updateSavedRoute(
    int id, {
    required String routeName,
    required String origin,
    required String destination,
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
    List<Map<String, dynamic>> stopovers = const [],
  }) async {
    validateId(id);

    final body = routeBody(
      routeName: routeName,
      origin: origin,
      destination: destination,
      originLatitude: originLatitude,
      originLongitude: originLongitude,
      destinationLatitude: destinationLatitude,
      destinationLongitude: destinationLongitude,
      stopovers: stopovers,
    );

    final response = await protectedApi.put('$routesPath/$id', body);

    return readRecord(response, 200, 'savedRouteId', expectedId: id);
  }

  // ==========================================
  // 10. DELETE SAVED ROUTE
  // ==========================================

  Future<void> deleteSavedRoute(int id) async {
    validateId(id);

    final response = await protectedApi.delete('$routesPath/$id');

    if (response.statusCode != 204) {
      throwResponseError(response);
    }
  }

  // ==========================================
  // 11. LOCATION REQUEST BODY
  // ==========================================

  Map<String, dynamic> locationBody({
    required String label,
    required String address,
    required double latitude,
    required double longitude,
  }) {
    // Text aur coordinates validate karo
    validateCoordinates(latitude, longitude);

    return {
      'label': validateText(label, 'Label', 100),
      'address': validateText(address, 'Address', 300),
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // ==========================================
  // 12. ROUTE REQUEST BODY
  // ==========================================

  Map<String, dynamic> routeBody({
    required String routeName,
    required String origin,
    required String destination,
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
    required List<Map<String, dynamic>> stopovers,
  }) {
    // Starting aur ending points validate karo
    validateCoordinates(originLatitude, originLongitude);

    validateCoordinates(destinationLatitude, destinationLongitude);

    // Backend maximum 5 stopovers allow karta hai
    if (stopovers.length > 5) {
      throw ArgumentError('Maximum five stopovers are allowed.');
    }

    final List<Map<String, dynamic>> points = [];

    // Har stopover separately validate karo
    for (final stop in stopovers) {
      final name = stop['locationName'];

      final latitude = stop['latitude'];

      final longitude = stop['longitude'];

      if (name is! String || latitude is! num || longitude is! num) {
        throw ArgumentError('Invalid stopover.');
      }

      validateCoordinates(latitude.toDouble(), longitude.toDouble());

      points.add({
        'locationName': validateText(name, 'Stopover name', 200),

        'latitude': latitude,

        'longitude': longitude,
      });
    }

    return {
      'routeName': validateText(routeName, 'Route name', 100),

      'origin': validateText(origin, 'Origin', 200),

      'destination': validateText(destination, 'Destination', 200),

      'originLatitude': originLatitude,

      'originLongitude': originLongitude,

      'destinationLatitude': destinationLatitude,

      'destinationLongitude': destinationLongitude,

      'stopovers': points,
    };
  }

  // ==========================================
  // 13. VALIDATE ID
  // ==========================================

  void validateId(int id) {
    if (id <= 0) {
      throw ArgumentError('Invalid saved place ID.');
    }
  }

  // ==========================================
  // 14. VALIDATE TEXT
  // ==========================================

  String validateText(String value, String field, int maxLength) {
    // Extra spaces remove karo
    final text = value.trim();

    if (text.isEmpty) {
      throw ArgumentError('$field is required.');
    }

    if (text.length > maxLength) {
      throw ArgumentError('$field cannot exceed $maxLength characters.');
    }

    return text;
  }

  // ==========================================
  // 15. VALIDATE COORDINATES
  // ==========================================

  void validateCoordinates(double latitude, double longitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw ArgumentError('Invalid coordinates.');
    }
  }

  // ==========================================
  // 16. READ LIST RESPONSE
  // ==========================================

  List<Map<String, dynamic>> readList(http.Response response, String idKey) {
    if (response.statusCode != 200) {
      throwResponseError(response);
    }

    final data = jsonDecode(response.body);

    // Backend direct JSON array return karta hai
    if (data is! List) {
      throw StateError('Invalid saved places response.');
    }

    final List<Map<String, dynamic>> records = [];

    for (final item in data) {
      records.add(validateRecord(item, idKey));
    }

    return records;
  }

  // ==========================================
  // 17. READ SINGLE RECORD RESPONSE
  // ==========================================

  Map<String, dynamic> readRecord(
    http.Response response,
    int expectedStatus,
    String idKey, {
    int? expectedId,
  }) {
    if (response.statusCode != expectedStatus) {
      throwResponseError(response);
    }

    final data = jsonDecode(response.body);

    final record = validateRecord(data, idKey);

    // Update ya GET response same record ki honi chahiye
    if (expectedId != null && record[idKey] != expectedId) {
      throw StateError('Unexpected saved place ID.');
    }

    return record;
  }

  // ==========================================
  // 18. VALIDATE RESPONSE RECORD
  // ==========================================

  Map<String, dynamic> validateRecord(dynamic data, String idKey) {
    if (data is! Map<String, dynamic>) {
      throw StateError('Invalid saved place record.');
    }

    final id = data[idKey];

    if (id is! int || id <= 0) {
      throw StateError('Invalid saved place ID.');
    }

    if (idKey == 'savedLocationId') {
      if (data['label'] is! String ||
          data['address'] is! String ||
          data['latitude'] is! num ||
          data['longitude'] is! num) {
        throw StateError('Invalid location response.');
      }
    }

    if (idKey == 'savedRouteId') {
      if (data['routeName'] is! String ||
          data['origin'] is! String ||
          data['destination'] is! String ||
          data['originLatitude'] is! num ||
          data['originLongitude'] is! num ||
          data['destinationLatitude'] is! num ||
          data['destinationLongitude'] is! num ||
          data['stopovers'] is! List) {
        throw StateError('Invalid route response.');
      }
    }

    return data;
  }

  // ==========================================
  // 19. COMMON ERROR HANDLING
  // ==========================================

  Never throwResponseError(http.Response response) {
    String message = 'Unable to complete saved place operation.';

    switch (response.statusCode) {
      case 400:
        message = 'Invalid saved place details.';
        break;

      case 401:
        message = 'Please log in again.';
        break;

      case 403:
        message = 'Access denied.';
        break;

      case 404:
        message = 'Saved place not found.';
        break;

      case 409:
        message = 'Saved places limit reached.';
        break;

      case 503:
        message = 'Saved places are currently unavailable.';
        break;
    }

    // Backend ka actual error message retrieve karo
    try {
      final data = jsonDecode(response.body);

      if (data is Map && data['message'] is String) {
        message = data['message'];
      }
    } catch (_) {
      // Invalid JSON ho toh default message use karo
    }

    throw ApiResponseException(response.statusCode, message);
  }
}
