import 'package:latlong2/latlong.dart';

import 'package:fyp/models/route_result.dart';

import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_tracking_service.dart';
import 'package:fyp/services/ride_navigation_service.dart';

class JourneyMapDataService {
  final ProtectedApiService protectedApi;

  JourneyMapDataService({required this.protectedApi});

  // Existing backend services reuse karni hain.
  late final trackingService = RideTrackingService(protectedApi: protectedApi);

  late final navigationService = RideNavigationService(
    protectedApi: protectedApi,
  );

  // =====================================
  // MAP DATA
  // =====================================

  Map<String, dynamic>? trackingData;

  Map<String, dynamic>? navigationData;

  DateTime? trackingServerTime;

  DateTime? navigationServerTime;

  // Device clock ki bajaye elapsed time use karo.
  final trackingClock = Stopwatch();

  final navigationClock = Stopwatch();

  // =====================================
  // PARSE UTC DATE
  // =====================================

  DateTime? parseDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) return null;

    if (date.isUtc) return date;

    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  // =====================================
  // VALIDATE COORDINATES
  // =====================================

  LatLng? readPoint(dynamic latitude, dynamic longitude) {
    if (latitude is! num || longitude is! num) {
      return null;
    }

    if (!latitude.isFinite || !longitude.isFinite) {
      return null;
    }

    if (latitude.abs() > 90 || longitude.abs() > 180) {
      return null;
    }

    return LatLng(latitude.toDouble(), longitude.toDouble());
  }

  // =====================================
  // LOAD PARTICIPANT LOCATIONS
  // =====================================

  Future<void> loadTracking(int rideId) async {
    try {
      final result = await trackingService.getTracking(rideId);

      if (result['rideShareId'] != rideId) {
        throw StateError('Invalid tracking response.');
      }

      final time = parseDate(result['serverTime']);

      if (time == null || result['riders'] is! List) {
        throw StateError('Invalid tracking information.');
      }

      trackingData = result;

      trackingServerTime = time;

      trackingClock
        ..reset()
        ..start();
    } catch (_) {
      // Failed response par purani location ko live na dikhana.
      clearTracking();

      rethrow;
    }
  }

  // =====================================
  // CHECK GPS FRESHNESS
  // =====================================

  bool isFresh(Map<String, dynamic> participant) {
    if (trackingServerTime == null) {
      return false;
    }

    // Location sharing ki permission check karo.
    if (participant['locationSharingEnabled'] != true ||
        participant['isLocationStale'] != false) {
      return false;
    }

    final point = readPoint(participant['latitude'], participant['longitude']);

    final capturedAt = parseDate(participant['capturedAt']);

    if (point == null || capturedAt == null) {
      return false;
    }

    final currentServerTime = trackingServerTime!.add(trackingClock.elapsed);

    final age = currentServerTime.difference(capturedAt);

    // Sirf fresh GPS sample display karna hai.
    return age >= const Duration(seconds: -5) &&
        age < const Duration(seconds: 30);
  }

  // =====================================
  // ACTUAL DRIVER LOCATION
  // =====================================

  LatLng? get driverLocation {
    if (!isActiveRide) return null;

    final driver = trackingData?['driver'];

    if (driver is! Map<String, dynamic>) {
      return null;
    }

    if (!isFresh(driver)) return null;

    return readPoint(driver['latitude'], driver['longitude']);
  }

  // =====================================
  // ACTUAL PASSENGER LOCATIONS
  // =====================================

  Map<int, LatLng> get passengerLocations {
    final locations = <int, LatLng>{};

    if (!isActiveRide) return locations;

    final riders = trackingData?['riders'];

    if (riders is! List) return locations;

    for (final rider in riders) {
      if (rider is! Map<String, dynamic>) {
        continue;
      }

      final bookingId = rider['bookingId'];

      if (bookingId is! int || bookingId <= 0) {
        continue;
      }

      if (!isFresh(rider)) continue;

      final point = readPoint(rider['latitude'], rider['longitude']);

      if (point != null) {
        locations[bookingId] = point;
      }
    }

    return locations;
  }

  // =====================================
  // RIDER KI APNI LOCATION
  // =====================================

  LatLng? riderLocation(int bookingId) {
    return passengerLocations[bookingId];
  }

  // =====================================
  // RIDE STATUS
  // =====================================

  bool get isActiveRide {
    final status = trackingData?['rideStatus'];

    return status == 'Scheduled' || status == 'InProgress';
  }

  // =====================================
  // DRIVER NAVIGATION
  // =====================================

  Future<void> loadDriverNavigation(int rideId) async {
    try {
      // Pehle existing navigation state read karo.
      var result = await navigationService.getNavigation(rideId);

      if (result['rideShareId'] != rideId) {
        throw StateError('Invalid navigation response.');
      }

      // Fresh GPS available ho tabhi backend route
      // processing execute karni hai.
      if (result['hasFreshDriverLocation'] == true) {
        result = await navigationService.processNavigation(rideId);
      }

      if (result['rideShareId'] != rideId) {
        throw StateError('Invalid navigation response.');
      }

      final time = parseDate(result['serverTime']);

      if (time == null) {
        throw StateError('Invalid navigation time.');
      }

      navigationData = result;

      navigationServerTime = time;

      navigationClock
        ..reset()
        ..start();
    } catch (_) {
      clearNavigation();

      rethrow;
    }
  }

  // =====================================
  // VALID NAVIGATION STATE
  // =====================================

  bool get hasUsableNavigation {
    final data = navigationData;

    if (data == null || navigationServerTime == null) {
      return false;
    }

    if (data['hasFreshDriverLocation'] != true ||
        data['isRouteUsable'] != true ||
        data['isReroutingRequired'] != false) {
      return false;
    }

    // Navigation ki processed GPS sample fresh honi chahiye.
    final processedAt = parseDate(data['processedGpsAt']);

    if (processedAt == null) return false;

    final now = navigationServerTime!.add(navigationClock.elapsed);

    final age = now.difference(processedAt);

    return age >= const Duration(seconds: -5) &&
        age < const Duration(seconds: 30);
  }

  // =====================================
  // ACTUAL ROUTE COORDINATES
  // =====================================

  List<LatLng> get routePoints {
    if (!hasUsableNavigation) return [];

    final route = navigationData?['route'];

    if (route is! Map) return [];

    final geometry = route['geometry'];

    if (geometry is! Map || geometry['type'] != 'LineString') {
      return [];
    }

    final coordinates = geometry['coordinates'];

    if (coordinates is! List || coordinates.length < 2) {
      return [];
    }

    final points = <LatLng>[];

    for (final pair in coordinates) {
      if (pair is! List || pair.length < 2) {
        return [];
      }

      // GeoJSON: longitude pehle, latitude baad mein.
      // Flutter: latitude pehle, longitude baad mein.
      final point = readPoint(pair[1], pair[0]);

      if (point == null) return [];

      points.add(point);
    }

    return points;
  }

  // =====================================
  // EXISTING ROUTE MODEL
  // =====================================

  RouteOption? get routeOption {
    if (routePoints.length < 2) return null;

    final route = navigationData?['route'];

    if (route is! Map) return null;

    try {
      return RouteOption.fromJson(Map<String, dynamic>.from(route));
    } catch (_) {
      return null;
    }
  }

  // =====================================
  // NAVIGATION INSTRUCTION
  // =====================================

  String? get instruction {
    if (!hasUsableNavigation) return null;

    final guidance = navigationData?['guidance'];

    if (guidance is! Map) return null;

    final text = guidance['instruction'];

    if (text is! String || text.trim().isEmpty) {
      return null;
    }

    return text;
  }

  // =====================================
  // NEXT MANEUVER DISTANCE
  // =====================================

  double? get nextManeuverMeters {
    if (!hasUsableNavigation) return null;

    final guidance = navigationData?['guidance'];

    if (guidance is! Map) return null;

    final value = guidance['distanceToManeuverMeters'];

    if (value is! num || !value.isFinite || value < 0) {
      return null;
    }

    return value.toDouble();
  }

  // =====================================
  // REMAINING DISTANCE
  // =====================================

  double? get remainingDistanceKm {
    if (!hasUsableNavigation) return null;

    final value = navigationData?['remainingDistanceMeters'];

    if (value is! num || !value.isFinite || value < 0) {
      return null;
    }

    return value.toDouble() / 1000;
  }

  // =====================================
  // REMAINING DRIVING TIME
  // =====================================

  int? get remainingMinutes {
    if (!hasUsableNavigation) return null;

    final guidance = navigationData?['guidance'];

    if (guidance is! Map) return null;

    final value = guidance['remainingDrivingSeconds'];

    if (value is! num || !value.isFinite || value < 0) {
      return null;
    }

    return (value / 60).ceil();
  }

  // =====================================
  // CLEAR TRACKING
  // =====================================

  void clearTracking() {
    trackingData = null;

    trackingServerTime = null;

    trackingClock
      ..stop()
      ..reset();
  }

  // =====================================
  // CLEAR NAVIGATION
  // =====================================

  void clearNavigation() {
    navigationData = null;

    navigationServerTime = null;

    navigationClock
      ..stop()
      ..reset();
  }

  // =====================================
  // CLEAR ALL JOURNEY MAP DATA
  // =====================================

  void clear() {
    clearTracking();

    clearNavigation();
  }

  void dispose() {
    clear();
  }
}
