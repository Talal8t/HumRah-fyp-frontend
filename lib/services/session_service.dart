import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';

// User ke session ki possible states
enum SessionStatus { authenticated, signedOut, unavailable }

class SessionService {
  // Secure storage ka object
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  // Aik session ki multiple refresh requests ko roko
  static final Map<String, Future<SessionStatus>> _refreshRequests = {};
  // Logout ke waqt nayi refresh request ko roko
  static final Set<String> _loggingOut = {};
  // Token save karne ke liye key
  final String _tokenKey;

  // Production aur testing ki separate key rakh sakte hain
  SessionService({this._tokenKey = 'humrah_access_token'});
  // Login ke baad JWT securely save karo
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // Backend se receive hui complete session securely save karo
  Future<void> saveSession(Map<String, dynamic> data) async {
    // Backend response se session information hasil karo
    final accessToken = data['accessToken'];
    final refreshToken = data['refreshToken'];
    final sessionId = data['sessionId'];
    final sessionExpiresAt = data['sessionExpiresAt'];

    // Access token validate karo
    if (accessToken is! String || accessToken.isEmpty) {
      throw const FormatException('Invalid access token.');
    }

    // Refresh token validate karo
    if (refreshToken is! String || refreshToken.isEmpty) {
      throw const FormatException('Invalid refresh token.');
    }

    // Session ID check karo
    if (sessionId == null || sessionId.toString().isEmpty) {
      throw const FormatException('Invalid session ID.');
    }

    // Session expiry check karo
    if (sessionExpiresAt is! String ||
        DateTime.tryParse(sessionExpiresAt) == null) {
      throw const FormatException('Invalid session expiry.');
    }

    // Sirf required authentication information store karo
    final sessionData = {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'sessionId': sessionId,
      'userId': data['userId'],
      'tokenType': data['tokenType'],
      'sessionExpiresAt': sessionExpiresAt,
    };

    // Map ko JSON string mein convert karo
    final sessionJson = jsonEncode(sessionData);

    // Complete session securely save karo
    await _storage.write(key: _tokenKey, value: sessionJson);
  }

  // Secure storage se session information hasil karo
  Future<Map<String, dynamic>?> getSessionData() async {
    // Saved session read karo
    final savedData = await _storage.read(key: _tokenKey);

    // Agar session mojood nahi hai
    if (savedData == null || savedData.isEmpty) {
      return null;
    }

    // Purane login ka access token bhi support karo
    if (!savedData.trimLeft().startsWith('{')) {
      return {'accessToken': savedData};
    }

    // JSON string ko Dart object mein convert karo
    final result = jsonDecode(savedData);

    // Session ka format check karo
    if (result is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved session.');
    }

    return result;
  }

  // Saved session se access token hasil karo
  Future<String?> getToken() async {
    final sessionData = await getSessionData();

    final token = sessionData?['accessToken'];

    if (token is String && token.isNotEmpty) {
      return token;
    }

    return null;
  }

  // Saved refresh token hasil karo
  Future<String?> getRefreshToken() async {
    final sessionData = await getSessionData();

    final token = sessionData?['refreshToken'];

    if (token is String && token.isNotEmpty) {
      return token;
    }

    return null;
  }

  // Saved session ID hasil karo
  Future<String?> getSessionId() async {
    final sessionData = await getSessionData();

    return sessionData?['sessionId']?.toString();
  }

