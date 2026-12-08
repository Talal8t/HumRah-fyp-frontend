import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:fyp/services/protected_api_service.dart';

// Journey sharing ki authenticated API calls.
// Secret link ko debug logs ya permanent storage mein save nahi karna.
class JourneySharingService {
  final ProtectedApiService protectedApi;
  final String expectedSessionId;

  JourneySharingService({
    required this.protectedApi,
    required this.expectedSessionId,
  });

  Future<void> verifySession() async {
    if (expectedSessionId.isEmpty ||
        await protectedApi.session.getSessionId() != expectedSessionId) {
      throw SessionChangedException();
    }
  }

  // 1. Current journey ka temporary link create karo.
  Future<Map<String, dynamic>> createShare({
    required int rideId,
    int? bookingId,
    required int expiresMinutes,
    bool includeOwnLocation = false,
  }) async {
    _validateId(rideId);
    if (bookingId != null) _validateId(bookingId);
    if (expiresMinutes < 1 || expiresMinutes > 1440) {
      throw ArgumentError('Choose a duration from 1 to 1440 minutes.');
    }

    // Config pehle validate karo, taake invalid address par share create na ho.
    _apiOrigin();
    final response = await _send(
      () => protectedApi.post('/api/safety/rides/$rideId/shares', {
        'bookingId': bookingId,
        'expiresMinutes': expiresMinutes,
        'includeOwnLocation': includeOwnLocation,
      }),
    );
    _checkStatus(response, 200);
    final data = _decode(response);
    if (data is! Map<String, dynamic> ||
        !_validId(data['shareRideId']) ||
        !_validDate(data['expiresAt']) ||
        data['relativeUrl'] is! String ||
        data['notice'] is! String) {
      throw const FormatException(
        'Share creation could not be confirmed. Check your sharing records.',
      );
    }
    // Relative link trusted API origin ke saath combine karo.
    // Invalid response mein token ko exception message mein nahi dikhana.
    final link = _resolveLink(data['relativeUrl'] as String);
    return {...data, 'shareUrl': link.toString()};
  }

  // 2. Logged-in user ke sharing records. List mein secret token nahi milta.
  Future<List<Map<String, dynamic>>> getMyShares() async {
    final response = await _send(() => protectedApi.get('/api/safety/shares'));
    _checkStatus(response, 200);
    final data = _decode(response);
    if (data is! List) {
      throw const FormatException('Invalid sharing history.');
    }
    final rows = <Map<String, dynamic>>[];
    for (final row in data) {
      if (row is! Map<String, dynamic> ||
          !_validId(row['shareRideId']) ||
          !_validId(row['rideShareId']) ||
          (row['bookingId'] != null && !_validId(row['bookingId'])) ||
          !_validDate(row['createdAt']) ||
          !_validDate(row['expiresAt']) ||
          (row['revokedAt'] != null && !_validDate(row['revokedAt'])) ||
          row['includeOwnLocation'] is! bool) {
        throw const FormatException('Invalid sharing record.');
      }
      rows.add(row);
    }
    return rows;
  }

  // 3. Apna sharing link revoke karo. HTTP 204 mein body nahi hoti.
  Future<void> revokeShare(int shareId) async {
    _validateId(shareId);
    final response = await _send(
      () => protectedApi.delete('/api/safety/shares/$shareId'),
    );
    _checkStatus(response, 204);
  }

  // Base URL ko sirf configured backend origin tak restrict karo.
  Uri _apiOrigin() {
    final base = Uri.tryParse(protectedApi.api.baseUrl);
    if (base == null ||
        (base.scheme != 'http' && base.scheme != 'https') ||
        !base.hasAuthority ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        (base.path.isNotEmpty && base.path != '/') ||
        base.hasQuery ||
        base.hasFragment) {
      throw const FormatException('Invalid backend address.');
    }
    return base;
  }

  // Sirf existing viewer path aur token fragment accept karo.
  Uri _resolveLink(String relativeUrl) {
    final relative = Uri.tryParse(relativeUrl);
    if (relative == null ||
        relative.hasScheme ||
        relative.hasAuthority ||
        relative.path != '/journey-share' ||
        relative.hasQuery ||
        !relative.hasFragment) {
      throw const FormatException(
        'Invalid journey sharing link. Check your sharing records.',
      );
    }
    Map<String, List<String>> fields;
    try {
      fields = Uri.parse('?${relative.fragment}').queryParametersAll;
    } catch (_) {
      throw const FormatException('Invalid journey sharing link.');
    }
    final tokens = fields['token'];
    if (fields.length != 1 ||
        tokens == null ||
        tokens.length != 1 ||
        tokens.single.isEmpty ||
        tokens.single.length > 128 ||
        RegExp(r'\s').hasMatch(tokens.single)) {
      throw const FormatException('Invalid journey sharing token.');
    }
    return _apiOrigin().resolveUri(relative);
  }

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

  bool _validId(dynamic value) =>
      value is int && value > 0 && value <= 2147483647;

  void _validateId(int value) {
    if (!_validId(value)) {
      throw ArgumentError('Invalid ride, booking or share ID.');
    }
  }

  bool _validDate(dynamic value) =>
      value is String && DateTime.tryParse(value) != null;

  // JSON decode errors mein raw response (secret token) expose na karo.
  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw const FormatException('Invalid journey sharing response.');
    }
  }

  void _checkStatus(http.Response response, int expectedStatus) {
    if (response.statusCode == expectedStatus) return;
    final status = response.statusCode;
    String message =
        'Unable to confirm sharing operation. Refresh your sharing records before trying again.';
    if (status == 400 || status == 422) {
      message = 'Invalid sharing details.';
    } else if (status == 401) {
      message = 'Please log in again.';
    } else if (status == 403 || status == 404 || status == 410) {
      message = 'Journey or sharing record is unavailable.';
    } else if (status == 409) {
      message = 'Journey state has changed. Refresh your sharing records.';
    } else if (status == 429) {
      message = 'Too many requests. Try again later.';
    }
    // Error body ko copy nahi karna: us mein sharing secret ho sakta hai.
    throw ApiResponseException(status, message);
  }
}
