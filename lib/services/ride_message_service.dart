import 'dart:convert';
import 'dart:math';

import 'package:fyp/services/protected_api_service.dart';

class RideMessageService {
  final ProtectedApiService protectedApi;
  RideMessageService({required this.protectedApi});

  String path(int rideId, int bookingId) =>
      '/api/messages/rides/$rideId/bookings/$bookingId';

  // Aik logical message ke liye aik UUID. Retry par same ID use karo.
  String newMessageId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  // Latest messages ya older page backend se lo.
  Future<Map<String, dynamic>> getMessages(
    int rideId,
    int bookingId, {
    int? beforeId,
  }) async {
    final response = await protectedApi.get(
      '${path(rideId, bookingId)}?take=30${beforeId == null ? '' : '&beforeId=$beforeId'}',
    );
    final data = readResponse(
      response.statusCode,
      response.body,
      rideId,
      bookingId,
    );
    if (data['items'] is! List || data['canSend'] is! bool) {
      throw StateError('Invalid conversation response.');
    }
    return data;
  }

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
      response.body,
      rideId,
      bookingId,
    );
    if (data['messageId'] is! int) {
      throw StateError('Invalid message response.');
    }
    return data;
  }

  Map<String, dynamic> readResponse(
    int code,
    String body,
    int rideId,
    int bookingId,
  ) {
    if (code == 200 || code == 201) {
      final data = jsonDecode(body);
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

class ConversationAccessException implements Exception {}
