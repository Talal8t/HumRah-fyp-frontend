import 'dart:convert';

import 'package:latlong2/latlong.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:fyp/models/road_route.dart';
import 'package:fyp/models/ride_draft.dart';
import 'package:fyp/models/ride_details_configuration.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:fyp/models/stopover.dart';
import 'package:flutter/foundation.dart';
import 'package:fyp/services/driver_ride_requests_service.dart';
import 'package:fyp/services/ride_publish_service.dart';

// Published rides aur unki booking state screen band hone par reset nahi hogi.
class DriverRideSession extends ChangeNotifier {
  static final DriverRideSession instance = DriverRideSession();
  final Map<String, PublishedRide> _rides = {};
  final Map<String, DriverRideRequestsService> _requests = {};

  List<PublishedRide> get rides => List.unmodifiable(_rides.values);
  List<Map<String, dynamic>> get historyData => rides.map((ride) {
    final service = requestsFor(ride.rideId);
    return <String, dynamic>{
      'RideShareId': ride.rideId,
      'Origin': ride.draft.pickupText,
      'Destination': ride.draft.destinationText,
      'DepartureTime':
          ride.draft.rideDetails?.scheduledDeparture ?? ride.publishedAt,
      'RouteDistanceKm': ride.draft.selectedRoute.distanceKm,
      'RideStatus': service.rideCompleted
          ? 'Completed'
          : service.rideCancelled
          ? 'Cancelled'
          : 'Published',
    };
  }).toList();

  bool get hasCurrentRide =>
      _requests.values.any((s) => !s.rideCompleted && !s.rideCancelled);

  DriverRideRequestsService register(PublishedRide ride) {
    final existing = _requests[ride.rideId];
    if (existing != null) return existing;
    final service = int.tryParse(ride.rideId) != null
        ? IisDriverRideRequestsService(ride)
        : MockDriverRideRequestsService(publishedRide: ride);
    _rides[ride.rideId] = ride;
    _requests[ride.rideId] = service;
    service.addListener(notifyListeners);
    notifyListeners();
    return service;
  }

  DriverRideRequestsService requestsFor(String rideId) => _requests[rideId]!;

  Future<void> loadHistory() async {
    final api = HumrahApi.instance;
    final token = api.token;
    final data = await api.request('GET', '/api/driver/ride-history') as List;
    if (token != api.token) return;
    for (final row in data.cast<Map<String, dynamic>>()) {
      final id = row['rideShareId'].toString();
      final ride = _rides[id] ?? _readRide(row);
      if (ride == null) continue;
      final service = register(ride);
      if (service is IisDriverRideRequestsService) {
        service.restoreJourney(
          row['rideStatus'] as String?,
          _utc(row['startedAt']),
          _utc(row['completedAt']),
        );
      }
    }
    notifyListeners();
  }

  DateTime? _utc(Object? value) => value is String
      ? DateTime.tryParse(value.endsWith('Z') ? value : '${value}Z')?.toLocal()
      : null;

  LatLng? _point(Map row, String prefix) {
    final lat = row['${prefix}Latitude'] as num?;
    final lon = row['${prefix}Longitude'] as num?;
    return lat == null || lon == null
        ? null
        : LatLng(lat.toDouble(), lon.toDouble());
  }

  PublishedRide? _readRide(Map row) {
    final origin = _point(row, 'origin');
    final destination = _point(row, 'destination');
    final departure = _utc(row['departureTime']);
    if (origin == null || destination == null || departure == null) return null;
    final points = <LatLng>[];
    final geometry = row['routeGeometryJson'];
    if (geometry is String) {
      try {
        final decoded = jsonDecode(geometry) as Map;
        for (final pair
            in (decoded['coordinates'] as List? ?? []).whereType<List>()) {
          if (pair.length >= 2 && pair[0] is num && pair[1] is num) {
            points.add(
              LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble()),
            );
          }
        }
      } on FormatException {
        // Saved geometry missing ho to map ke liye fake route mat banao.
      }
    }

    VehicleConfiguration? configuration;
    final vehicleId = row['vehicleId'] as int?;
    final capacity = row['passengerCapacity'] as int?;
    if (vehicleId != null && capacity != null && capacity > 0) {
      final vehicle = VehicleOption(
        id: vehicleId,
        name: row['vehicleName'] as String? ?? '',
        registrationNumber: row['registrationNumber'] as String? ?? '',
        year: row['modelYear'] as int? ?? 0,
        passengerCapacity: capacity,
      );
      final available = vehicle.availableSeats;
      final seats = {
        for (final number in (row['seatNumbers'] as List).whereType<int>())
          if (number > 0 && number <= available.length) available[number - 1],
      };
      if (seats.isNotEmpty) {
        configuration = VehicleConfiguration(
          vehicle: vehicle,
          offeredSeats: seats,
          luggage: (row['luggageCapacity'] as int? ?? 0) == 0
              ? LuggageAllowance.none
              : LuggageAllowance.small,
        );
      }
    }

    final stops = <Stopover>[];
    for (final stop in (row['stops'] as List).whereType<Map>()) {
      final lat = stop['latitude'] as num?;
      final lon = stop['longitude'] as num?;
      if (lat != null && lon != null) {
        stops.add(
          Stopover(
            name: stop['locationName'] as String? ?? '',
            point: LatLng(lat.toDouble(), lon.toDouble()),
          ),
        );
      }
    }
    final id = row['rideShareId'].toString();
    return PublishedRide(
      rideId: id,
      requestId: id,
      publishedAt: _utc(row['createdAt']) ?? departure,
      draft: RideDraft(
        pickupText: row['origin'] as String? ?? '',
        destinationText: row['destination'] as String? ?? '',
        pickupPoint: origin,
        destinationPoint: destination,
        stopovers: stops,
        selectedRoute: RoadRoute(
          points: points,
          distanceKm: (row['routeDistanceKm'] as num?)?.toDouble() ?? 0,
          durationMinutes: 0,
        ),
        vehicleConfiguration: configuration,
        rideDetails: RideDetailsConfiguration(
          departureMode: DepartureMode.scheduleLater,
          scheduledDeparture: departure,
          journeyCostPkr: (row['journeyCost'] as num?)?.toDouble() ?? 0,
          visibility: RideVisibility.public,
          conversation: ConversationPreference.noPreference,
          noSmoking: false,
          riderNote: '',
        ),
      ),
    );
  }

  void clear() {
    for (final service in _requests.values) {
      service.removeListener(notifyListeners);
      service.dispose();
    }
    _requests.clear();
    _rides.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final service in _requests.values) {
      service.removeListener(notifyListeners);
      service.dispose();
    }
    super.dispose();
  }
}
