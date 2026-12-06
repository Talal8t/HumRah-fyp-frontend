import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class DriverMatchingService {
  final ProtectedApiService protectedApi;

  DriverMatchingService({required this.protectedApi});

  // ==========================================
  // FIND MATCHING RIDERS
  // ==========================================

  Future<Map<String, dynamic>> findMatchingRiders(int rideId) async {
    // Published ride ki ID validate karo
    if (rideId <= 0) {
      throw StateError('Invalid ride ID.');
    }

    // Backend ko authenticated GET request bhejo
    final response = await protectedApi.get(
      '/api/matching/driver/$rideId/riders',
      timeout: ProtectedApiService.matchingTimeout,
    );

    // Matching successfully complete hui
    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      // Backend response ka format check karo
      if (result is! Map<String, dynamic> || result['matches'] is! List) {
        throw const FormatException('Invalid matching response.');
      }

      // Complete matching response return karo
      return result;
    }

    // Session expire ho gayi
    if (response.statusCode == 401) {
      throw StateError('Session expired. Please log in again.');
    }

    // Driver ki published ride nahi mili
    if (response.statusCode == 404) {
      throw StateError('Ride not found.');
    }

    // Ride expired ya matching ke liye unavailable hai
    if (response.statusCode == 409) {
      throw StateError('Ride is no longer available for matching.');
    }

    throw StateError('Unable to load matching riders.');
  }
}
