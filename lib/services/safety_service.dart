import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:fyp/services/protected_api_service.dart';

// Safety ki API calls aik class mein rakho.
// Yeh service emergency services ko call ya SMS nahi bhejti.
class SafetyService {
  final ProtectedApiService protectedApi;
  final String expectedSessionId;

  SafetyService({required this.protectedApi, required this.expectedSessionId});

  // Aik logical SOS action ke liye aik UUID banao.
  // Uncertain response par exact purani ID aur payload dobara use karo.
  String newEventId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  // Purani screen se naye account ka data use nahi karna.
  Future<void> verifySession() async {
    if (expectedSessionId.isEmpty ||
        await protectedApi.session.getSessionId() != expectedSessionId) {
      throw SessionChangedException();
    }
  }

  // 1. SOS record karo. Rider apni booking ID zaroor pass kare.
  // GPS na mile toh latitude aur longitude dono null reh sakte hain.
  Future<Map<String, dynamic>> sendSos({
    required int rideId,
    required String clientEventId,
    int? bookingId,
    String? note,
    double? latitude,
    double? longitude,
  }) async {
    _validateIds(rideId, bookingId);
    final validId = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (!validId.hasMatch(clientEventId) ||
        clientEventId == '00000000-0000-0000-0000-000000000000') {
      throw ArgumentError('Invalid SOS event ID.');
    }
    final text = note?.trim();
    if (text != null && text.length > 500) {
      throw ArgumentError('Note must not exceed 500 characters.');
    }
    if ((latitude == null) != (longitude == null)) {
      throw ArgumentError('Provide both GPS coordinates or neither.');
    }
    if (latitude != null &&
        longitude != null &&
        (!latitude.isFinite ||
            !longitude.isFinite ||
            latitude < -90 ||
            latitude > 90 ||
            longitude < -180 ||
            longitude > 180)) {
      throw ArgumentError('Invalid GPS coordinates.');
    }

    final body = <String, dynamic>{
      'clientEventId': clientEventId,
      'bookingId': bookingId,
      'note': text == null || text.isEmpty ? null : text,
      'latitude': latitude,
      'longitude': longitude,
    };
    final response = await _send(
      () => protectedApi.post('/api/safety/rides/$rideId/sos', body),
    );
    final data = _readRecord(response);
    if (!_validId(data['eventId']) ||
        data['emergencyServicesContacted'] is! bool ||
        data['contacts'] is! List ||
        data['notice'] is! String) {
      throw const FormatException('SOS response could not be confirmed.');
    }
    // emergencyServicesContacted aur notice UI ko actual response se milenge.
    return data;
  }

  // 2. Journey se related complaint record karo.
  // Is operation mein client event ID nahi hai, is liye blind retry mat karo.
  Future<Map<String, dynamic>> reportIssue({
    required int rideId,
    int? bookingId,
    required String title,
    required String description,
  }) async {
    _validateIds(rideId, bookingId);
    final body = <String, dynamic>{
      'bookingId': bookingId,
      'title': _requiredText(title, 150, 'Title'),
      'description': _requiredText(description, 2000, 'Description'),
    };
    final response = await _send(
      () => protectedApi.post('/api/safety/rides/$rideId/issues', body),
    );
    final data = _readRecord(response);
    if (!_validId(data['reportId']) || data['status'] is! String) {
      throw const FormatException('Issue response could not be confirmed.');
    }
    return data;
  }

  // 3. JWT se pehchanay gaye user ke apne reports hasil karo.
  // Frontend kisi doosre user ki ID send nahi karegi.
  Future<List<Map<String, dynamic>>> getMyIssues() async {
    final response = await _send(() => protectedApi.get('/api/safety/issues'));
    _checkStatus(response);
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! List) {
      throw const FormatException('Invalid safety history response.');
    }
    final reports = <Map<String, dynamic>>[];
    for (final item in data) {
      if (item is! Map<String, dynamic> || !_validId(item['reportId'])) {
        throw const FormatException('Invalid safety report.');
      }
      reports.add(item);
    }
    return reports;
  }

  // Request se pehle aur response ke baad session check karo.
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

  bool _validId(dynamic id) => id is int && id > 0 && id <= 2147483647;

  void _validateIds(int rideId, int? bookingId) {
    if (!_validId(rideId) || (bookingId != null && !_validId(bookingId))) {
      throw ArgumentError('Invalid ride or booking ID.');
    }
  }

  String _requiredText(String value, int maxLength, String field) {
    final text = value.trim();
    if (text.isEmpty || text.length > maxLength) {
      throw ArgumentError('$field must contain 1 to $maxLength characters.');
    }
    return text;
  }

  Map<String, dynamic> _readRecord(http.Response response) {
    _checkStatus(response);
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid safety response.');
    }
    return data;
  }

  // Successful Safety endpoints HTTP 200 return karte hain.
  void _checkStatus(http.Response response) {
    final status = response.statusCode;
    if (status == 200) return;

    String message = 'Unable to confirm safety operation.';
    if (status == 401) {
      message = 'Please log in again.';
    } else if (status == 403 || status == 404) {
      message = 'Safety record or ride access is unavailable.';
    } else if (status == 400 || status == 409 || status == 422) {
      message = 'Please check the ride and report details.';
      // Backend validation message ho toh use display kar sakte hain.
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map<String, dynamic> &&
            data['message'] is String &&
            (data['message'] as String).trim().isNotEmpty) {
          message = data['message'] as String;
        }
      } catch (_) {
        // Invalid error body par safe fallback use karo.
      }
    }
    throw ApiResponseException(status, message);
  }
}
