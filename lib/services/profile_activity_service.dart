import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class ProfileActivityService {
  final ProtectedApiService protectedApi;

  ProfileActivityService({required this.protectedApi});

  // Driver ki actual activity backend se retrieve karo
  Future<Map<String, dynamic>> getDriverActivity() async {
    final response = await protectedApi.get('/api/profile/driver/activity');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is! Map<String, dynamic>) {
        throw FormatException('Invalid activity response.');
      }

      // Required response fields validate karo
      if (result['role'] != 'Driver' ||
          result['totalRides'] is! int ||
          result['completedRides'] is! int ||
          result['ratingCount'] is! int ||
          result['history'] is! List ||
          result['receivedRatings'] is! List ||
          (result['averageRating'] != null &&
              result['averageRating'] is! num)) {
        throw FormatException('Invalid driver activity data.');
      }

      return result;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    if (response.statusCode == 404) {
      throw StateError('User not found.');
    }

    if (response.statusCode == 503) {
      throw StateError('Server temporarily unavailable. Please try again.');
    }

    throw Exception('Unable to load driver activity.');
  }

  Future<Map<String, dynamic>> getRiderActivity() async {
    final response = await protectedApi.get('/api/Profile/rider/activity');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic>) {
        return result;
      }
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load rider activity.');
  }
}
