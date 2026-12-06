import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fyp/services/protected_api_service.dart';

class RideLifecycleService {
  final ProtectedApiService protectedApi;

  RideLifecycleService({required this.protectedApi});

  // =====================================
  // 1. GET CURRENT RIDE STATE
  // =====================================

  Future<Map<String, dynamic>> getRideState(int rideId) async {
    final response = await protectedApi.get('/api/rides/$rideId/lifecycle');

    debugPrint('Lifecycle Status: ${response.statusCode}');

    final data = readResponse(response.statusCode, response.body, rideId);

    // JSON ko readable format mein convert karo
    final formattedJson = const JsonEncoder.withIndent('  ').convert(data);

    // Har line separately print karo taake output truncate na ho
    for (final line in formattedJson.split('\n')) {
      debugPrint(line);
    }

    return data;
  }

  // =====================================
  // 2. START RIDE
  // =====================================

  Future<Map<String, dynamic>> startRide(int rideId) async {
    return performAction(rideId, 'start');
  }

  // =====================================
  // 3. ARRIVE AT PASSENGER PICKUP
  // =====================================

  Future<Map<String, dynamic>> arriveAtPickup(int rideId, int bookingId) async {
    return performAction(rideId, 'bookings/$bookingId/arrive');
  }

  // =====================================
  // 4. PICK UP PASSENGER
  // =====================================

  Future<Map<String, dynamic>> pickupPassenger(
    int rideId,
    int bookingId,
  ) async {
    return performAction(rideId, 'bookings/$bookingId/pickup');
  }

  // =====================================
  // 5. DROP OFF PASSENGER
  // =====================================

  Future<Map<String, dynamic>> dropoffPassenger(
    int rideId,
    int bookingId,
  ) async {
    return performAction(rideId, 'bookings/$bookingId/drop-off');
  }

  // =====================================
  // 6. MARK PASSENGER NO SHOW
  // =====================================

  Future<Map<String, dynamic>> markNoShow(int rideId, int bookingId) async {
    return performAction(rideId, 'bookings/$bookingId/no-show');
  }

  // =====================================
  // 7. COMPLETE RIDE
  // =====================================

  Future<Map<String, dynamic>> completeRide(int rideId) async {
    return performAction(rideId, 'complete');
  }

  // =====================================
  // 8. COMMON POST REQUEST
  // =====================================

  Future<Map<String, dynamic>> performAction(int rideId, String action) async {
    // Backend ko lifecycle command bhejo
    final response = await protectedApi.post(
      '/api/rides/$rideId/lifecycle/$action',
      {},
    );

    // Backend ki updated ride state return karo
    return readResponse(response.statusCode, response.body, rideId);
  }

  // =====================================
  // 9. COMMON RESPONSE HANDLING
  // =====================================

  Map<String, dynamic> readResponse(int statusCode, String body, int rideId) {
    // Successful backend response
    if (statusCode == 200) {
      final result = jsonDecode(body);

      // Actual ride aur passengers verify karo
      if (result is Map<String, dynamic> &&
          result['rideShareId'] == rideId &&
          result['rideStatus'] is String &&
          result['passengers'] is List) {
        return result;
      }

      throw StateError('Invalid lifecycle response. Refresh ride state.');
    }

    // Session expire ho gayi
    if (statusCode == 401) {
      throw ApiResponseException(statusCode, 'Please log in again.');
    }

    // Default error message
    String message = 'Unable to perform ride operation.';

    if (statusCode == 403) {
      message = 'You are not allowed to perform this action.';
    }

    if (statusCode == 404) {
      message = 'Ride or booking not found.';
    }

    if (statusCode == 409) {
      message = 'Action is not available in the current ride state.';
    }

    // Backend ka actual error message retrieve karo
    try {
      final result = jsonDecode(body);

      if (result is Map && result['message'] is String) {
        message = result['message'];
      }
    } catch (_) {
      // Invalid JSON ho to default message use karo
    }

    throw ApiResponseException(statusCode, message);
  }
}
