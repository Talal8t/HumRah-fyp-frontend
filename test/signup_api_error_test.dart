import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('signup surfaces the validation detail returned by IIS', () async {
    final api = HumrahApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'message': 'Signup failed',
            'errors': [
              {
                'code': 'PasswordRequiresDigit',
                'description': 'Passwords must have at least one digit.',
              },
            ],
          }),
          400,
        ),
      ),
    );

    await expectLater(
      api.signup({}),
      throwsA(
        isA<ApiException>()
            .having(
              (error) => error.message,
              'message',
              contains('Passwords must have at least one digit.'),
            )
            .having((error) => error.statusCode, 'HTTP status', 400)
            .having(
              (error) => error.operation,
              'operation',
              'POST /api/auth/signup',
            ),
      ),
    );
  });
}
