import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class PickupEtaService {
  final ProtectedApiService protectedApi;

  PickupEtaService({required this.protectedApi});

  // Rider aur driver dono latest saved estimate read kar sakte hain.
  Future<Map<String, dynamic>> getEta(int rideId) async {
    final response = await protectedApi.get(
      '/api/rides/$rideId/tracking/pickup-eta',
    );
    return readResponse(response.statusCode, response.body, rideId);
  }

  // Sirf authorized driver backend se naya ETA calculate karwaye.
  Future<Map<String, dynamic>> refreshEta(int rideId) async {
    final response = await protectedApi.post(
      '/api/rides/$rideId/tracking/pickup-eta/refresh',
      {},
      timeout: ProtectedApiService.routingTimeout,
    );
    return readResponse(response.statusCode, response.body, rideId);
  }

  // Purane clients ki compatibility ke liye; active journey UI isay call nahin karti.
  Future<Map<String, dynamic>> completeDriverStop(
    int rideId,
    int stopId,
  ) async {
    final response = await protectedApi.post(
      '/api/rides/$rideId/tracking/driver-stops/$stopId/complete',
      {},
    );
    return readResponse(response.statusCode, response.body, rideId);
  }

  Map<String, dynamic> readResponse(int statusCode, String body, int rideId) {
    if (statusCode == 200) {
      final result = jsonDecode(body);
      if (result is Map<String, dynamic> &&
          result['rideShareId'] == rideId &&
          result['passengers'] is List &&
          result['hasFreshDriverLocation'] is bool) {
        return result;
      }
      throw StateError('Invalid pickup ETA response.');
    }
    if (statusCode == 401) {
      throw StateError('Please log in again.');
    }
    String message = 'Unable to load pickup estimate.';
    if (statusCode == 403) message = 'ETA access is not permitted.';
    if (statusCode == 404) message = 'Ride not found.';
    if (statusCode == 409) {
      message = 'ETA is not available in the current ride state.';
    }
    try {
      final result = jsonDecode(body);
      if (result is Map && result['message'] is String) {
        message = result['message'] as String;
      }
    } catch (_) {
      // Invalid JSON ho to default message use karo.
    }
    throw StateError(message);
  }
}
