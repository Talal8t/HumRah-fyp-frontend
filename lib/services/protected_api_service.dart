import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_service.dart';
import 'session_service.dart';

class ProtectedApiService {
  // Backend se communication ke liye
  final ApiService api;

  // Authentication session manage karne ke liye
  final SessionService session;

  ProtectedApiService({required this.api, required this.session});

  // Protected GET request bhejo
  Future<http.Response> get(String path) async {
    // Saved access token hasil karo
    final token = await session.getToken();

    // Token nahi hai to login required hai
    if (token == null || token.isEmpty) {
      throw StateError('Please log in first.');
    }

    // Current session ID hasil karo
    final sessionId = await session.getSessionId();

    // Access token ke saath request bhejo
    final response = await api.get(path, token: token);

    // Agar token reject nahi hua to response return karo
    if (response.statusCode != 401) {
      return response;
    }

    // Access token renew karne ki koshish karo
    final status = await session.refreshSession(api, token);

    // Session expire ya revoke ho gayi hai
    if (status == SessionStatus.signedOut) {
      throw StateError('Session expired. Please log in.');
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
    return await api.get(path, token: newToken);
  }

  // Authentication ke saath PUT request bhejo
  Future<http.Response> put(String path, Map<String, dynamic> data) async {
    // Current session ki ID hasil karo
    final sessionId = await session.getSessionId();

    if (sessionId == null) {
      throw StateError('Please log in again.');
    }

    // Write request se pehle session validate karo
    // Existing GET method zaroorat par token refresh karega
    final check = await get('/api/Auth/me');

    if (check.statusCode != 200) {
      throw StateError('Unable to verify session.');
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
    return api.put(path, data, token: token);
  }

  // Authentication ke saath POST request bhejo
  Future<http.Response> post(String path, Map<String, dynamic> data) async {
    // Current session ki ID lo
    final sessionId = await session.getSessionId();

    if (sessionId == null) {
      throw StateError('Please log in again.');
    }

    // Session validate karo aur zaroorat par token refresh karo
    final check = await get('/api/Auth/me');

    if (check.statusCode != 200) {
      throw StateError('Unable to verify session.');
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
    return api.post(path, data, token: token);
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
      throw StateError('Unable to verify session.');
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
    final token = await _getWriteToken();

    return api.delete(path, token: token);
  }

  // Authenticated PATCH request
  Future<http.Response> patch(String path, [Map<String, dynamic>? body]) async {
    // Valid access token hasil karo
    final token = await _getWriteToken();

    // Token aur request body API service ko forward karo
    return api.patch(path, token: token, body: body);
  }

  // Authenticated image upload
  Future<http.Response> putMultipart(
    String path, {
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    // Session validate karke actual token lo
    final token = await _getWriteToken();

    return api.putMultipart(
      path,
      imageBytes: imageBytes,
      fileName: fileName,
      token: token,
    );
  }

  Future<http.Response> postMultipart(
    String path, {
    required Map<String, String> fields,
    required Map<String, String> files,
  }) async {
    // Session validate karke JWT retrieve karo
    final token = await _getWriteToken();

    return api.postMultipart(path, fields: fields, files: files, token: token);
  }
}
