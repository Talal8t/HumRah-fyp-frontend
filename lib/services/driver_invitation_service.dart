import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class DriverInvitationService {
  final ProtectedApiService protectedApi;

  DriverInvitationService({required this.protectedApi});

  // Driver rider ko invitation bhejta hai; fare consent rider dega.
  Future<Map<String, dynamic>> sendInvitation({
    required int rideId,
    required int tripPlanId,
    required String rideRowVersion,
    required Map<String, dynamic> agreement,
  }) async {
    final response = await protectedApi.post('/api/ride-requests', {
      'rideShareId': rideId,
      'tripPlanId': tripPlanId,
      'rideRowVersion': rideRowVersion,
      'acceptedPreferenceAgreement': agreement,
    });

    if (response.statusCode == 201) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));
      if (result is Map<String, dynamic> &&
          result['requestId'] is int &&
          result['rideShareId'] == rideId &&
          result['tripPlanId'] == tripPlanId &&
          result['requestType'] == 'DriverInvitation' &&
          result['direction'] == 'Outgoing') {
        return result;
      }
      // Response invalid ho to assume nahi karna ke request fail hui.
      throw const FormatException(
        'Invitation response could not be confirmed.',
      );
    }

    if ([400, 401, 403, 404, 409, 429].contains(response.statusCode)) {
      String message =
          'Invitation could not be sent. Refresh and check sent invitations.';
      try {
        final result = jsonDecode(utf8.decode(response.bodyBytes));
        if (result is Map && result['message'] is String) {
          message = result['message'] as String;
        }
      } catch (_) {
        // JSON message na mile to default message use karo.
      }
      if (response.statusCode == 401) message = 'Please log in again.';
      throw StateError(message);
    }
    // Server/network error ke baad POST automatically repeat nahi karna.
    throw Exception('Invitation status could not be confirmed.');
  }

  // Already sent invitations ka actual status backend se lo.
  Future<List<Map<String, dynamic>>> getSentInvitations(int rideId) async {
    final response = await protectedApi.get(
      '/api/ride-requests?direction=outgoing',
      timeout: ProtectedApiService.routingTimeout,
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));
      if (result is! List) {
        throw const FormatException('Invalid sent invitations response.');
      }
      return List<Map<String, dynamic>>.from(result)
          .where(
            (request) =>
                request['rideShareId'] == rideId &&
                request['requestType'] == 'DriverInvitation' &&
                request['direction'] == 'Outgoing',
          )
          .toList();
    }
    if (response.statusCode == 401) throw StateError('Please log in again.');
    throw StateError('Unable to check sent invitations.');
  }
}
