import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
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
    final response = await protectedApi.post(
      '/api/driver/rides',
      rideData,
      timeout: ProtectedApiService.routingTimeout,
    );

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
        readErrorMessage(utf8.decode(response.bodyBytes)),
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
      final result = jsonDecode(utf8.decode(response.bodyBytes));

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

  // =====================================
  // GET DETAILED JOURNEY COST ESTIMATE
  // =====================================

  Future<Map<String, dynamic>> estimateJourneyCostDetails(
    double distanceKm,
  ) async {
    // Backend ki distance precision follow karo.
    if (!distanceKm.isFinite || distanceKm <= 0) {
      throw StateError('Invalid route distance.');
    }

    final distanceText = distanceKm.toStringAsFixed(3);
    final requestedDistance = double.parse(distanceText);

    if (requestedDistance <= 0) {
      throw StateError('Invalid route distance.');
    }

    // Existing GET endpoint se complete breakdown retrieve karo.
    final response = await protectedApi.get(
      '/api/driver/rides/estimate?distanceKm=$distanceText',
    );
    // API ka actual status aur response check karna
    debugPrint('Cost API Status: ${response.statusCode}');
    debugPrint('Cost API Response: ${utf8.decode(response.bodyBytes)}');
    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is! Map<String, dynamic>) {
        throw StateError('Invalid cost response.');
      }

      // Backend ki numeric values valid honi chahiye.
      final fields = [
        'distanceKm',
        'journeyCost',
        'fuelPricePerLiter',
        'fuelEfficiencyKmPerLiter',
        'estimatedFuelLiters',
      ];

      for (final field in fields) {
        final value = result[field];

        if (value is! num || !value.isFinite || value < 0) {
          throw StateError('Invalid journey cost breakdown.');
        }
      }

      // Correct route distance aur configured fuel values verify karo.
      if ((result['distanceKm'] as num).toDouble() != requestedDistance ||
          result['currency'] != 'PKR' ||
          (result['fuelPricePerLiter'] as num) <= 0 ||
          (result['fuelEfficiencyKmPerLiter'] as num) <= 0 ||
          (result['estimatedFuelLiters'] as num) <= 0) {
        throw StateError('Invalid journey cost breakdown.');
      }

      return result;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError(
      readErrorMessage(
        utf8.decode(response.bodyBytes),
        fallback: 'Unable to estimate journey cost.',
      ),
    );
  }

  // Logged-in driver ki tamam published rides
  Future<List<Map<String, dynamic>>> getMyRides() async {
    final response = await protectedApi.get('/api/driver/rides');

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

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
      final result = jsonDecode(utf8.decode(response.bodyBytes));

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

  // =====================================
  // DRIVER JOURNEY FINANCIAL SUMMARY
  // =====================================

  Future<Map<String, dynamic>> getFinancialSummary(
    int rideId, {
    required Map<String, dynamic> rideState,
  }) async {
    // Temporary debug-only diagnostic: private values print nahi karni.
    void diagnose(String code) {
      if (kDebugMode) debugPrint('HUMRAH_FINANCE: $code');
    }

    diagnose('START');
    final version = rideState['rowVersion'];
    final status = rideState['rideStatus'];

    // Financial response ko isi ride snapshot se compare karna.
    if (rideId <= 0 ||
        rideState['rideShareId'] != rideId ||
        version is! String ||
        version.isEmpty ||
        status is! String ||
        status.isEmpty) {
      diagnose('INVALID_LIFECYCLE_SNAPSHOT');
      throw StateError('Invalid ride state.');
    }

    final response = await protectedApi.get(
      '/api/driver/rides/$rideId/finances',
    );

    diagnose('HTTP_${response.statusCode}');
    if (response.statusCode != 200) {
      throw StateError(
        readErrorMessage(
          utf8.decode(response.bodyBytes),
          fallback: 'Unable to load journey finances.',
        ),
      );
    }

    final result = jsonDecode(utf8.decode(response.bodyBytes));

    if (result is! Map<String, dynamic> ||
        result['rideShareId'] != rideId ||
        result['rideStatus'] != status ||
        result['rowVersion'] != version ||
        result['currency'] != 'PKR' ||
        result['contributionsComplete'] is! bool ||
        result['isFinalized'] is! bool ||
        result['calculationState'] is! String ||
        result['passengers'] is! List) {
      // Sirf failed field ka naam print karo; actual value nahi.
      if (result is! Map<String, dynamic>) {
        diagnose('INVALID_JSON_OBJECT');
      } else {
        if (result['rideShareId'] != rideId) diagnose('RIDE_ID_MISMATCH');
        if (result['rideStatus'] != status) diagnose('STATUS_MISMATCH');
        if (result['rowVersion'] != version) diagnose('ROW_VERSION_MISMATCH');
        if (result['currency'] != 'PKR') diagnose('CURRENCY_INVALID');
        if (result['contributionsComplete'] is! bool) {
          diagnose('CONTRIBUTIONS_COMPLETE_INVALID');
        }
        if (result['isFinalized'] is! bool) diagnose('IS_FINALIZED_INVALID');
        if (result['calculationState'] is! String) {
          diagnose('CALCULATION_STATE_INVALID');
        }
        if (result['passengers'] is! List) diagnose('PASSENGERS_INVALID');
      }
      throw StateError('Journey finances are being updated.');
    }

    // Null ka matlab unavailable hai, zero nahi.
    for (final field in [
      'baseJourneyCost',
      'additionalJourneyCost',
      'totalJourneyCost',
      'passengerContributionTotal',
      'baseCostBalance',
      'contributionCoveragePercentage',
      'driverContribution',
      'netSavings',
      'savingsPercentage',
    ]) {
      final value = result[field];
      if (value != null && (value is! num || !value.isFinite)) {
        diagnose('INVALID_AMOUNT_$field');
        throw StateError('Invalid financial amount.');
      }
    }

    final ids = <int>{};
    for (final passenger in result['passengers'] as List) {
      if (passenger is! Map<String, dynamic> ||
          passenger['bookingId'] is! int ||
          passenger['bookingId'] <= 0 ||
          passenger['bookingStatus'] is! String ||
          passenger['isIncluded'] is! bool ||
          !ids.add(passenger['bookingId'] as int)) {
        diagnose('INVALID_PASSENGER_RECORD');
        throw StateError('Invalid passenger contribution.');
      }
      final amount = passenger['payableAmount'];
      if (amount != null &&
          (amount is! num || !amount.isFinite || amount < 0)) {
        diagnose('INVALID_PAYABLE_AMOUNT');
        throw StateError('Invalid passenger contribution.');
      }
    }

    diagnose(
      result['contributionsComplete'] == true
          ? 'VALID_COMPLETE'
          : 'VALID_PENDING',
    );
    return result;
  }

  // Existing published ride cancel karna
  Future<void> cancelRide(int rideId, String rowVersion) async {
    final response = await protectedApi.patch(
      '/api/driver/rides/$rideId/cancel',
      {'rowVersion': rowVersion},
    );

    // Debugging ke liye actual backend response
    print('Cancel Ride Status: ${response.statusCode}');
    print('Cancel Ride Response: ${utf8.decode(response.bodyBytes)}');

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
      readErrorMessage(
        utf8.decode(response.bodyBytes),
        fallback: 'Unable to cancel ride.',
      ),
    );
  }
}
