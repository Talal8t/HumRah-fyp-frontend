import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class RiderActivityService {
  final ProtectedApiService protectedApi;

  RiderActivityService({required this.protectedApi});

  // =====================================
  // GET LOGGED-IN USER ID
  // =====================================

  Future<int> getUserId() async {
    final response = await protectedApi.get('/api/profile/me');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is Map) {
        final id = data['userId'];

        if (id is int && id > 0) {
          return id;
        }
      }
    }

    throw StateError('Unable to load user profile.');
  }

  // =====================================
  // GET MY TRIP PLANS
  // =====================================

  Future<List<Map<String, dynamic>>> getMyTrips() async {
    final response = await protectedApi.get('/api/rider/trip-plans');

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }

    throw StateError(errorMessage(response.body, 'Unable to load trip plans.'));
  }

  // =====================================
  // GET RIDER REQUESTS
  // =====================================

  Future<List<Map<String, dynamic>>> getMyRequests(int userId) async {
    final response = await protectedApi.get('/api/ride-requests');

    if (response.statusCode == 200) {
      final requests = List<Map<String, dynamic>>.from(
        jsonDecode(response.body),
      );

      // Sirf rider role wali requests return karo
      return requests.where((request) {
        return request['riderUserId'] == userId;
      }).toList();
    }

    throw StateError(
      errorMessage(response.body, 'Unable to load ride requests.'),
    );
  }

  // =====================================
  // GET RIDER BOOKINGS
  // =====================================

  Future<List<Map<String, dynamic>>> getMyBookings(int userId) async {
    final response = await protectedApi.get('/api/bookings');

    if (response.statusCode == 200) {
      final bookings = List<Map<String, dynamic>>.from(
        jsonDecode(response.body),
      );

      // Driver role ki bookings exclude karo
      return bookings.where((booking) {
        return booking['riderUserId'] == userId;
      }).toList();
    }

    throw StateError(errorMessage(response.body, 'Unable to load bookings.'));
  }

  // =====================================
  // CANCEL TRIP PLAN
  // =====================================

  Future<void> cancelTrip(int tripPlanId) async {
    final response = await protectedApi.patch(
      '/api/rider/trip-plans/$tripPlanId/cancel',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw StateError(errorMessage(response.body, 'Unable to cancel trip.'));
  }

  // =====================================
  // WITHDRAW SENT REQUEST
  // =====================================

  Future<void> cancelRequest(int requestId) async {
    final response = await protectedApi.patch(
      '/api/ride-requests/$requestId/cancel',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw StateError(
      errorMessage(response.body, 'Unable to withdraw request.'),
    );
  }

  // =====================================
  // REJECT DRIVER INVITATION
  // =====================================

  Future<void> rejectInvitation(int requestId) async {
    final response = await protectedApi.patch(
      '/api/ride-requests/$requestId/reject',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw StateError(
      errorMessage(response.body, 'Unable to reject invitation.'),
    );
  }

  // =====================================
  // CANCEL CONFIRMED BOOKING
  // =====================================

  Future<void> cancelBooking(int bookingId) async {
    final response = await protectedApi.patch(
      '/api/bookings/$bookingId/cancel',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    throw StateError(errorMessage(response.body, 'Unable to cancel booking.'));
  }

  // =====================================
  // BACKEND ERROR MESSAGE
  // =====================================

  String errorMessage(String body, String defaultMessage) {
    try {
      final data = jsonDecode(body);

      if (data is Map) {
        if (data['message'] is String) {
          return data['message'];
        }

        if (data['title'] is String) {
          return data['title'];
        }
      }
    } catch (_) {
      // Default message use karo
    }

    return defaultMessage;
  }
}
