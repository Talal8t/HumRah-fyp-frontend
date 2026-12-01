import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class ModeService {
  final ProtectedApiService protectedApi;

  ModeService({required this.protectedApi});

  // =====================================
  // GET CURRENT MODE
  // =====================================

  Future<String?> getMode() async {
    final response = await protectedApi.get('/api/Profile/mode');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> && result.containsKey('mode')) {
        final mode = result['mode'];

        if (mode == null) {
          return null;
        }

        if (mode == 'Rider' || mode == 'Driver') {
          return mode as String;
        }
      }

      throw StateError('Invalid mode response.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to retrieve current mode.');
  }

  // =====================================
  // UPDATE CURRENT MODE
  // =====================================

  Future<void> updateMode(String mode) async {
    if (mode != 'Rider' && mode != 'Driver') {
      throw StateError('Invalid mode.');
    }

    // Backend mein current mode update karo
    final response = await protectedApi.put('/api/Profile/mode', {
      'mode': mode,
    });

    // Mode successfully update ho gaya
    if (response.statusCode == 204) {
      return;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    String message = 'Unable to switch mode.';

    if (response.statusCode == 409) {
      message = 'Finish your active journey before changing mode.';
    }

    // Backend se actual error message lo
    try {
      final result = jsonDecode(response.body);

      if (result is Map && result['message'] is String) {
        message = result['message'];
      }
    } catch (_) {
      // Default error message use karo
    }

    throw StateError(message);
  }
}
