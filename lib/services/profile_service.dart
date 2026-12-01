import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:fyp/models/user_profile.dart';
import 'package:fyp/services/protected_api_service.dart';

class ProfileService {
  // Protected API requests ke liye existing service
  final ProtectedApiService protectedApi;

  ProfileService({required this.protectedApi});

  // Logged-in user ki profile hasil karo
  Future<UserProfile> getMyProfile() async {
    // Backend ko authenticated GET request bhejo
    final response = await protectedApi.get('/api/Profile/me');

    // Profile successfully receive hui
    if (response.statusCode == 200) {
      // JSON response ko decode karo
      final result = jsonDecode(response.body);
      debugPrint('Current Mode: ${result['currentMode']}');

      debugPrint('Driver Verified: ${result['driverVerified']}');

      debugPrint('Driver Eligibility: ${result['driverEligibility']}');
      // Response ka format check karo
      if (result is! Map<String, dynamic>) {
        throw FormatException('Invalid profile response.');
      }

      // JSON ko UserProfile object mein convert karo
      return UserProfile.fromJson(result);
    }

    // Authentication invalid hai
    if (response.statusCode == 401) {
      throw Exception('Please log in again.');
    }

    // Profile database mein nahi mili
    if (response.statusCode == 404) {
      throw Exception('Profile not found.');
    }

    // Koi aur server error
    throw Exception('Unable to load profile.');
  }

  // User ki personal information update karo
  Future<String?> updatePersonalInfo({
    required String fullName,
    String? gender,
  }) async {
    // Backend ke expected format mein data banao
    final data = {'fullName': fullName.trim(), 'gender': gender};

    // Protected PUT request bhejo
    final response = await protectedApi.put('/api/Profile/personal', data);

    // Backend ne information successfully save kar di
    if (response.statusCode == 204) {
      return null;
    }

    if (response.statusCode == 400) {
      return 'Please check your personal information.';
    }

    if (response.statusCode == 401) {
      return 'Session expired. Please log in again.';
    }

    if (response.statusCode == 404) {
      return 'User not found.';
    }

    return 'Unable to confirm the update. '
        'Check your profile before trying again.';
  }

  // Backend se logged-in user ke emergency contacts lo
  Future<List<Map<String, dynamic>>> getEmergencyContacts() async {
    final response = await protectedApi.get('/api/Profile/emergency-contacts');

    if (response.statusCode == 200) {
      // JSON response ko Dart list mein convert karo
      final result = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(result);
    }

    throw Exception('Unable to load emergency contacts.');
  }

  // Email add ya update karo
  Future<String?> saveEmail({
    required String newEmail,
    required String currentPassword,
    required bool hasExistingEmail,
  }) async {
    // Backend ke expected format mein request body
    final data = {
      'newEmail': newEmail.trim(),
      'currentPassword': currentPassword,
    };

    // Email already available hai to PUT,
    // warna POST request bhejo
    final response = hasExistingEmail
        ? await protectedApi.put('/api/Profile/email', data)
        : await protectedApi.post('/api/Profile/email', data);

    // Successful database update
    if (response.statusCode == 204) {
      return null;
    }

    // Backend ka actual error message retrieve karo
    if (response.statusCode == 400 || response.statusCode == 409) {
      try {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic> && result['message'] is String) {
          return result['message'] as String;
        }
      } catch (_) {
        // Agar JSON message available nahi hai
      }

      return response.statusCode == 409
          ? 'Email already registered or present.'
          : 'Please check your email and current password.';
    }

    if (response.statusCode == 401) {
      return 'Session expired. Please log in again.';
    }

    if (response.statusCode == 404) {
      return 'User not found.';
    }

