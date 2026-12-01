import 'dart:async';
import 'dart:convert';

import 'package:fyp/models/registration_draft.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';
import 'session_service.dart';

// Signup request ke possible results
enum SignupStatus { sessionReceived, loginRequired, failed, uncertain }

// Signup API ka result store karne ke liye
class SignupResult {
  final SignupStatus status;

  // User ko dikhane ke liye message
  final String message;

  // Backend se receive hui session information
  final Map<String, dynamic>? sessionData;

  const SignupResult({
    required this.status,
    required this.message,
    this.sessionData,
  });
}

class AuthService {
  // Backend ko request bhejne ke liye
  final ApiService api;

  // JWT token save karne ke liye
  final SessionService session;

  // Constructor se dono services receive karo
  AuthService({required this.api, required this.session});
  // Backend par login request bhejo

  // Backend par login request bhejo
  Future<String?> login(String identifier, String password) async {
    try {
      // Login request ka data banao
      final data = {'identifier': identifier.trim(), 'password': password};

      // Backend ko login request bhejo
      final response = await api.post('/api/Auth/login', data);

      // Successful login
      if (response.statusCode == 200) {
        // Backend ka JSON response decode karo
        final result = jsonDecode(response.body);

        // Response ka format check karo
        if (result is! Map<String, dynamic>) {
          return 'Invalid server response.';
        }

        // Complete session securely save karo
        try {
          await session.saveSession(result);
        } on FormatException {
          return 'Incomplete session information received.';
        } catch (e) {
          return 'Unable to save session.';
        }

        // Null ka matlab login successful hai
        return null;
      }

      // Email, phone ya password ghalat hai
      if (response.statusCode == 401) {
        return 'Invalid email/phone or password.';
      }

      // Login request ka data ghalat hai
      if (response.statusCode == 400) {
        return 'Please check your login information.';
      }

      // Bohat zyada login requests bheji gayi hain
      if (response.statusCode == 429) {
        return 'Too many attempts. Please try again later.';
      }

      // Koi aur server error
      return 'Login failed. Please try again.';
    } on TimeoutException {
      return 'Server response timed out.';
    } on http.ClientException {
      return 'Unable to connect to server.';
    } on FormatException {
      return 'Invalid server response.';
    } catch (e) {
      return 'Something went wrong.';
    }
  }

  // Recovery code ki madad se password reset karo
  Future<String?> resetPassword(String recoveryCode, String newPassword) async {
    try {
      // Backend ke liye request data banao
      final data = {
        'recoveryCode': recoveryCode.trim(),
        'newPassword': newPassword,
      };

      // Password reset API call karo
      final response = await api.post('/api/auth/recovery/reset', data);

      // Password successfully reset ho gaya
      if (response.statusCode == 200 || response.statusCode == 204) {
        return null;
      }

      // Invalid recovery code ya password validation error
      if (response.statusCode == 400 ||
          response.statusCode == 401 ||
          response.statusCode == 404) {
        return 'Invalid recovery code or password.';
      }

      // Bohat zyada attempts ki gayi hain
      if (response.statusCode == 429) {
        return 'Too many attempts. Please try again later.';
      }

      return 'Password reset could not be confirmed.';
    } on TimeoutException {
      return 'Request timed out. Try logging in with your new password first.';
    } on http.ClientException {
      return 'Connection lost. Password reset could not be confirmed.';
    } catch (e) {
      return 'Something went wrong. Password reset could not be confirmed.';
    }
  }

  // Backend par signup request bhejo
  Future<SignupResult> signup(RegistrationDraft draft) async {
    try {
      // Registration object ko API format mein convert karo
      final data = draft.toJson();

      // Backend ko signup request bhejo
      final response = await api.post('/api/Auth/signup', data);

      // Successful registration aur session receive hui
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        // Backend response ka format check karo
        if (result is! Map<String, dynamic>) {
          return const SignupResult(
            status: SignupStatus.uncertain,
            message: 'Unable to verify registration result. Try logging in.',
          );
        }

        // Access token hasil karo
        final token = result['accessToken'];

        // Check karo token receive hua hai
        if (token is! String || token.isEmpty) {
          return const SignupResult(
            status: SignupStatus.uncertain,
            message: 'Session not received. Please try logging in.',
          );
        }

        // Tamam session information return karo
        return SignupResult(
          status: SignupStatus.sessionReceived,
          message: 'Account created successfully.',
          sessionData: result,
        );
      }

      // Account create hua lekin session issue nahi hui
      if (response.statusCode == 201) {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic> &&
            result['accountCreated'] == true &&
            result['requiresLogin'] == true) {
          return const SignupResult(
            status: SignupStatus.loginRequired,
            message: 'Account created. Please log in.',
          );
        }

        return const SignupResult(
          status: SignupStatus.uncertain,
          message: 'Please try logging in before registering again.',
        );
      }

