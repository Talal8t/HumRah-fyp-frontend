import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class BookingService {
  final ProtectedApiService protectedApi;

  BookingService({required this.protectedApi});

  // =====================================
  // ACCEPT RIDE REQUEST
  // =====================================

  Future<Map<String, dynamic>> acceptRequest(
    int requestId,
    String rideRowVersion,
    Map<String, dynamic> preferenceAgreement,
  ) async {
    // Backend ko acceptance data bhejo
    final response = await protectedApi.post(
      '/api/bookings/requests/$requestId/accept',
      {
        'rideRowVersion': rideRowVersion,
        'acceptedPreferenceAgreement': preferenceAgreement,
      },
    );

    // Successful booking
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic>) {
        final bookingId = result['bookingId'];

        // Actual booking ID aur request ID verify karo
        if (bookingId is int &&
            bookingId > 0 &&
            result['requestId'] == requestId) {
          return result;
        }
      }

      throw StateError(
        'Booking could not be confirmed. '
        'Refresh request details.',
      );
    }

    // Session expire ho gayi
    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    // Default error message
    String message = 'Unable to accept request.';

    if (response.statusCode == 409) {
      message = 'Request has changed. Refresh the preview.';
    }

    // Backend se actual error message hasil karo
    try {
      final result = jsonDecode(response.body);

      if (result is Map && result['message'] is String) {
        message = result['message'];
      }
    } catch (_) {
      // Invalid JSON ho to default message use karo
    }

    throw StateError(message);
  }

  Future<List<Map<String, dynamic>>> getRideBookings(int rideId) async {
    final response = await protectedApi.get('/api/bookings');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is! List) {
        throw StateError('Invalid bookings response.');
      }

      final bookings = List<Map<String, dynamic>>.from(result);

      // Sirf selected ride ki bookings hasil karo
      return bookings.where((booking) {
        return booking['rideShareId'] == rideId;
      }).toList();
    }

    throw StateError(
      readBookingError(response.body, 'Unable to load bookings.'),
    );
  }

  Future<void> cancelBooking(int bookingId) async {
    // Is API mein request body required nahi hai
    final response = await protectedApi.patch(
      '/api/bookings/$bookingId/cancel',
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError(
      readBookingError(
        response.body,
        'Unable to confirm booking cancellation.',
      ),
    );
  }

  String readBookingError(String body, String fallback) {
    try {
      final result = jsonDecode(body);

      if (result is Map && result['message'] is String) {
        return result['message'];
      }
    } catch (_) {
      // Default message use karo
    }

    return fallback;
  }
}
