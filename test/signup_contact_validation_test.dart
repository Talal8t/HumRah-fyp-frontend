import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/helpers/signup_contact_validation.dart';

void main() {
  test('primary contact is required and secondary contact can be blank', () {
    for (final email in [true, false]) {
      expect(validateSignupContact(' ', isEmail: email), isNotNull);
      expect(
        validateSignupContact(' ', isEmail: email, optional: true),
        isNull,
      );
    }
  });

  test('any supplied contact must be valid', () {
    expect(validateSignupContact('person@example.com', isEmail: true), isNull);
    expect(validateSignupContact('+92 300-1234567', isEmail: false), isNull);
    expect(
      validateSignupContact('not-email', isEmail: true, optional: true),
      isNotNull,
    );
    expect(
      validateSignupContact('12345', isEmail: false, optional: true),
      isNotNull,
    );
  });
}
