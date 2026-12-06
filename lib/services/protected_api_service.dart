import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_service.dart';
import 'session_service.dart';

class ProtectedApiService {
  static const routingTimeout = ApiService.routingTimeout;
  static const matchingTimeout = ApiService.matchingTimeout;
  // Backend se communication ke liye
  final ApiService api;

  // Authentication session manage karne ke liye
  final SessionService session;

  ProtectedApiService({required this.api, required this.session});

  // Protected GET request bhejo
  // Token badal sakta hai, lekin response hamesha usi authenticated session ka hona chahiye.
  Future<http.Response> _bound(
    String? id,
    Future<http.Response> Function() send,
  ) async {
    await _checkSession(id);
    try {
      final response = await send();
      await _checkSession(id);
      return response;
    } catch (_) {
      // Failed response bhi purane account ka ho sakta hai.
      await _checkSession(id);
      rethrow;
    }
  }

  Future<void> _checkSession(String? id) async {
    if (id == null || await session.getSessionId() != id) {
      throw SessionChangedException();
    }
  }

  Future<http.Response> get(String path, {Duration? timeout}) async {
    final sessionId = await session.getSessionId();
    // Saved access token hasil karo
    final token = await session.getToken();

    // Token nahi hai to login required hai
    if (token == null || token.isEmpty) {
      throw StateError('Please log in first.');
    }

    // Current session ID hasil karo
    // Access token ke saath request bhejo
    final response = await _bound(
      sessionId,
      () => api.get(path, token: token, timeout: timeout),
    );

    // Agar token reject nahi hua to response return karo
    if (response.statusCode != 401) {
      return response;
    }

    // Access token renew karne ki koshish karo
    final status = await session.refreshSession(api, token);
    await _checkSession(sessionId);

    // Session expire ya revoke ho gayi hai
    if (status == SessionStatus.signedOut) {
      throw SessionChangedException();
    }

    // Session verify nahi ho saki
    if (status == SessionStatus.unavailable) {
      throw StateError('Unable to verify session.');
    }

    // Check karo user ki session change to nahi hui
    if (await session.getSessionId() != sessionId) {
      throw StateError('Session changed. Please try again.');
    }

    // Naya access token hasil karo
    final newToken = await session.getToken();

    if (newToken == null || newToken.isEmpty) {
      throw StateError('Please log in again.');
    }

    // Naye token ke saath sirf aik baar request repeat karo
    return await _bound(
      sessionId,
      () => api.get(path, token: newToken, timeout: timeout),
    );
  }

  // Authentication ke saath PUT request bhejo
  Future<http.Response> put(
    String path,
    Map<String, dynamic> data, {
    Duration? timeout,
  }) async {
    // Current session ki ID hasil karo
    final sessionId = await session.getSessionId();

    if (sessionId == null) {
      throw StateError('Please log in again.');
    }

    // Write request se pehle session validate karo
    // Existing GET method zaroorat par token refresh karega
    final check = await get('/api/Auth/me');

    if (check.statusCode != 200) {
      throw ApiResponseException(check.statusCode, 'Unable to verify session.');
    }

    // Check karo ke account/session change nahi hui
    if (await session.getSessionId() != sessionId) {
      throw StateError('Session changed. Please try again.');
    }

    // Latest access token hasil karo
    final token = await session.getToken();

    if (token == null) {
      throw StateError('Please log in again.');
    }

    // Actual update request sirf aik baar bhejo
    return _bound(
      sessionId,
      () => api.put(path, data, token: token, timeout: timeout),
    );
  }

  // Authentication ke saath POST request bhejo
  Future<http.Response> post(
    String path,
    Map<String, dynamic> data, {
    Duration? timeout,
  }) async {
    // Current session ki ID lo
    final sessionId = await session.getSessionId();

    if (sessionId == null) {
      throw StateError('Please log in again.');
    }

    // Session validate karo aur zaroorat par token refresh karo
    final check = await get('/api/Auth/me');

    if (check.statusCode != 200) {
      throw ApiResponseException(check.statusCode, 'Unable to verify session.');
    }

    // Latest access token lo
    final token = await session.getToken();

    // Account ya session change nahi honi chahiye
    if (await session.getSessionId() != sessionId) {
      throw StateError('Session changed. Please try again.');
    }

    if (token == null) {
      throw StateError('Please log in again.');
    }

    // Actual POST request sirf aik baar bhejo
    return _bound(
      sessionId,
      () => api.post(path, data, token: token, timeout: timeout),
    );
  }

  // Write request se pehle valid token hasil karo
  Future<String> _getWriteToken() async {
    final sessionId = await session.getSessionId();

    if (sessionId == null) {
      throw StateError('Please log in again.');
    }

    // Session validate karo aur zaroorat par refresh karo
    final check = await get('/api/Auth/me');

    if (check.statusCode != 200) {
      throw ApiResponseException(check.statusCode, 'Unable to verify session.');
    }

    final token = await session.getToken();

    // Ensure karo session change nahi hui
    if (await session.getSessionId() != sessionId) {
      throw StateError('Session changed.');
    }

    if (token == null) {
      throw StateError('Please log in again.');
    }

    return token;
  }

  // Authenticated DELETE request
  Future<http.Response> delete(String path) async {
    final sessionId = await session.getSessionId();
    final token = await _getWriteToken();

    return _bound(sessionId, () => api.delete(path, token: token));
  }

  // Authenticated PATCH request
  Future<http.Response> patch(String path, [Map<String, dynamic>? body]) async {
    final sessionId = await session.getSessionId();
    // Valid access token hasil karo
    final token = await _getWriteToken();

    // Token aur request body API service ko forward karo
    return _bound(sessionId, () => api.patch(path, token: token, body: body));
  }

  // Authenticated image upload
  Future<http.Response> putMultipart(
    String path, {
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final sessionId = await session.getSessionId();
    // Session validate karke actual token lo
    final token = await _getWriteToken();

    return _bound(
      sessionId,
      () => api.putMultipart(
        path,
        imageBytes: imageBytes,
        fileName: fileName,
        token: token,
      ),
    );
  }

  Future<http.Response> postMultipart(
    String path, {
    required Map<String, String> fields,
    required Map<String, String> files,
  }) async {
    final sessionId = await session.getSessionId();
    // Session validate karke JWT retrieve karo
    final token = await _getWriteToken();

    return _bound(
      sessionId,
      () => api.postMultipart(path, fields: fields, files: files, token: token),
    );
  }
}

// HTTP status UI tak rakhna; temporary failure aur confirmed access loss alag hain.
class ApiResponseException extends StateError {
  final int statusCode;
  ApiResponseException(this.statusCode, super.message);

  bool get accessDenied =>
      statusCode == 401 || statusCode == 403 || statusCode == 404;
}

// Is response ko kisi naye account ki UI mein use nahin karna.
class SessionChangedException extends StateError {
  SessionChangedException()
    : super('Session changed. Please reopen this screen.');
}
