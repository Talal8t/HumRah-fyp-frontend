import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'protected_api_service.dart';

// Regular group chat ki REST API calls aik class mein rakho.
class GroupMessagingService {
  final ProtectedApiService protectedApi;
  final String expectedSessionId;

  GroupMessagingService({
    required this.protectedApi,
    required this.expectedSessionId,
  });

  // Chat sirf usi session mein use karo jis mein screen open hui.
  Future<void> verifySession() async {
    final id = await protectedApi.session.getSessionId();
    if (id == null || id.isEmpty || id != expectedSessionId) {
      throw SessionChangedException();
    }
  }

  // SQL Server ki valid positive integer ID.
  bool _validId(dynamic id) => id is int && id > 0 && id <= 2147483647;

  String _path(int groupId) {
    if (!_validId(groupId)) throw ArgumentError('Invalid group ID.');
    return '/api/groups/$groupId/messages';
  }

  // Existing ride chat jaisa UUID v4 banao. Har new message ka naya UUID.
  // Retry mein yeh method dobara call nahi karna.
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

  bool _validUuid(dynamic value) {
    return value is String &&
        RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
        ).hasMatch(value) &&
        value != '00000000-0000-0000-0000-000000000000';
  }

  // Request se pehle aur response ke baad original session verify karo.
  // Failed POST ko yahan se automatically repeat nahi karna.
  Future<http.Response> _send(
    Future<http.Response> Function() operation,
  ) async {
    await verifySession();
    try {
      final response = await operation();
      await verifySession();
      return response;
    } catch (_) {
      await verifySession();
      rethrow;
    }
  }

  // Backend status preserve karo taake screen access loss handle kar sake.
  Map<String, dynamic> _readResponse(http.Response response, int groupId) {
    if (response.statusCode != 200) {
      String message =
          'Unable to confirm group chat operation.'
          'Http${response.statusCode}';
      switch (response.statusCode) {
        case 400:
          message = 'Invalid message or page details.';
          break;
        case 401:
          message = 'Please log in again.';
          break;
        case 403:
        case 404:
          message = 'Group chat is no longer available.';
          break;
        case 409:
          message = 'Message operation conflicted. Refresh before retrying.';
          break;
        case 429:
          message = 'Too many requests. Please try again later.';
          break;
      }
      throw ApiResponseException(response.statusCode, message);
    }

    // Urdu aur emoji text UTF-8 se correctly decode karo.
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic> || data['groupId'] != groupId) {
      throw const FormatException('Invalid group chat response.');
    }
    return data;
  }

  // Har message ki identity, content aur timestamp check karo.
  void _validateMessage(Map<String, dynamic> row, int groupId) {
    final sentAt = row['sentAt'];
    final date = sentAt is String ? DateTime.tryParse(sentAt) : null;
    final text = row['messageText'];
    final name = row['senderName'];
    if (row['groupId'] != groupId ||
        !_validId(row['groupMessageId']) ||
        !_validId(row['senderUserId']) ||
        !_validUuid(row['clientMessageId']) ||
        row['isMine'] is! bool ||
        name is! String ||
        name.trim().isEmpty ||
        text is! String ||
        text.trim().isEmpty ||
        text.length > 500 ||
        date == null ||
        !date.isUtc) {
      throw const FormatException('Invalid group message.');
    }
  }

  // Latest page, older page ya newer page retrieve karo.
  Future<Map<String, dynamic>> getMessages(
    int groupId, {
    int? beforeId,
    int? afterId,
    int take = 30,
  }) async {
    if (take < 1 ||
        take > 100 ||
        (beforeId != null && !_validId(beforeId)) ||
        (afterId != null && !_validId(afterId)) ||
        (beforeId != null && afterId != null)) {
      throw ArgumentError('Invalid message page.');
    }

    final url =
        '${_path(groupId)}?take=$take'
        '${beforeId == null ? '' : '&beforeId=$beforeId'}'
        '${afterId == null ? '' : '&afterId=$afterId'}';
    final response = await _send(() => protectedApi.get(url));
    final data = _readResponse(response, groupId);
    final items = data['items'];
    final hasMore = data['hasMore'];
    if (items is! List ||
        items.length > take ||
        hasMore is! bool ||
        (hasMore && items.length != take)) {
      throw const FormatException('Invalid group message page.');
    }

    // Backend har page ascending message ID order mein return karta hai.
    final messages = <Map<String, dynamic>>[];
    int previousId = afterId ?? 0;
    for (final row in items) {
      if (row is! Map<String, dynamic>) {
        throw const FormatException('Invalid message record.');
      }
      _validateMessage(row, groupId);
      final id = row['groupMessageId'] as int;
      if (id <= previousId || (beforeId != null && id >= beforeId)) {
        throw const FormatException('Invalid message order.');
      }
      previousId = id;
      messages.add(row);
    }

    // Cursor actual page ke first/last message se match hona chahiye.
    final expectedBefore = afterId == null && hasMore && messages.isNotEmpty
        ? messages.first['groupMessageId']
        : null;
    final expectedAfter = messages.isEmpty
        ? afterId
        : messages.last['groupMessageId'];
    if (data['nextBeforeId'] != expectedBefore ||
        data['nextAfterId'] != expectedAfter) {
      throw const FormatException('Invalid message cursor.');
    }
    return {...data, 'items': messages};
  }

  // User ki identity backend JWT se lega, body mein SenderUserId nahi bhejna.
  Future<Map<String, dynamic>> sendMessage(
    int groupId,
    String clientMessageId,
    String messageText,
  ) async {
    final text = messageText.trim();
    if (text.isEmpty || text.length > 500 || !_validUuid(clientMessageId)) {
      throw ArgumentError('Enter a valid message and message ID.');
    }

    final url = _path(groupId);
    final response = await _send(
      () => protectedApi.post(url, {
        'clientMessageId': clientMessageId,
        'messageText': text,
      }),
    );
    final data = _readResponse(response, groupId);
    _validateMessage(data, groupId);

    // Sirf isi logical message ki confirmation accept karo.
    if (data['isMine'] != true ||
        (data['clientMessageId'] as String).toLowerCase() !=
            clientMessageId.toLowerCase() ||
        data['messageText'] != text) {
      throw const FormatException('Message submission could not be confirmed.');
    }
    return data;
  }
}