    return 'Unable to confirm the update. '
        'Check your profile before trying again.';
  }

  // User ka phone number add ya update karo
  Future<String?> savePhoneNumber({
    required String newPhoneNumber,
    required String currentPassword,
    required bool hasExistingPhone,
  }) async {
    // Backend ke expected format mein data banao
    final data = {
      'newPhoneNumber': newPhoneNumber.trim(),
      'currentPassword': currentPassword,
    };

    // Existing phone hai to PUT, warna POST
    final response = hasExistingPhone
        ? await protectedApi.put('/api/Profile/phone', data)
        : await protectedApi.post('/api/Profile/phone', data);

    // Database update successful
    if (response.statusCode == 204) {
      return null;
    }

    // Backend ka actual error message lo
    if (response.statusCode == 400 || response.statusCode == 409) {
      try {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic> && result['message'] is String) {
          return result['message'] as String;
        }
      } catch (_) {
        // JSON message available nahi hai
      }
      return response.statusCode == 409
          ? 'Phone number already registered or present.'
          : 'Please check your phone number and password.';
    }

    if (response.statusCode == 401) {
      return 'Session expired. Please log in again.';
    }

    if (response.statusCode == 404) {
      return 'User not found.';
    }

    return 'Unable to confirm the update. '
        'Check your profile before trying again.';
  }
  // ==========================================
  // DELETE EMERGENCY CONTACT
  // ==========================================

  // Backend se emergency contact remove karo
  // Emergency contact database se remove karo
  Future<String?> deleteEmergencyContact(int contactId) async {
    final response = await protectedApi.delete(
      '/api/Profile/emergency-contacts/$contactId',
    );

    if (response.statusCode == 204) {
      return null;
    }

    if (response.statusCode == 409) {
      return 'Cannot remove contact right now.';
    }

    if (response.statusCode == 404) {
      return 'Contact not found.';
    }

    return 'Unable to confirm contact removal.';
  }

  // Selected contact ko primary banao
  Future<String?> setPrimaryEmergencyContact(int contactId) async {
    final response = await protectedApi.patch(
      '/api/Profile/emergency-contacts/$contactId/primary',
    );

    if (response.statusCode == 204) {
      return null;
    }

    if (response.statusCode == 404) {
      return 'Contact not found.';
    }

    if (response.statusCode == 409) {
      return 'Another operation is in progress. Please try again.';
    }

    return 'Unable to confirm primary contact update.';
  }

  // ==========================================
  // COMMON CONTACT RESPONSE HANDLING
  // ==========================================

  // Emergency contact APIs ke responses handle karo
  String? _contactActionResult(int statusCode, String body) {
    // Operation successfully complete ho gayi
    if (statusCode == 204) {
      return null;
    }

    // Authentication invalid hai
    if (statusCode == 401) {
      return 'Please log in again.';
    }

    // Contact database mein nahi mila
    if (statusCode == 404) {
      return 'Contact not found.';
    }

    // Validation ya conflict error
    if (statusCode == 400 || statusCode == 409) {
      try {
        final result = jsonDecode(body);

        if (result is Map<String, dynamic>) {
          // Backend ka actual error message
          if (result['message'] is String) {
            return result['message'] as String;
          }

          // DTO validation errors retrieve karo
          final errors = result['errors'];

          if (errors is Map && errors.isNotEmpty) {
            final firstError = errors.values.first;

            if (firstError is List && firstError.isNotEmpty) {
              return firstError.first.toString();
            }
          }
        }
      } catch (_) {
        // Agar response valid JSON nahi hai
      }

      return 'Unable to complete contact action.';
    }

    // Unknown server error
    return 'Unable to confirm the update. '
        'Please check your contacts.';
  }

  // Naya emergency contact database mein save karo
  Future<String?> addEmergencyContact({
    required String contactName,
    required String phoneNumber,
    required String relationship,
  }) async {
    final data = {
      'contactName': contactName.trim(),
      'phoneNumber': phoneNumber,
      'relationship': relationship,
    };

    final response = await protectedApi.post(
      '/api/Profile/emergency-contacts',
      data,
    );

    // Naya contact successfully create hua
    if (response.statusCode == 201) {
      return null;
    }

    return _contactActionResult(response.statusCode, response.body);
  }

  // Existing emergency contact update karo
  Future<String?> updateEmergencyContact({
    required int contactId,
    required String contactName,
    required String phoneNumber,
    required String relationship,
  }) async {
    final data = {
      'contactName': contactName.trim(),
      'phoneNumber': phoneNumber,
      'relationship': relationship,
    };

    final response = await protectedApi.put(
      '/api/Profile/emergency-contacts/$contactId',
      data,
    );

    return _contactActionResult(response.statusCode, response.body);
  }

  // User ka password backend mein update karo
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    // Backend ke expected format mein data banao
    final data = {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    };

    // Authenticated PUT request bhejo
    final response = await protectedApi.put('/api/Profile/password', data);

    // Password successfully update ho gaya
    if (response.statusCode == 204) {
      return null;
    }

    // Backend validation errors
    if (response.statusCode == 400) {
      try {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic>) {
          // Backend ka actual error message
          if (result['message'] is String) {
            return result['message'] as String;
          }

          // DTO validation errors
          final errors = result['errors'];

          if (errors is Map && errors.isNotEmpty) {
            final firstError = errors.values.first;

            if (firstError is List && firstError.isNotEmpty) {
              return firstError.first.toString();
            }
          }
        }
      } catch (_) {
        // JSON message available nahi hai
      }

      return 'Please check your password requirements.';
    }

    if (response.statusCode == 401) {
      return 'Session expired. Please log in again.';
    }

    if (response.statusCode == 404) {
      return 'User not found.';
    }

    if (response.statusCode == 503) {
      return 'Server temporarily unavailable. '
          'Check your account before trying again.';
    }

    return 'Unable to confirm password update. '
        'Please check which password works before retrying.';
  }

  // Backend se actual profile photo retrieve karo
  Future<Uint8List?> getProfilePhoto() async {
    final response = await protectedApi.get('/api/Profile/photo');

    // Actual image bytes receive hui hain
    if (response.statusCode == 200) {
      if (response.bodyBytes.isEmpty) {
        throw Exception('Invalid profile photo.');
      }

      return response.bodyBytes;
    }

    // User ki saved profile photo nahi hai
    if (response.statusCode == 404) {
      return null;
    }

    if (response.statusCode == 401) {
      throw Exception('Please log in again.');
    }

    throw Exception('Unable to load profile photo.');
  }

  // Backend mein profile photo upload karo
  Future<String?> uploadProfilePhoto({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final response = await protectedApi.putMultipart(
      '/api/Profile/photo',
      imageBytes: imageBytes,
      fileName: fileName,
    );

    // Photo successfully save ho gayi
    if (response.statusCode == 200) {
      return null;
    }

    if (response.statusCode == 400) {
      try {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic> && result['message'] is String) {
          return result['message'] as String;
        }
      } catch (_) {
        // JSON message available nahi hai
      }

      return 'Please select a valid JPG or PNG image.';
    }

    if (response.statusCode == 401) {
      return 'Please log in again.';
    }

    if (response.statusCode == 404) {
      return 'User not found.';
    }

    if (response.statusCode == 413) {
      return 'Image size is too large.';
    }

    return 'Unable to confirm photo upload. '
        'Please check your profile photo.';
  }

  // Backend se driver preferences retrieve karo
  Future<List<Map<String, dynamic>>> getDriverPreferences() async {
    final response = await protectedApi.get('/api/Profile/driver/preferences');

    // Preferences successfully receive hui hain
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      debugPrint('Preferences Status: ${response.statusCode}');
      debugPrint('Preferences Response: ${response.body}');
      // Response ka format check karo
      if (result is! List) {
        throw FormatException('Invalid preferences response.');
      }

      // JSON list ko Dart list mein convert karo
      return List<Map<String, dynamic>>.from(result);
    }

    if (response.statusCode == 401) {
      throw Exception('Please log in again.');
    }

    throw Exception('Unable to load driving preferences.');
  }

  // Driver ki selected preferences database mein save karo
  Future<String?> saveDriverPreferences(
    List<Map<String, dynamic>> preferences,
  ) async {
    // Backend DTO ke according request body
    final data = {'preferences': preferences};

    // Authenticated PUT request bhejo
    final response = await protectedApi.put(
      '/api/Profile/driver/preferences',
      data,
    );

    // Preferences successfully save ho gayi hain
    if (response.statusCode == 204) {
      return null;
    }

    if (response.statusCode == 400) {
      try {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic> && result['message'] is String) {
          return result['message'] as String;
        }
      } catch (_) {
        // JSON message available nahi hai
      }

      return 'Invalid driving preferences.';
    }

    if (response.statusCode == 401) {
      return 'Please log in again.';
    }

    if (response.statusCode == 404) {
      return 'User not found.';
    }

    return 'Unable to confirm the update. '
        'Check your saved preferences before retrying.';
  }

  // User ka selected mode database mein save karo
  Future<String?> changeMode(String mode) async {
    final response = await protectedApi.put('/api/Profile/mode', {
      'mode': mode,
    });

    // Mode successfully update ho gaya
    if (response.statusCode == 204) {
      return null;
    }

    if (response.statusCode == 400) {
      return 'Invalid mode.';
    }

    if (response.statusCode == 409) {
      return 'Finish your active journey before changing mode.';
    }

    if (response.statusCode == 401) {
      return 'Please log in again.';
    }

    if (response.statusCode == 404) {
      return 'User not found.';
    }

    return 'Unable to confirm mode change.';
  }

  // Database se user ka last selected mode retrieve karo
  Future<String?> getMode() async {
    final response = await protectedApi.get('/api/Profile/mode');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> && result.containsKey('mode')) {
        final mode = result['mode'];

        if (mode == null || mode == 'Driver' || mode == 'Rider') {
          return mode as String?;
        }
      }

      throw FormatException('Invalid mode response.');
    }

    throw Exception('Unable to retrieve saved mode.');
  }

  // Current journey ke actual preferences retrieve karo
  Future<List<Map<String, dynamic>>> getDriverJourneyPreferences() async {
    final response = await protectedApi.get(
      '/api/Profile/driver/journey-preferences',
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is! List) {
        throw const FormatException('Invalid journey preferences response.');
      }

      return List<Map<String, dynamic>>.from(result);
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load journey preferences.');
  }
}
