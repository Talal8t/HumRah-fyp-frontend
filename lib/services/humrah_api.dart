import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class HumrahApi {
  static final instance = HumrahApi();
  // Source backend ka HTTP launch profile port 5275 use karta hai.
  // Zaroorat par HUMRAH_API_URL se reachable host set kar sakte hain.
  static const baseUrl = String.fromEnvironment(
    'HUMRAH_API_URL',
    defaultValue: 'http://localhost:5275',
  );
  static const _tokenKey = 'humrah_access_token';
  final _storage = const FlutterSecureStorage();
  String? token;
  final http.Client _client;

  HumrahApi({http.Client? client}) : _client = client ?? http.Client();
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    request.headers['Accept'] = 'application/json';
    if (authenticated && token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _send(request, authenticated);
  }

  Future<dynamic> upload(
    String path,
    Map<String, String> fields,
    List<http.MultipartFile> files,
  ) {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);
    request.files.addAll(files);
    return _send(request, true);
  }

  Future<dynamic> _send(http.BaseRequest request, bool authenticated) async {
    late http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 30)),
      ).timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw ApiException(
        'The server did not respond within 30 seconds. Please retry.',
        operation: '${request.method} ${request.url.path}',
        errorCode: 'request_timeout',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the server. Check the connection to the backend and try again.',
        operation: '${request.method} ${request.url.path}',
        errorCode: 'connection_failed',
      );
    }
    dynamic data;
    try {
      data = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      data = null;
    }
    if (response.statusCode == 401 &&
        authenticated &&
        request.headers['Authorization'] == 'Bearer $token') {
      await logout();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (data is Map) {
        final details = _validationErrorDetails(data['errors']);
        if (details.isNotEmpty) {
          throw ApiException(
            details.join(' '),
            statusCode: response.statusCode,
            operation: '${request.method} ${request.url.path}',
          );
        }
      }
      final code = data is Map ? data['code'] as String? : null;
      final guidance = _businessRuleMessage(code);
      throw ApiException(
        guidance ??
            (data is Map
                ? (data['message'] ??
                          data['code'] ??
                          data['title'] ??
                          'Request failed.')
                      .toString()
                : 'Request failed.'),
        errorCode: code,
        statusCode: response.statusCode,
        operation: '${request.method} ${request.url.path}',
      );
    }
    return data;
  }

  String? _businessRuleMessage(String? code) => switch (code) {
    'fare_approval_required' => 'The Rider must review and approve the fare before the Driver can accept.',
    'approved_route_changed' => 'The route has changed since fare approval. The Rider needs to withdraw this request and send a new request.',
    'preview_again' =>
      'The ride changed while processing. Refresh and try again.',
    'seats_unavailable' =>
      'The requested seats are no longer available. Refresh the ride.',
    'luggage_capacity_unavailable' =>
      'There is no longer enough luggage space for this request.',
    'request_not_pending' => 'This request has already been handled. Refresh to see its current status.',
    'request_not_found' =>
      'This request is unavailable or belongs to another account.',
    'booking_not_cancellable' =>
      'This booking can no longer be cancelled in its current journey state.',
    _ => null,
  };

  // API validation ki details dikhao taa ke form ki ghalti theek ho sake.
  List<String> _validationErrorDetails(Object? errors) {
    if (errors is List) {
      return [
        for (final error in errors.whereType<Map>())
          if (error['description'] is String) error['description'] as String,
      ];
    }
    if (errors is Map) {
      return [
        for (final field in errors.values.whereType<List>())
          ...field.whereType<String>(),
      ];
    }
    return [];
  }

  Future<Uint8List> downloadDriverDocument(int documentId) async {
    final currentToken = token;
    if (currentToken == null) {
      throw const ApiException('Sign in to view documents.');
    }
    final response = await _client
        .get(
          Uri.parse('$baseUrl/api/driver/documents/$documentId/file'),
          headers: {'Authorization': 'Bearer $currentToken'},
        )
        .timeout(const Duration(seconds: 30));
    if (currentToken != token) {
      throw const ApiException('The session has changed.');
    }
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      throw const ApiException('Unable to load this document.');
    }
    return response.bodyBytes;
  }

  Future<void> login(String identifier, String password) async {
    final data = await request(
      'POST',
      '/api/auth/login',
      authenticated: false,
      body: {'identifier': identifier, 'password': password},
    );
    await _saveToken(data);
  }

  Future<void> signup(Map<String, dynamic> values) async {
    final data = await request(
      'POST',
      '/api/auth/signup',
      authenticated: false,
      body: values,
    );
    await _saveToken(data);
  }

  Future<void> _saveToken(dynamic data) async {
    if (data is! Map ||
        data['accessToken'] is! String ||
        (data['accessToken'] as String).isEmpty) {
      throw const ApiException('Invalid authentication response.');
    }
    final accessToken = data['accessToken'] as String;
    try {
      await _storage.write(key: _tokenKey, value: accessToken);
    } on PlatformException {
      throw const ApiException(
        'The server signed you in, but the device could not save the session. Restart the app and sign in.',
        errorCode: 'secure_storage_failed',
      );
    }
    token = accessToken;
  }

  // Check karo ke user login hai ya nahi.
  bool get isLoggedIn => token != null && token!.isNotEmpty;

  // Logout par JWT token memory se clear ho jayega.
  Future<bool> restoreSession() async {
    try {
      token = await _storage.read(key: _tokenKey);
      if (!isLoggedIn) return false;
      // Purana token server se check karo phir screen kholo.
      await request('GET', '/api/auth/me');
      return true;
    } catch (_) {
      token = null;
      return false;
    }
  }

  Future<void> logout() async {
    token = null;
    await _storage.delete(key: _tokenKey);
  }
}

class ApiException implements Exception {
  final String _message;
  final int? statusCode;
  final String? operation;
  final String? errorCode;

  const ApiException(
    this._message, {
    this.statusCode,
    this.operation,
    this.errorCode,
  });

  String get message {
    if (!kDebugMode) return _message;
    final details = [
      ?operation,
      if (statusCode != null) 'HTTP $statusCode',
      ?errorCode,
    ];
    return details.isEmpty ? _message : '$_message\n${details.join(' · ')}';
  }

  @override
  String toString() => message;
}
