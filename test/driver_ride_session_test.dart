import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/models/ride_draft.dart';
import 'package:fyp/models/road_route.dart';
import 'package:fyp/models/ride_details_configuration.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/services/driver_ride_session.dart';
import 'package:fyp/services/ride_publish_service.dart';
import 'package:fyp/services/routing_service.dart';
import 'package:latlong2/latlong.dart';

PublishedRide samplePublishedRide() => PublishedRide(
  rideId: 'DEMO-RIDE-1',
  requestId: 'DEMO-PUBLISH-1',
  publishedAt: DateTime(2030, 1, 15, 8),
  draft: RideDraft(
    pickupText: 'Saddar',
    destinationText: 'Blue Area',
    pickupPoint: const LatLng(33.5973, 73.0479),
    destinationPoint: const LatLng(33.718, 73.069),
    stopovers: [],
    selectedRoute: const RoadRoute(
      points: [LatLng(33.5973, 73.0479), LatLng(33.718, 73.069)],
      distanceKm: 18.5,
      durationMinutes: 35,
      isSample: true,
    ),
    vehicleConfiguration: VehicleConfiguration(
      vehicle: const VehicleOption(
        id: 1,
        name: 'Toyota Corolla',
        registrationNumber: 'ABC-123',
        year: 2020,
        passengerCapacity: 4,
      ),
      offeredSeats: {SeatPosition.frontPassenger, SeatPosition.rearLeft},
      luggage: LuggageAllowance.small,
    ),
    rideDetails: const RideDetailsConfiguration(
      departureMode: DepartureMode.leaveNow,
      journeyCostPkr: 1050,
      visibility: RideVisibility.public,
      conversation: ConversationPreference.noPreference,
      noSmoking: true,
      riderNote: 'Sample ride',
    ),
  ),
);

void main() {
  late DriverRideSession session;
  setUp(() => session = DriverRideSession());
  tearDown(() => session.dispose());
  test(
    'reopening a published ride retains the same request and seat state',
    () async {
      final ride = samplePublishedRide();
      final service = session.register(ride);
      final id = service.pendingRequests.first.id;
      await service.accept(id);
      expect(service.acceptedSeats, 1);
      expect(session.register(ride), same(service));
      expect(session.rides.length, 1);
      expect(session.requestsFor(ride.rideId).acceptedSeats, 1);
    },
  );
  test(
    'driver cancellation releases allocated seats and blocks stale acceptance',
    () async {
      final service = session.register(samplePublishedRide());
      final id = service.pendingRequests.first.id;
      await service.accept(id);
      await service.cancelRide();
      expect(service.rideCancelled, isTrue);
      expect(service.acceptedSeats, 0);
      expect(session.hasCurrentRide, isFalse);
      expect(
        session.historyData.single['RideStatus'],
        service.rideCompleted ? 'Completed' : 'Cancelled',
      );
      await expectLater(service.accept(id), throwsStateError);
      await expectLater(service.completeRide(), throwsStateError);
    },
  );
  test(
    'boarding records journey start and completion is preserved in session',
    () async {
      final ride = samplePublishedRide();
      final service = session.register(ride);
      final id = service.pendingRequests.first.id;
      await service.accept(id);
      service.recordArrival(id, DateTime.now());
      await service.boardRider(id);
      expect(service.rideStartedAt, isNotNull);
      await expectLater(service.cancelRide(), throwsStateError);
      await expectLater(service.completeRide(), throwsStateError);
      service.recordDropOffArrival(id, DateTime.now());
      await service.confirmDropOff(id);
      expect(
        service.requests.firstWhere((r) => r.id == id).status,
        DriverRequestStatus.droppedOff,
      );
      await service.completeRide();
      expect(service.rideCompleted, isTrue);
      expect(service.rideCompletedAt, isNotNull);
      expect(session.register(ride).rideCompleted, isTrue);
      expect(session.hasCurrentRide, isFalse);
    },
  );
  test(
    'sample routing preserves reordered stops and exposes sample metrics',
    () async {
      final routing = RoutingService(sampleRoutes: true);
      addTearDown(routing.dispose);
      const origin = LatLng(33.5973, 73.0479);
      const destination = LatLng(33.718, 73.069);
      const stops = [LatLng(33.6506, 73.0843), LatLng(33.6751, 73.0515)];
      final first = await routing.getRoutes(
        pickup: origin,
        destination: destination,
        stopovers: stops,
      );
      final reordered = await routing.getRoutes(
        pickup: origin,
        destination: destination,
        stopovers: stops.reversed.toList(),
      );
      expect(first.length, 2);
      expect(first.first.isSample, isTrue);
      expect(first.first.points, [origin, ...stops, destination]);
      expect(reordered.first.points, [origin, ...stops.reversed, destination]);
      expect(first.first.distanceKm, 18.5);
      expect(first.first.durationMinutes, 35);
      final removed = await routing.getRoutes(
        pickup: origin,
        destination: destination,
        stopovers: [stops.first],
        alternatives: false,
      );
      expect(removed.single.points.length, 3);
    },
  );
}