  // Logout ya invalid session par saved JWT delete karo
  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
  }

  // Backend aur mobile dono se logout karo
  Future<bool> logout(ApiService api) async {
    // Dobara logout request bhejne se roko
    if (_loggingOut.contains(_tokenKey)) {
      throw StateError('Logout already in progress.');
    }

    _loggingOut.add(_tokenKey);

    // Backend logout ka result
    bool serverRevoked = false;

    try {
      try {
        // Agar refresh request chal rahi hai to uska wait karo
        final pendingRefresh = _refreshRequests[_tokenKey];

        if (pendingRefresh != null) {
          await pendingRefresh;
        }

        // Latest access token hasil karo
        final token = await getToken();

        if (token != null && token.isNotEmpty) {
          // Backend par logout request bhejo
          final response = await api.post('/api/auth/logout', {}, token: token);

          // Backend logout successful hai
          if (response.statusCode == 200 || response.statusCode == 204) {
            serverRevoked = true;
          }
        }
      } catch (e) {
        // Backend unavailable ho to server logout confirm nahi hua
        serverRevoked = false;
      }

      // Mobile se saved authentication information delete karo
      await clearSession();

      // Backend logout ka result return karo
      return serverRevoked;
    } finally {
      // Logout complete hone par tracking remove karo
      _loggingOut.remove(_tokenKey);
    }
  }

  // Backend se saved session ki validity check karo
  Future<SessionStatus> checkSession(ApiService api) async {
    try {
      // Secure storage se access token nikalo
      final token = await getToken();

      // Token nahi hai to user logged out hai
      if (token == null || token.isEmpty) {
        return SessionStatus.signedOut;
      }

      // Backend se access token verify karo
      final response = await api.get('/api/auth/me', token: token);

      // Access token valid hai
      if (response.statusCode == 200) {
        return SessionStatus.authenticated;
      }

      // Access token expire ya invalid ho gaya hai
      if (response.statusCode == 401) {
        // Refresh token se nayi session credentials hasil karo
        return await refreshSession(api, token);
      }

      // Unexpected response par session preserve karo
      return SessionStatus.unavailable;
    } on TimeoutException {
      // Backend response dene mein zyada waqt le raha hai
      return SessionStatus.unavailable;
    } on http.ClientException {
      // Backend se connection nahi ho raha
      return SessionStatus.unavailable;
    } catch (e) {
      // Secure storage ya unexpected error
      return SessionStatus.unavailable;
    }
  }

  // Expired access token ko renew karo
  Future<SessionStatus> refreshSession(
    ApiService api,
    String rejectedToken,
  ) async {
    // Logout chal raha hai to session refresh na karo
    if (_loggingOut.contains(_tokenKey)) {
      return SessionStatus.unavailable;
    }
    // Check karo refresh request pehle se chal rahi hai
    final existingRequest = _refreshRequests[_tokenKey];

    if (existingRequest != null) {
      // Nayi request bhejne ke bajaye existing result ka wait karo
      return await existingRequest;
    }

    // Nayi refresh request start karo
    final request = renewSession(api, rejectedToken);

    // Running request ko store karo
    _refreshRequests[_tokenKey] = request;

    try {
      // Refresh operation ka result return karo
      return await request;
    } finally {
      // Request complete hone par tracking remove karo
      _refreshRequests.remove(_tokenKey);
    }
  }

  // Backend se naye authentication tokens hasil karo
  Future<SessionStatus> renewSession(
    ApiService api,
    String rejectedToken,
  ) async {
    // Latest saved session hasil karo
    final sessionData = await getSessionData();

    final accessToken = sessionData?['accessToken'];
    final refreshToken = sessionData?['refreshToken'];

    // Session mojood nahi hai
    if (accessToken is! String || accessToken.isEmpty) {
      return SessionStatus.signedOut;
    }

    // Check karo token kisi aur request ne refresh to nahi kar diya
    if (accessToken != rejectedToken) {
      final response = await api.get('/api/auth/me', token: accessToken);

      if (response.statusCode == 200) {
        return SessionStatus.authenticated;
      }

      return SessionStatus.unavailable;
    }

    // Refresh token available nahi hai
    if (refreshToken is! String || refreshToken.isEmpty) {
      await clearSession();

      return SessionStatus.signedOut;
    }

    try {
      // Backend ko refresh token bhejo
      final response = await api.post('/api/auth/refresh', {
        'refreshToken': refreshToken,
      });

      // Sirf woh jawab retry karo jo rotation se pehle reject hua ho.
      if (_refreshRejectedBeforeRotation(response)) {
        return SessionStatus.unavailable;
      }

      // Backend ne naye tokens return kiye
      if (response.statusCode == 200) {
        // JSON response decode karo
        final result = jsonDecode(response.body);

        // Response ka format check karo
        if (result is Map<String, dynamic>) {
          // Tamam naye session tokens securely save karo
          await saveSession(result);

          return SessionStatus.authenticated;
        }
      }
    } catch (e) {
      // Refresh ka result confirm nahi hua
      // Purana refresh token dobara use nahi karna
    }

    // Refresh fail ya uncertain ho to dobara login karwao
    await clearSession();

    return SessionStatus.signedOut;
  }

  bool _refreshRejectedBeforeRotation(http.Response response) {
    if (response.statusCode != 409 && response.statusCode != 503) {
      return false;
    }
    try {
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) return false;
      return (response.statusCode == 409 &&
              body['message'] ==
                  'Another operation is in progress. Refresh and retry.') ||
          (response.statusCode == 503 &&
              body['message'] ==
                  'Authentication completion awaits approved schema activation.');
    } on FormatException {
      return false;
    }
  }
}
