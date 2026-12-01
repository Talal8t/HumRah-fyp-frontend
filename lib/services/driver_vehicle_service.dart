import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class DriverVehicleService {
  final ProtectedApiService protectedApi;

  DriverVehicleService({required this.protectedApi});

  // =====================================
  // GET ALL MY VEHICLES
  // =====================================

  Future<List<Map<String, dynamic>>> getMyVehicles() async {
    final response = await protectedApi.get('/api/driver/vehicles');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      // Backend response list honi chahiye
      if (result is! List) {
        throw FormatException('Invalid vehicles response.');
      }

      // JSON response ko Dart list mein convert karo
      return List<Map<String, dynamic>>.from(result);
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw Exception('Unable to load vehicles.');
  }

  // =====================================
  // GET SPECIFIC VEHICLE
  // =====================================

  Future<Map<String, dynamic>> getVehicleById(int vehicleId) async {
    final response = await protectedApi.get('/api/driver/vehicles/$vehicleId');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> && result['vehicleId'] == vehicleId) {
        return result;
      }

      throw FormatException('Invalid vehicle response.');
    }

    if (response.statusCode == 404) {
      throw StateError('Vehicle not found.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw Exception('Unable to load vehicle details.');
  }

  // Nayi vehicle database mein register karo
  Future<Map<String, dynamic>> registerVehicle(
    Map<String, dynamic> data,
  ) async {
    final response = await protectedApi.post('/api/driver/vehicles', data);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> && result['vehicleId'] is int) {
        return result;
      }

      throw FormatException('Invalid vehicle response.');
    }

    _handleVehicleError(response.statusCode, response.body);
  }

  // Existing vehicle database mein update karo
  Future<void> updateVehicle(int vehicleId, Map<String, dynamic> data) async {
    final response = await protectedApi.put(
      '/api/driver/vehicles/$vehicleId',
      data,
    );

    // Vehicle successfully update ho gayi
    if (response.statusCode == 204) {
      return;
    }

    _handleVehicleError(response.statusCode, response.body);
  }

  Never _handleVehicleError(int statusCode, String body) {
    if (statusCode == 401) {
      throw StateError('Please log in again.');
    }

    if (statusCode == 404) {
      throw StateError('Vehicle not found.');
    }

    if (statusCode == 400 || statusCode == 409) {
      String message = statusCode == 409
          ? 'Vehicle conflict. Refresh your vehicles.'
          : 'Invalid vehicle details.';

      try {
        final result = jsonDecode(body);

        if (result is Map<String, dynamic> && result['message'] is String) {
          message = result['message'];
        }
      } catch (_) {
        // Default error message use karo
      }

      throw StateError(message);
    }

    throw Exception('Unable to confirm vehicle save.');
  }

  // Vehicle ki current state change karo
  Future<Map<String, dynamic>> changeVehicleState(
    int vehicleId,
    String operation,
    String rowVersion,
  ) async {
    final response = await protectedApi.post(
      '/api/driver/vehicles/$vehicleId/$operation',
      {'rowVersion': rowVersion},
    );

    // Backend ne vehicle state update kar di
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> && result['vehicleId'] == vehicleId) {
        return result;
      }

      throw FormatException('Invalid vehicle response.');
    }

    // Previous lecture ka common error handler
    _handleVehicleError(response.statusCode, response.body);
  }
}
