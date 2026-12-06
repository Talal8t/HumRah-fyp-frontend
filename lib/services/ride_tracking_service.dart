import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class RideTrackingService {
  final ProtectedApiService protectedApi;

  RideTrackingService({required this.protectedApi});

  // =====================================
  // 1. ENABLE / DISABLE LOCATION SHARING
  // =====================================

  Future<Map<String, dynamic>> setSharing({
    required int rideId,
    int? bookingId,
    required bool enabled,
  }) async {
    final response = await protectedApi.put(
      '/api/rides/$rideId/tracking/sharing',
      {'bookingId': bookingId, 'enabled': enabled},
    );

    return readResponse(response.statusCode, response.body);
  }

  // =====================================
  // 2. UPDATE GPS LOCATION
  // =====================================

  Future<Map<String, dynamic>> updateLocation({
    required int rideId,
    int? bookingId,
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    required DateTime capturedAt,
    int? headingDegrees,
    double? speedKmh,
  }) async {
    // Device ki actual GPS location send karo
    final response = await protectedApi.post(
      '/api/rides/$rideId/tracking/location',
      {
        'bookingId': bookingId,
        'latitude': latitude,
        'longitude': longitude,
        'accuracyMeters': accuracyMeters,

        // GPS sample ka original time UTC mein bhejo
        'capturedAt': capturedAt.toUtc().toIso8601String(),

        'headingDegrees': ?headingDegrees,

        'speedKmh': ?speedKmh,
      },
    );

    return readResponse(response.statusCode, response.body);
  }

  // =====================================
  // 3. GET LIVE TRACKING INFORMATION
  // =====================================

  Future<Map<String, dynamic>> getTracking(int rideId) async {
    final response = await protectedApi.get('/api/rides/$rideId/tracking');

    final data = readResponse(response.statusCode, response.body);

    // Requested ride aur riders list verify karo
    if (data['rideShareId'] != rideId || data['riders'] is! List) {
      throw StateError('Invalid tracking response.');
    }

    return data;
  }

  // =====================================
  // 4. COMMON RESPONSE HANDLING
  // =====================================

  Map<String, dynamic> readResponse(int statusCode, String body) {
    if (statusCode == 200) {
      final data = jsonDecode(body);

      if (data is Map<String, dynamic>) {
        return data;
      }

      throw StateError('Invalid location response.');
    }

    if (statusCode == 401) {
      throw ApiResponseException(statusCode, 'Please log in again.');
    }

    String message = 'Unable to perform tracking operation.';

    if (statusCode == 403) {
      message = 'Location sharing is not permitted.';
    } else if (statusCode == 404) {
      message = 'Ride or booking not found.';
    } else if (statusCode == 409) {
      message = 'Tracking is unavailable in the current journey state.';
    }

    // Backend ka actual error message retrieve karo
    try {
      final data = jsonDecode(body);

      if (data is Map && data['message'] is String) {
        message = data['message'] as String;
      }
    } catch (_) {
      // Invalid JSON ho to default message use karo
    }

    throw ApiResponseException(statusCode, message);
  }
}
