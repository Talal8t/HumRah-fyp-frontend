import 'package:fyp/services/humrah_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/models/ride_draft.dart';

// ===========================================
// PUBLISHED RIDE RESPONSE MODEL
// ===========================================

class PublishedRide {
  final String rideId;
  final String requestId;
  final DateTime publishedAt;
  final RideDraft draft;

  const PublishedRide({
    required this.rideId,
    required this.requestId,
    required this.publishedAt,
    required this.draft,
  });
}

// ===========================================
// REUSABLE PUBLISH CONTRACT
// ===========================================

abstract class RidePublishService {
  Future<PublishedRide> publishRide({
    required RideDraft draft,
    required String requestId,
  });
}

// ===========================================
// MOCK IMPLEMENTATION FOR UI TESTING
// ===========================================

class MockRidePublishService implements RidePublishService {
  // Same request par duplicate ride na banao.
  final Map<String, PublishedRide> _published = {};

  // Testing ke liye true karo:
  // first request fail hogi, retry succeed karega.
  bool failNextRequest;

  MockRidePublishService({this.failNextRequest = false});

  @override
  Future<PublishedRide> publishRide({
    required RideDraft draft,
    required String requestId,
  }) async {
    // Agar request pehle publish ho chuki hai
    // to existing result return karo.
    final existing = _published[requestId];

    if (existing != null) {
      return existing;
    }

    // Fake network delay, sirf demo ke liye.
    await Future.delayed(const Duration(milliseconds: 1200));

    // User ka complete data validate karo.
    if (draft.vehicleConfiguration == null) {
      throw Exception('Vehicle is missing');
    }

    if (draft.rideDetails == null || !draft.rideDetails!.isValid) {
      throw Exception('Ride details are invalid');
    }

    if (draft.selectedRoute.points.length < 2) {
      throw Exception('Road route is invalid');
    }

    // Mock API failure testing.
    if (failNextRequest) {
      failNextRequest = false;

      throw Exception('Simulated network error. Please retry.');
    }

    // Dummy ID actual database ID nahi hai.
    final ride = PublishedRide(
      rideId: 'DEMO-${DateTime.now().millisecondsSinceEpoch}',
      requestId: requestId,
      publishedAt: DateTime.now(),
      draft: draft,
    );

    _published[requestId] = ride;

    return ride;
  }
}

class IisRidePublishService implements RidePublishService {
  @override
  Future<PublishedRide> publishRide({
    required RideDraft draft,
    required String requestId,
  }) async {
    final configuration = draft.vehicleConfiguration;
    final details = draft.rideDetails;
    final routeId = draft.selectedRoute.id;
    if (configuration == null || details == null || routeId == null) {
      throw const ApiException(
        'Select a verified vehicle and preview the route again.',
      );
    }
    if (details.groupId != null || details.visibility.name != 'public') {
      throw const ApiException('The API currently supports public rides only.');
    }
    Map<String, dynamic> place(String name, LatLng point) => {
      'name': name,
      'point': {'latitude': point.latitude, 'longitude': point.longitude},
    };
    // Backend future departure mangta hai, is liye Leave Now ko thora waqt do.
    final departure =
        details.scheduledDeparture ??
        DateTime.now().add(const Duration(minutes: 1));
    final positions = configuration.vehicle.availableSeats;
    final data = await HumrahApi.instance.request(
      'POST',
      '/api/driver/rides',
      body: {
        'vehicleId': configuration.vehicle.id,
        'origin': place(draft.pickupText, draft.pickupPoint),
        'destination': place(draft.destinationText, draft.destinationPoint),
        'stopovers': [
          for (final stop in draft.stopovers) place(stop.name, stop.point),
        ],
        'selectedRouteId': routeId,
        'departureAt': departure.toUtc().toIso8601String(),
        'seatNumbers': [
          for (final seat in configuration.offeredSeats)
            positions.indexOf(seat) + 1,
        ],
        'journeyCost': details.journeyCostPkr,
        'luggageCapacity': configuration.luggage.name == 'none' ? 0 : 1,
      },
    ) as Map<String, dynamic>;
    return PublishedRide(
      rideId: (data['rideId'] as int).toString(),
      requestId: requestId,
      publishedAt: DateTime.now(),
      draft: draft,
    );
  }
}
