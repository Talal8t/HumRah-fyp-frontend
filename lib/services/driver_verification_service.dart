import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class DriverVerificationService {
  final ProtectedApiService protectedApi;

  DriverVerificationService({required this.protectedApi});

  // =====================================
  // GET VERIFICATION STATUS
  // =====================================

  Future<Map<String, dynamic>> getStatus() async {
    final response = await protectedApi.get('/api/driver-verification/status');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> &&
          result['driverVerified'] is bool &&
          result['canSubmit'] is bool) {
        return result;
      }

      throw FormatException('Invalid verification status.');
    }

    throw Exception('Unable to retrieve verification status.');
  }

  // =====================================
  // SUBMIT DRIVER VERIFICATION
  // =====================================

  Future<Map<String, dynamic>> submitVerification({
    required Map<String, String> fields,
    required Map<String, String> files,
  }) async {
    final response = await protectedApi.postMultipart(
      '/api/driver-verification/submit',
      fields: fields,
      files: files,
    );

    // Backend ne submission accept kar li
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> &&
          result['driverVerified'] is bool &&
          result['vehicleId'] is int) {
        return result;
      }

      throw FormatException('Invalid verification response.');
    }

    // Validation ya business conflict
    if (response.statusCode == 400 || response.statusCode == 409) {
      String message = 'Invalid verification details.';

      try {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic>) {
          if (result['message'] is String) {
            message = result['message'];
          } else if (result['errors'] is Map) {
            final errors = result['errors'] as Map;

            if (errors.isNotEmpty) {
              final first = errors.values.first;

              if (first is List && first.isNotEmpty) {
                message = first.first.toString();
              }
            }
          }
        }
      } catch (_) {
        // Default message use karo
      }

      throw StateError(message);
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    if (response.statusCode == 413) {
      throw StateError('Uploaded images are too large.');
    }

    throw Exception('Unable to confirm verification submission.');
  }
}
