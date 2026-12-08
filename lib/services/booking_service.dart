import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class BookingService {
  final ProtectedApiService protectedApi;

  BookingService({required this.protectedApi});

  // =====================================
  // ACCEPT RIDE REQUEST OR INVITATION
  // =====================================

  Future<Map<String, dynamic>> acceptRequest(
    int requestId,
    String rideRowVersion,
    Map<String, dynamic> preferenceAgreement, {
    num? maximumAcceptedAmount,
  }) async {
    // Driver acceptance mein maximum send nahi karna.
    // Rider invitation accept kare to apni fare consent bhejega.
    final response = await protectedApi.post(
      '/api/bookings/requests/$requestId/accept',
      {
        'rideRowVersion': rideRowVersion,
        'acceptedPreferenceAgreement': preferenceAgreement,
        'maximumAcceptedAmount': ?maximumAcceptedAmount,
      },
      timeout: ProtectedApiService.routingTimeout,
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));
      if (result is Map<String, dynamic>) {
        final bookingId = result['bookingId'];
        if (bookingId is int &&
            bookingId > 0 &&
            result['requestId'] == requestId) {
          return result;
        }
      }
      throw StateError(
        'Booking could not be confirmed. Refresh request details.',
      );
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    String message = 'Unable to accept request.';
    if (response.statusCode == 409) {
      message = 'Request has changed. Refresh the preview.';
    }
    throw StateError(
      readBookingError(utf8.decode(response.bodyBytes), message),
    );
  }

  Future<List<Map<String, dynamic>>> getRideBookings(int rideId) async {
    final response = await protectedApi.get('/api/bookings');
    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));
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
      readBookingError(
        utf8.decode(response.bodyBytes),
        'Unable to load bookings.',
      ),
    );
  }

  // =====================================
  // GET INDIVIDUAL BOOKING DETAILS
  // =====================================

  Future<Map<String, dynamic>> getBookingById(
    int bookingId, {
    required String expectedSessionId,
  }) async {
    // SQL int ki valid positive ID hi API ko bhejo.
    if (bookingId <= 0 || bookingId > 2147483647) {
      throw ArgumentError('Invalid booking ID.');
    }

    // Screen jis session mein khuli thi, usi session ka data retrieve karo.
    await _verifyBookingSession(expectedSessionId);
    try {
      final response = await protectedApi.get('/api/bookings/$bookingId');
      await _verifyBookingSession(expectedSessionId);

      if (response.statusCode != 200) {
        String message = 'Unable to load booking details. Please retry.';
        if (response.statusCode == 401) {
          message = 'Please log in again.';
        } else if (response.statusCode == 403 || response.statusCode == 404) {
          message = 'Booking is unavailable or access is denied.';
        } else if (response.statusCode == 409) {
          message =
              'Booking information is unavailable. Refresh and try again.';
        }
        throw ApiResponseException(response.statusCode, message);
      }

      // Invalid JSON ko private response body ke baghair report karo.
      final dynamic result;
      try {
        result = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw const FormatException('Invalid booking details response.');
      }

      // Requested booking aur received booking ki ID same honi chahiye.
      if (result is! Map<String, dynamic> ||
          result['bookingId'] is! int ||
          result['bookingId'] != bookingId ||
          result['rideShareId'] is! int ||
          (result['rideShareId'] as int) <= 0 ||
          result['bookingStatus'] is! String) {
        throw const FormatException('Invalid booking details response.');
      }

      // Nullable fare/time fields ko unchanged rakho; zero ya fake values nahi.
      // UI har optional field ko safely read karegi.
      return result;
    } catch (_) {
      // Error bhi purane session ka ho sakta hai.
      await _verifyBookingSession(expectedSessionId);
      rethrow;
    }
  }

  Future<void> _verifyBookingSession(String expectedSessionId) async {
    if (expectedSessionId.trim().isEmpty ||
        await protectedApi.session.getSessionId() != expectedSessionId) {
      throw SessionChangedException();
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    // Is API mein request body required nahi hai
    final response = await protectedApi.patch(
      '/api/bookings/$bookingId/cancel',
    );
    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }
    throw StateError(
      readBookingError(
        utf8.decode(response.bodyBytes),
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
