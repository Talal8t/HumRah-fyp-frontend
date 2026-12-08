import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class MatchingService {
  final ProtectedApiService protectedApi;

  MatchingService({required this.protectedApi});

  // ==========================================
  // FIND MATCHING DRIVER RIDES
  // ==========================================

  Future<Map<String, dynamic>> findMatchingRides(int tripPlanId) async {
    final response = await protectedApi.get(
      '/api/matching/rider/$tripPlanId/rides',
      timeout: ProtectedApiService.matchingTimeout,
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is Map<String, dynamic> && result['matches'] is List) {
        return result;
      }

      throw StateError('Invalid matching response.');
    }

    throw StateError(
      getErrorMessage(
        utf8.decode(response.bodyBytes),
        'Unable to find matching rides.',
      ),
    );
  }

  // ==========================================
  // SEND RIDE REQUEST
  // ==========================================

  Future<Map<String, dynamic>> sendRideRequest(
    Map<String, dynamic> data,
  ) async {
    final response = await protectedApi.post(
      '/api/ride-requests',
      data,
      timeout: ProtectedApiService.routingTimeout,
    );

    if (response.statusCode == 201) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is Map<String, dynamic> &&
          result['requestId'] is int &&
          result['requestId'] > 0 &&
          result['rideShareId'] == data['rideShareId'] &&
          result['tripPlanId'] == data['tripPlanId']) {
        return result;
      }

      throw Exception('Request creation could not be confirmed.');
    }

    if ([400, 401, 403, 404, 409, 422].contains(response.statusCode)) {
      throw StateError(
        getErrorMessage(
          utf8.decode(response.bodyBytes),
          'Unable to send ride request.',
        ),
      );
    }

    // Unknown response par automatic retry nahi karni
    throw Exception('Request creation could not be confirmed.');
  }

  // ==========================================
  // GET OUTGOING REQUESTS
  // ==========================================

  Future<List<Map<String, dynamic>>> getOutgoingRequests() async {
    final response = await protectedApi.get(
      '/api/ride-requests?direction=outgoing',
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is List) {
        return List<Map<String, dynamic>>.from(result);
      }
    }

    throw StateError('Unable to load sent requests.');
  }

  // ==========================================
  // READ BACKEND ERROR MESSAGE
  // ==========================================

  String getErrorMessage(String body, String defaultMessage) {
    try {
      final result = jsonDecode(body);

      if (result is Map) {
        if (result['message'] is String) {
          return result['message'];
        }

        if (result['title'] is String) {
          return result['title'];
        }
      }
    } catch (_) {
      // Default message use karo
    }

    return defaultMessage;
  }
}
