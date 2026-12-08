import 'dart:convert';
import 'dart:math';

import 'package:fyp/services/protected_api_service.dart';

class RideMessageService {
  final ProtectedApiService protectedApi;

  RideMessageService({required this.protectedApi});

  // Conversation ka common API path
  String path(int rideId, int bookingId) =>
      '/api/messages/rides/$rideId/bookings/$bookingId';

  // Aik logical message ke liye aik UUID
  // Retry par same ID use karni hai
  String newMessageId() {
    final random = Random.secure();

    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  // ==========================================
  // GET ALL CONVERSATIONS
  // ==========================================

  // Current user ki authorized conversations hasil karo
  Future<Map<String, dynamic>> getConversations({
    int take = 20,
    int? beforeBookingId,
  }) async {
    // Inbox ka API path
    String url = '/api/messages/conversations?take=$take';

    // Purani conversations ke liye cursor attach karo
    if (beforeBookingId != null) {
      url = '$url&beforeBookingId=$beforeBookingId';
    }

    // Authenticated GET request bhejo
    final response = await protectedApi.get(url);

    // Successful response
    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      // Response structure verify karo
      if (data is Map<String, dynamic> && data['items'] is List) {
        return data;
      }

      throw StateError('Invalid conversation list.');
    }

    // Unauthorized access
    if (response.statusCode == 401 ||
        response.statusCode == 403 ||
        response.statusCode == 404) {
      throw ConversationAccessException();
    }

    throw ApiResponseException(
      response.statusCode,
      'Unable to load conversations.',
    );
  }

  // ==========================================
  // GET MESSAGES
  // ==========================================

  // Latest messages ya older page backend se lo
  Future<Map<String, dynamic>> getMessages(
    int rideId,
    int bookingId, {
    int? beforeId,
  }) async {
    final response = await protectedApi.get(
      '${path(rideId, bookingId)}?take=30'
      '${beforeId == null ? '' : '&beforeId=$beforeId'}',
    );

    final data = readResponse(
      response.statusCode,
      utf8.decode(response.bodyBytes),
      rideId,
      bookingId,
    );

    if (data['items'] is! List || data['canSend'] is! bool) {
      throw StateError('Invalid conversation response.');
    }

    return data;
  }

  // ==========================================
  // SEND MESSAGE
  // ==========================================

  Future<Map<String, dynamic>> sendMessage(
    int rideId,
    int bookingId,
    String clientMessageId,
    String messageText,
  ) async {
    final response = await protectedApi.post(path(rideId, bookingId), {
      'clientMessageId': clientMessageId,
      'messageText': messageText,
    });

    final data = readResponse(
      response.statusCode,
      utf8.decode(response.bodyBytes),
      rideId,
      bookingId,
    );

    if (data['messageId'] is! int) {
      throw StateError('Invalid message response.');
    }

    return data;
  }

  // ==========================================
  // MARK MESSAGES AS READ
  // ==========================================

  // Received messages ko selected ID tak read mark karo
  Future<void> markMessagesAsRead(
    int rideId,
    int bookingId,
    int throughMessageId,
  ) async {
    // Invalid IDs backend ko mat bhejo
    if (rideId <= 0 || bookingId <= 0 || throughMessageId <= 0) {
      throw ArgumentError('Invalid message or booking ID.');
    }

    // Read receipt API path
    final url = '${path(rideId, bookingId)}/read';

    // Backend ko PATCH request bhejo
    final response = await protectedApi.patch(url, {
      'throughMessageId': throughMessageId,
    });

    // Backend successful operation par 204 return karta hai
    if (response.statusCode == 204) {
      return;
    }

    // Conversation access available nahi hai
    if (response.statusCode == 401 ||
        response.statusCode == 403 ||
        response.statusCode == 404) {
      throw ConversationAccessException();
    }

    throw ApiResponseException(
      response.statusCode,
      'Unable to mark messages as read.',
    );
  }

  // ==========================================
  // VALIDATE MESSAGE RESPONSE
  // ==========================================

  Map<String, dynamic> readResponse(
    int code,
    String body,
    int rideId,
    int bookingId,
  ) {
    if (code == 200 || code == 201) {
      final data = jsonDecode(body);

      // Confirm karo response isi conversation ka hai
      if (data is Map<String, dynamic> &&
          data['rideShareId'] == rideId &&
          data['bookingId'] == bookingId) {
        return data;
      }

      throw StateError('Invalid conversation response.');
    }

    if (code == 401 || code == 403 || code == 404) {
      throw ConversationAccessException();
    }

    if (code == 409) {
      throw StateError('Conversation changed. Refresh before continuing.');
    }

    if (code == 429) {
      throw StateError('Too many requests. Please try again later.');
    }

    throw StateError('Unable to confirm messaging operation.');
  }
}

// Conversation authorization fail hone par
class ConversationAccessException implements Exception {}