      // Registration data valid nahi hai
      if (response.statusCode == 400) {
        return const SignupResult(
          status: SignupStatus.failed,
          message: 'Please check your registration information.',
        );
      }

      // Duplicate email, phone ya doosra conflict
      if (response.statusCode == 409) {
        return const SignupResult(
          status: SignupStatus.failed,
          message: 'Account or registration information conflicts with existing data.',
        );
      }

      // Bohat zyada requests bheji gayi hain
      if (response.statusCode == 429) {
        return const SignupResult(
          status: SignupStatus.failed,
          message: 'Too many requests. Please try again later.',
        );
      }

      // Unexpected server response
      return const SignupResult(
        status: SignupStatus.uncertain,
        message: 'Registration could not be confirmed. Try logging in first.',
      );
    } on TimeoutException {
      // Request ka result confirm nahi ho saka
      return const SignupResult(
        status: SignupStatus.uncertain,
        message: 'Server timed out. Try logging in before registering again.',
      );
    } on http.ClientException {
      // Backend connection ka masla
      return const SignupResult(
        status: SignupStatus.uncertain,
        message: 'Connection failed. Check your connection and try logging in.',
      );
    } on FormatException {
      // Backend ka JSON response valid nahi hai
      return const SignupResult(
        status: SignupStatus.uncertain,
        message: 'Invalid server response. Try logging in first.',
      );
    } catch (e) {
      // Unexpected error handle karo
      return const SignupResult(
        status: SignupStatus.uncertain,
        message: 'Unable to confirm registration.',
      );
    }
  }

  // User ke liye recovery code generate karo
  Future<RecoveryCodeResult> generateRecoveryCode(
    String currentPassword,
  ) async {
    try {
      // Pehle session ki validity check karo
      final status = await session.checkSession(api);

      if (status != SessionStatus.authenticated) {
        return RecoveryCodeResult(
          message: 'Unable to verify session. Please try again or log in.',
        );
      }

      // Latest access token hasil karo
      final token = await session.getToken();

      if (token == null || token.isEmpty) {
        return RecoveryCodeResult(message: 'Please log in first.');
      }

      // Backend ko current password bhejo
      final response = await api.post('/api/auth/recovery-code', {
        'currentPassword': currentPassword,
      }, token: token);

      // Recovery code successfully generate hua
      if (response.statusCode == 200) {
        // Backend ka JSON response decode karo
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic>) {
          final code = result['recoveryCode'];

          // Recovery code ki value check karo
          if (code is String && code.isNotEmpty) {
            return RecoveryCodeResult(
              recoveryCode: code,
              message: 'Save this recovery code somewhere safe.',
            );
          }
        }

        return RecoveryCodeResult(
          message: 'Recovery code could not be received. Generate a new code.',
        );
      }

      // Current password incorrect hai
      if (response.statusCode == 400) {
        return RecoveryCodeResult(
          message: 'Please check your current password.',
        );
      }

      // Authentication session invalid hai
      if (response.statusCode == 401) {
        return RecoveryCodeResult(
          message: 'Session expired. Please log in again.',
        );
      }

      // Bohat zyada requests bheji gayi hain
      if (response.statusCode == 429) {
        return RecoveryCodeResult(
          message: 'Too many attempts. Please try again later.',
        );
      }

      return RecoveryCodeResult(
        message: 'Recovery code generation could not be confirmed.',
      );
    } on TimeoutException {
      return RecoveryCodeResult(
        message: 'Request timed out. Generate a new code when connected.',
      );
    } on http.ClientException {
      return RecoveryCodeResult(
        message:
            'Connection lost. Recovery code generation could not be confirmed.',
      );
    } catch (e) {
      return RecoveryCodeResult(message: 'Unable to receive recovery code.');
    }
  }
}

// Recovery code API ka result store karo
class RecoveryCodeResult {
  final String? recoveryCode;
  final String message;

  RecoveryCodeResult({this.recoveryCode, required this.message});
}
