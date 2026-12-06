import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class RatingService {
  final ProtectedApiService protectedApi;

  RatingService({required this.protectedApi});

  // =====================================
  // 1. GET MY RATING STATUS
  // =====================================

  // Check karo ke user rating de sakta hai ya nahi
  Future<Map<String, dynamic>> getMyRatingStatus(int bookingId) async {
    // Invalid booking ID reject karo
    if (bookingId <= 0) {
      throw ArgumentError('Invalid booking ID.');
    }

    // Backend se rating status hasil karo
    final response = await protectedApi.get(
      '/api/ratings/bookings/$bookingId/mine',
    );

    if (response.statusCode == 200) {
      return readResponse(response.body, bookingId);
    }

    throw ApiResponseException(
      response.statusCode,
      'Unable to load rating status.',
    );
  }

  // =====================================
  // 2. SUBMIT RATING
  // =====================================

  // Driver ya rider ki rating backend ko bhejo
  Future<Map<String, dynamic>> submitRating(
    int bookingId, {
    required int score,
    String? reviewText,
    List<String> feedbackTags = const [],
  }) async {
    // Booking ID validate karo
    if (bookingId <= 0) {
      throw ArgumentError('Invalid booking ID.');
    }

    // Rating 1 se 5 stars tak honi chahiye
    if (score < 1 || score > 5) {
      throw ArgumentError('Select a rating from 1 to 5.');
    }

    // Comment ke extra spaces remove karo
    final comment = reviewText?.trim();

    // Backend ki maximum comment length
    if (comment != null && comment.length > 1000) {
      throw ArgumentError('Review is too long.');
    }

    // Maximum 3 feedback tags allowed hain
    if (feedbackTags.length > 3) {
      throw ArgumentError('Select up to 3 feedback options.');
    }

    // Rating submit karne ke liye POST request
    final response = await protectedApi.post(
      '/api/ratings/bookings/$bookingId',
      {
        'score': score,

        'reviewText': comment == null || comment.isEmpty ? null : comment,

        'feedbackTags': feedbackTags,
      },
    );

    // Backend successful creation par 201 return karta hai
    if (response.statusCode == 201) {
      return readResponse(response.body, bookingId);
    }

    // Rating pehle submit ho chuki ho
    // Ya ride rating ke liye eligible na ho
    if (response.statusCode == 409) {
      throw ApiResponseException(
        response.statusCode,
        'Rating status changed. Please refresh.',
      );
    }

    if (response.statusCode == 400) {
      throw ApiResponseException(
        response.statusCode,
        'Invalid rating or feedback.',
      );
    }

    throw ApiResponseException(
      response.statusCode,
      'Unable to confirm rating submission.',
    );
  }

  // =====================================
  // 3. COMMON RESPONSE VALIDATION
  // =====================================

  Map<String, dynamic> readResponse(String body, int bookingId) {
    // JSON response ko Dart object mein convert karo
    final data = jsonDecode(body);

    // Confirm karo response correct booking ka hai
    if (data is Map<String, dynamic> &&
        data['bookingId'] == bookingId &&
        data['reviewerRole'] is String &&
        data['reviewedUserName'] is String &&
        data['canRate'] is bool &&
        data['alreadyRated'] is bool &&
        data['feedbackOptions'] is List &&
        (data['myRating'] == null ||
            data['myRating'] is Map<String, dynamic>)) {
      return data;
    }

    throw StateError('Invalid rating response.');
  }
}
