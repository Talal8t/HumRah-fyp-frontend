import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

class RiderTripPlanService {
  final ProtectedApiService protectedApi;

  RiderTripPlanService({required this.protectedApi});

  // Rider ki trip plan database mein create karo
  Future<Map<String, dynamic>> createTripPlan(Map<String, dynamic> data) async {
    final response = await protectedApi.post('/api/rider/trip-plans', data);

    // Successful trip creation
    if (response.statusCode == 201) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic>) {
        final id = result['tripPlanId'];

        if (id is int && id > 0) {
          return result;
        }
      }

      throw Exception('Trip creation could not be confirmed.');
    }

    // Confirmed request rejection
    if ([400, 401, 403, 404, 409, 422].contains(response.statusCode)) {
      String message = 'Unable to create trip plan.';

      if (response.statusCode == 401) {
        message = 'Please log in again.';
      }

      try {
        final result = jsonDecode(response.body);

        if (result is Map && result['message'] is String) {
          message = result['message'];
        } else if (result is Map && result['title'] is String) {
          message = result['title'];
        }
      } catch (_) {
        // Default error message use karo
      }

      throw StateError(message);
    }

    // Unknown result par automatic POST retry nahi karni
    throw Exception('Trip creation could not be confirmed.');
  }

  // Backend se configured location flexibility limits lo
  Future<Map<String, dynamic>> getRoutingLimits() async {
    final response = await protectedApi.get('/api/routing/limits');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic>) {
        return result;
      }
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load routing limits.');
  }
  // =====================================
  // GET SAVED RIDER PREFERENCES
  // =====================================

  Future<List<Map<String, dynamic>>> getRiderPreferences() async {
    final response = await protectedApi.get('/api/Profile/rider/preferences');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is List) {
        return List<Map<String, dynamic>>.from(result);
      }

      throw StateError('Invalid preferences response.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load rider preferences.');
  }
  // =====================================
  // GET SMOKING PREFERENCE ID
  // =====================================

  Future<int> getSmokingPreferenceId() async {
    final response = await protectedApi.get(
      '/api/rider/trip-plans/smoking-preference',
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic>) {
        final id = result['preferenceId'];

        if (id is int && id > 0) {
          return id;
        }
      }
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load journey smoking preference.');
  }

  Future<List<Map<String, dynamic>>> getMyTripPlans() async {
    final response = await protectedApi.get('/api/rider/trip-plans');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is List) {
        return List<Map<String, dynamic>>.from(result);
      }
    }

    throw StateError('Unable to load trip plans.');
  }

  Future<void> saveRiderPreferences(
    List<Map<String, dynamic>> preferences,
  ) async {
    final response = await protectedApi.put('/api/Profile/rider/preferences', {
      'preferences': preferences,
    });

    if (response.statusCode == 204) {
      return;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to save rider preferences.');
  }
}
