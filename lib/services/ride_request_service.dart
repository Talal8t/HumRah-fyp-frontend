import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class RideRequestService {
  final ProtectedApiService protectedApi;

  RideRequestService({required this.protectedApi});

  // =====================================
  // 1. GET MY REQUESTS
  // =====================================

  Future<List<Map<String, dynamic>>> getMyRequests() async {
    final response = await protectedApi.get('/api/ride-requests');

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is List) {
        return List<Map<String, dynamic>>.from(result);
      }

      throw StateError('Invalid requests response.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load ride requests.');
  }

  // =====================================
  // 2. GET REQUEST DETAILS
  // =====================================

  Future<Map<String, dynamic>> getRequestById(int requestId) async {
    final response = await protectedApi.get('/api/ride-requests/$requestId');

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is Map<String, dynamic>) {
        return result;
      }

      throw StateError('Invalid request response.');
    }

    if (response.statusCode == 404) {
      throw StateError('Request not found.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load request details.');
  }

  // =====================================
  // 3. GET ACCEPTANCE PREVIEW
  // =====================================

  Future<Map<String, dynamic>> getRequestPreview(int requestId) async {
    final response = await protectedApi.get(
      '/api/ride-requests/$requestId/preview',
      timeout: ProtectedApiService.routingTimeout,
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is Map<String, dynamic>) {
        return result;
      }

      throw StateError('Invalid preview response.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    if (response.statusCode == 409) {
      throw StateError('Request has changed. Refresh its details.');
    }

    throw StateError('Unable to load request preview.');
  }

  Future<List<Map<String, dynamic>>> getIncomingRequests(int rideId) async {
    final response = await protectedApi.get(
      '/api/ride-requests?direction=incoming',
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is! List) {
        throw StateError('Invalid requests response.');
      }

      final requests = List<Map<String, dynamic>>.from(result);

      // Sirf selected ride ki requests filter karo
      return requests.where((request) {
        return request['rideShareId'] == rideId &&
            request['requestType'] == 'RiderRequest';
      }).toList();
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    String message = 'Unable to load incoming requests.';

    try {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is Map && result['message'] is String) {
        message = result['message'];
      }
    } catch (_) {
      // Default error message use karo
    }

    throw StateError(message);
  }

  Future<void> rejectRequest(int requestId) async {
    // Is PATCH API mein body required nahi hai
    final response = await protectedApi.patch(
      '/api/ride-requests/$requestId/reject',
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    String message = 'Unable to reject request.';

    try {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is Map && result['message'] is String) {
        message = result['message'];
      }
    } catch (_) {
      // Default error message use karo
    }

    throw StateError(message);
  }

  Future<void> cancelRequest(int requestId) async {
    // Sirf ek PATCH bhejein; timeout par dobara khud se cancel na karein.
    final response = await protectedApi.patch(
      '/api/ride-requests/$requestId/cancel',
    );
    if (response.statusCode == 200) return;
    String message = 'Unable to withdraw invitation. Refresh its status.';
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map && body['message'] is String) message = body['message'];
    } catch (_) {}
    throw StateError(message);
  }
}
