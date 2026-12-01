import 'dart:convert';
import 'dart:typed_data';

import 'package:http_parser/http_parser.dart';
import 'package:fyp/config/api_config.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Backend ka base URL
  final String baseUrl;

  // HTTP package ka reusable client
  final http.Client _client = http.Client();

  // Request timeout
  final Duration _timeout = const Duration(seconds: 10);

  // Constructor
  ApiService({this.baseUrl = ApiConfig.baseUrl});

  // Backend se data receive karo
  Future<http.Response> get(String path, {String? token}) async {
    // Complete API URL banao
    final url = Uri.parse('$baseUrl$path');

    // Request headers banao
    final headers = <String, String>{
      'Accept': 'application/json',

      // Token mojood ho to authorization header mein bhejo
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    // GET request bhejo
    final response = await _client.get(url, headers: headers);

    return response;
  }

  // Backend ko JSON data bhejo
  Future<http.Response> post(
    String path,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    // Complete API URL banao
    final url = Uri.parse('$baseUrl$path');

    // Request headers banao
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',

      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    // Dart Map ko JSON string mein convert karo
    final body = jsonEncode(data);

    // POST request bhejo
    final response = await _client.post(url, headers: headers, body: body);

    return response;
  }

  // HTTP client ke resources release karo
  void close() {
    _client.close();
  }

  // Backend mein existing information update karne ke liye
  Future<http.Response> put(
    String path,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    // Protected endpoint ke liye JWT attach karo
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    // PUT request backend ko bhejo
    return _client
        .put(uri, headers: headers, body: jsonEncode(data))
        .timeout(_timeout);
  }

  // Backend se record remove karne ke liye
  Future<http.Response> delete(String path, {String? token}) async {
    final uri = Uri.parse('$baseUrl$path');

    final headers = <String, String>{'Accept': 'application/json'};

    // Authentication token attach karo
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return _client.delete(uri, headers: headers).timeout(_timeout);
  }

  // Record ki specific information update karne ke liye
  Future<http.Response> patch(
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    final headers = <String, String>{'Accept': 'application/json'};

    // Authentication token attach karo
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    // Agar body available hai to JSON header add karo
    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }

    // PATCH request backend ko send karo
    return _client
        .patch(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(_timeout);
  }

  // Image upload karne ke liye multipart PUT request
  Future<http.Response> putMultipart(
    String path, {
    required Uint8List imageBytes,
    required String fileName,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    // Multipart request create karo
    final request = http.MultipartRequest('PUT', uri);

    request.headers['Accept'] = 'application/json';

    // JWT token attach karo
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    // Image ka content type decide karo
    final isPng = fileName.toLowerCase().endsWith('.png');

    // Backend ke image field mein file attach karo
    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
        contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
      ),
    );

    // Actual request backend ko bhejo
    final response = await _client.send(request).timeout(_timeout);

    // Streamed response ko normal HTTP response banao
    return http.Response.fromStream(response).timeout(_timeout);
  }

  // Multiple images aur text fields backend ko bhejo
  Future<http.Response> postMultipart(
    String path, {
    required Map<String, String> fields,
    required Map<String, String> files,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    final request = http.MultipartRequest('POST', uri);

    request.headers['Accept'] = 'application/json';

    // JWT token attach karo
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    // Tamam text fields attach karo
    request.fields.addAll(fields);

    // Tamam images attach karo
    for (final file in files.entries) {
      final isPng = file.value.toLowerCase().endsWith('.png');

      request.files.add(
        await http.MultipartFile.fromPath(
          file.key,
          file.value,
          contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
        ),
      );
    }

    // Request backend ko send karo
    final response = await _client.send(request).timeout(_timeout);

    return http.Response.fromStream(response).timeout(_timeout);
  }
}
