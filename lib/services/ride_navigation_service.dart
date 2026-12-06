import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class RideNavigationService {
  final ProtectedApiService protectedApi;

  RideNavigationService({required this.protectedApi});

  // 1. Backend ki saved navigation state hasil karo.
  Future<Map<String, dynamic>> getNavigation(int rideId) async {
    final response = await protectedApi.get(
      '/api/rides/$rideId/tracking/navigation',
    );
    return readResponse(response.statusCode, response.body, rideId);
  }

  // 2. Driver ki latest uploaded GPS location process karwao.
  // Backend route progress aur zaroori rerouting manage karega.
  Future<Map<String, dynamic>> processNavigation(int rideId) async {
    final response = await protectedApi.post(
      '/api/rides/$rideId/tracking/navigation/process',
      {},
      timeout: ProtectedApiService.routingTimeout,
    );
    return readResponse(response.statusCode, response.body, rideId);
  }

  // 3. Dono endpoints ka response aik method se validate karo.
  Map<String, dynamic> readResponse(int statusCode, String body, int rideId) {
    if (statusCode == 200) {
      final data = jsonDecode(body);
      if (data is Map<String, dynamic> &&
          data['rideShareId'] == rideId &&
          data['status'] is String &&
          data['hasFreshDriverLocation'] is bool &&
          data['isRouteUsable'] is bool &&
          data['isReroutingRequired'] is bool) {
        return data;
      }
      throw StateError('Invalid navigation response.');
    }
    if (statusCode == 401) {
      throw StateError('Please log in again.');
    }
    String message = 'Navigation is unavailable.';
    if (statusCode == 403) {
      message = 'Navigation access is not permitted.';
    } else if (statusCode == 404) {
      message = 'Ride not found.';
    } else if (statusCode == 409) {
      message = 'Navigation is not available in the current ride state.';
    }
    try {
      final data = jsonDecode(body);
      if (data is Map && data['message'] is String) {
        message = data['message'] as String;
      }
    } catch (_) {
      // JSON error message na mile to default message use karo.
    }
    throw StateError(message);
  }
}
