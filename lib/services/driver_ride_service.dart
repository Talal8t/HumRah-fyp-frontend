import 'dart:convert';

import 'package:fyp/services/protected_api_service.dart';

// Backend ki confirmed rejection
class RidePublishException implements Exception {
  final int statusCode;

  final String message;

  RidePublishException(this.statusCode, this.message);
}

class DriverRideService {
  final ProtectedApiService protectedApi;

  DriverRideService({required this.protectedApi});

  // =====================================
  // PUBLISH NEW RIDE
  // =====================================

  Future<Map<String, dynamic>> publishRide(
    Map<String, dynamic> rideData,
  ) async {
    // Backend ko complete journey data bhejo
    final response = await protectedApi.post('/api/driver/rides', rideData);

    // Ride successfully database mein create hui
    if (response.statusCode == 201) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is! Map<String, dynamic> ||
          result['rideShareId'] is! int ||
          result['rideShareId'] <= 0) {
        throw const FormatException('Invalid published ride response.');
      }

      return result;
    }

    // Backend ne request reject kar di
    if ([400, 401, 403, 404, 409, 422].contains(response.statusCode)) {
      throw RidePublishException(
        response.statusCode,
        readErrorMessage(response.body),
      );
    }

    // Unknown outcome mein automatically retry nahi karna
    throw Exception('Unable to confirm ride publication.');
  }

  // =====================================
  // READ BACKEND ERROR
  // =====================================

  String readErrorMessage(
    String body, {
    String fallback = 'Unable to publish ride. Please check your details.',
  }) {
    try {
      final result = jsonDecode(body);

      if (result is Map<String, dynamic>) {
        // Backend business validation message
        if (result['message'] is String) {
          return result['message'];
        }

        // ASP.NET Core validation errors
        final errors = result['errors'];

        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;

          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
        }

        if (result['detail'] is String) {
          return result['detail'];
        }

        if (result['title'] is String) {
          return result['title'];
        }
      }
    } catch (_) {
      // Invalid JSON response
    }

    return fallback;
  }

  // Backend se journey ki estimated cost retrieve karo
  Future<double> estimateJourneyCost(double distanceKm) async {
    // Valid route distance required hai
    if (!distanceKm.isFinite || distanceKm <= 0) {
      throw StateError('Invalid route distance.');
    }

    // Backend ko selected route ki distance bhejo
    final response = await protectedApi.get(
      '/api/driver/rides/estimate'
      '?distanceKm=${distanceKm.toStringAsFixed(3)}',
    );

    // Cost successfully calculate hui
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> && result['journeyCost'] is num) {
        final cost = (result['journeyCost'] as num).toDouble();

        if (cost.isFinite && cost >= 0) {
          return cost;
        }
      }

      throw StateError('Invalid cost response.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to estimate journey cost.');
  }

  // Logged-in driver ki tamam published rides
  Future<List<Map<String, dynamic>>> getMyRides() async {
    final response = await protectedApi.get('/api/driver/rides');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is! List) {
        throw StateError('Invalid rides response.');
      }

      return List<Map<String, dynamic>>.from(result);
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load your rides.');
  }

  // Specific ride ki complete information
  Future<Map<String, dynamic>> getRideById(int rideId) async {
    final response = await protectedApi.get('/api/driver/rides/$rideId');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic>) {
        return result;
      }

      throw StateError('Invalid ride response.');
    }

    if (response.statusCode == 404) {
      throw StateError('Ride not found.');
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load ride details.');
  }

  // Existing published ride cancel karna
  Future<void> cancelRide(int rideId, String rowVersion) async {
    final response = await protectedApi.patch(
      '/api/driver/rides/$rideId/cancel',
      {'rowVersion': rowVersion},
    );

    // Debugging ke liye actual backend response
    print('Cancel Ride Status: ${response.statusCode}');
    print('Cancel Ride Response: ${response.body}');

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    if (response.statusCode == 404) {
      throw StateError('Ride not found.');
    }

    if (response.statusCode == 409) {
      throw StateError('Ride state has changed. Review the latest details.');
    }

    throw StateError(
      readErrorMessage(response.body, fallback: 'Unable to cancel ride.'),
    );
  }
}
