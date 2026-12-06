import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/routing_limits.dart';
import 'package:fyp/services/protected_api_service.dart';

class RoutingService {
  final ProtectedApiService protectedApi;

  RoutingService({required this.protectedApi});

  // =====================================
  // GET ACTUAL ROUTING LIMITS
  // =====================================

  Future<RoutingLimits> getLimits() async {
    final response = await protectedApi.get('/api/routing/limits');
    // Temporary debugging
    debugPrint('Routing limits status: ${response.statusCode}');
    debugPrint('Routing limits response: ${response.body}');
    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is! Map<String, dynamic>) {
        throw FormatException('Invalid routing limits.');
      }

      final limits = RoutingLimits.fromJson(result);

      // Invalid slider limits accept nahi karni
      if (!limits.maximumDriverDetourKm.isFinite ||
          !limits.defaultDriverDetourKm.isFinite ||
          limits.maximumDriverDetourKm < 0 ||
          limits.defaultDriverDetourKm < 0 ||
          limits.defaultDriverDetourKm > limits.maximumDriverDetourKm) {
        throw FormatException('Invalid driver detour limits.');
      }

      return limits;
    }

    if (response.statusCode == 401) {
      throw StateError('Please log in again.');
    }

    throw StateError('Unable to load routing limits.');
  }

  // =====================================
  // CONVERT COORDINATES TO JSON
  // =====================================

  Map<String, dynamic> _coordinateToJson(LatLng point) {
    return {'latitude': point.latitude, 'longitude': point.longitude};
  }

  // =====================================
  // CALCULATE ACTUAL OSRM ROUTES
  // =====================================

  Future<RouteResult> getRoutes({
    required LatLng pickup,

    required LatLng destination,

    List<LatLng> stopovers = const [],

    bool includeAlternatives = true,

    // Original selected route ka index
    int baselineRouteIndex = 0,
  }) async {
    if (stopovers.length > 5) {
      throw StateError('Maximum five stopovers are allowed.');
    }

    if (baselineRouteIndex < 0) {
      throw StateError('Invalid baseline route.');
    }

    final request = {
      'pickup': _coordinateToJson(pickup),

      'destination': _coordinateToJson(destination),

      'stopovers': stopovers.map((point) {
        return _coordinateToJson(point);
      }).toList(),

      // Original route index preserve karo
      'baselineRouteIndex': baselineRouteIndex,

      'includeAlternatives': includeAlternatives && stopovers.isEmpty,

      'includeSteps': false,
    };

    final response = await protectedApi.post(
      '/api/routing/routes',
      request,
      timeout: ProtectedApiService.routingTimeout,
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (result is! Map<String, dynamic>) {
        throw FormatException('Invalid routing response.');
      }

      final routeResult = RouteResult.fromJson(result);

      if (routeResult.routes.isEmpty) {
        throw StateError('No suitable route found.');
      }

      return routeResult;
    }

    // Backend ki actual validation message retrieve karo
    final body = utf8.decode(response.bodyBytes);

    switch (response.statusCode) {
      case 400:
        throw StateError(
          _readErrorMessage(body, 'Invalid route or stopover selection.'),
        );

      case 401:
        throw StateError('Please log in again.');

      case 403:
        throw StateError('Routing access denied.');

      case 409:
        throw StateError(
          _readErrorMessage(body, 'Route has changed. Preview it again.'),
        );

      case 422:
        throw StateError(
          _readErrorMessage(body, 'No suitable road route found.'),
        );

      case 502:
        throw StateError('Invalid routing engine response.');

      case 503:
        throw StateError('Routing engine is unavailable.');

      case 504:
        throw StateError('Routing request timed out.');

      default:
        throw StateError('Unable to calculate route.');
    }
  }

  // =====================================
  // READ BACKEND ERROR MESSAGE
  // =====================================

  String _readErrorMessage(String body, String fallback) {
    try {
      final result = jsonDecode(body);

      if (result is Map<String, dynamic> && result['message'] is String) {
        return result['message'];
      }
    } catch (_) {
      // Invalid response par default message use karo
    }

    return fallback;
  }
}
