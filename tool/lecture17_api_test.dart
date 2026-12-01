import 'dart:convert';

import 'package:fyp/services/api_service.dart';

Future<void> main() async {
  // Local backend ka URL
  final api = ApiService(baseUrl: 'http://127.0.0.1:5275');

  try {
    // Test 1: JWT ke baghair protected API
    final authResponse = await api.get('/api/auth/me');

    print('Auth status: ${authResponse.statusCode}');

    // Test 2: Aisa endpoint jo exist nahi karta
    final missingResponse = await api.get('/api/lecture17-not-found');

    print('Missing endpoint: ${missingResponse.statusCode}');

    // Test 3: Required fields ke baghair login
    final loginResponse = await api.post('/api/auth/login', {});

    print('Login validation: ${loginResponse.statusCode}');

    // JSON response ko Dart object mein convert karo
    final result = jsonDecode(loginResponse.body);

    print('Validation title: ${result['title']}');

    // Actual results ko expected results se compare karo
    if (authResponse.statusCode != 401 ||
        missingResponse.statusCode != 404 ||
        loginResponse.statusCode != 400) {
      throw StateError('API tests failed');
    }

    print('All API tests passed!');
  } finally {
    // Test complete hone par client close karo
    api.close();
  }
}
