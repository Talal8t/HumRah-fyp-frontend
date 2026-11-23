import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:fyp/services/rider_ride_service.dart';

void main() {
  final now = DateTime(2030, 1, 15, 8);
  late MockRiderRideService service;
  RiderSearch search({
    Set<SeatPosition>? seats,
    int pickup = 0,
    int destination = 3,
    DateTime? departure,
    bool automaticSeat = false,
  }) => RiderSearch(
    pickup: MockRiderRideService.locations[pickup],
    destination: MockRiderRideService.locations[destination],
    seats: seats ?? {SeatPosition.rearLeft},
    departure: departure,
    automaticSeat: automaticSeat,
  );
  setUp(
    () =>
        service = MockRiderRideService(delay: Duration.zero, clock: () => now),
  );
  tearDown(() => service.dispose());

  test(
    'skipping seat selection assigns a seat offered by each driver',
    () async {
      final offers = await service.search(
        search(seats: {}, automaticSeat: true),
      );
      expect(offers, hasLength(3));
      for (final offer in offers) {
        expect(offer.availableSeats, contains(offer.search.seats.single));
      }
      final booking = await service.request(offers.last);
      expect(booking.offer.search.seats.single, SeatPosition.frontPassenger);
    },
  );

  test('rejects missing seats, same locations and past departure', () async {
    expect(() => service.search(search(seats: {})), throwsArgumentError);
    expect(() => service.search(search(destination: 0)), throwsArgumentError);
    expect(
      () => service.search(
        search(departure: now.subtract(const Duration(minutes: 1))),
      ),
      throwsArgumentError,
    );
  });
  test(
    'matches sample corridor and filters unavailable seat combinations',
    () async {
      expect((await service.search(search())).length, 2);
      expect(await service.search(search(pickup: 3, destination: 0)), isEmpty);
      expect(
        await service.search(
          search(seats: {SeatPosition.frontPassenger, SeatPosition.rearRight}),
        ),
        isEmpty,
      );
    },
  );
  test('search failure can be retried', () async {
    service.failNextSearch = true;
    await expectLater(service.search(search()), throwsStateError);
    expect(await service.search(search()), isNotEmpty);
  });
  test(
    'pending request does not create a booking; repeated request is idempotent',
    () async {
      final offer = (await service.search(search())).first;
      final request = await service.request(offer);
      expect(request.stage, RiderBookingStage.pending);
      expect(request.bookingId, isNull);
      expect(await service.request(offer), same(request));
      expect(service.bookings.length, 1);
      expect(service.hasCurrentBooking, isTrue);
    },
  );
  test('simultaneous request submissions cannot create duplicates', () async {
    final offer = (await service.search(search())).first;
    final first = service.request(offer);
    await expectLater(service.request(offer), throwsStateError);
    await first;
    expect(service.bookings.length, 1);
  });
  test('request failure permits a successful retry', () async {
    final offer = (await service.search(search())).first;
    service.failNextRequest = true;
    await expectLater(service.request(offer), throwsStateError);
    expect(service.bookings, isEmpty);
    expect((await service.request(offer)).stage, RiderBookingStage.pending);
  });
  test(
    'acceptance creates booking and full sample journey ends in history',
    () async {
      final booking = await service.request(
        (await service.search(search())).first,
      );
      service.simulateDriverResponse(booking, RiderBookingStage.waiting);
      expect(booking.bookingId, startsWith('DEMO-BOOKING-'));
      expect(booking.lastLocationUpdate, now);
      final firstPosition = booking.driverPoint;
      service.advanceSamplePosition(booking);
      service.advanceSamplePosition(booking);
      expect(booking.driverPoint, isNot(firstPosition));
      for (var i = 0; i < 7; i++) {
        service.simulateNextStage(booking);
      }
      expect(booking.stage, RiderBookingStage.completed);
      expect(booking.completedAt, now);
      expect(service.hasCurrentBooking, isFalse);
      await service.rate(booking, 5, 'Safe driving', {'Friendly'});
      expect(booking.rating, 5);
      expect(booking.feedback, contains('Friendly'));
      expect(() => service.simulateNextStage(booking), throwsStateError);
    },
  );
  test(
    'decline and expiry release current activity without confirming a seat',
    () async {
      for (final result in [
        RiderBookingStage.declined,
        RiderBookingStage.expired,
      ]) {
        final booking = await service.request(
          (await service.search(search())).first,
        );
        service.simulateDriverResponse(booking, result);
        expect(booking.bookingId, isNull);
        expect(service.hasCurrentBooking, isFalse);
      }
    },
  );
  test(
    'cancellation is allowed before pickup but blocked once onboard',
    () async {
      final offer = (await service.search(search())).first;
      final pending = await service.request(offer);
      await service.cancel(pending);
      expect(pending.stage, RiderBookingStage.cancelled);
      final booking = await service.request(offer);
      service.simulateDriverResponse(booking, RiderBookingStage.waiting);
      service.simulateNextStage(booking);
      service.simulateNextStage(booking);
      service.simulateNextStage(booking);
      await expectLater(service.cancel(booking), throwsStateError);
      await expectLater(service.rate(booking, 5, '', {}), throwsArgumentError);
    },
  );
  test(
    'missed pickup requires arrival and cannot overwrite a terminal outcome',
    () async {
      final booking = await service.request(
        (await service.search(search())).first,
      );
      service.simulateDriverResponse(booking, RiderBookingStage.waiting);
      expect(
        () => service.simulateEndedBooking(booking, RiderBookingStage.missed),
        throwsStateError,
      );
      service.simulateNextStage(booking);
      service.simulateNextStage(booking);
      service.simulateEndedBooking(booking, RiderBookingStage.missed);
      expect(service.hasCurrentBooking, isFalse);
      expect(
        () => service.simulateEndedBooking(
          booking,
          RiderBookingStage.driverCancelled,
        ),
        throwsStateError,
      );
    },
  );
  test(
    'saved routes support update and removal; preferences persist in session',
    () {
      final trip = search();
      service.saveRoute(
        SavedRiderRoute(
          id: 'route',
          name: 'Office',
          pickup: trip.pickup,
          destination: trip.destination,
        ),
      );
      service.saveRoute(
        SavedRiderRoute(
          id: 'route',
          name: 'University',
          pickup: trip.pickup,
          destination: trip.destination,
        ),
      );
      expect(service.savedRoutes.single.name, 'University');
      service.deleteRoute('route');
      expect(service.savedRoutes, isEmpty);
      service.savePreferences({'Prefer AC'});
      expect(service.preferences, contains('Prefer AC'));
    },
  );
  test('saved preferences and luggage capacity filter sample offers', () async {
    service.savePreferences({'Prefer quiet rides', 'Prefer AC'});
    final matches = await service.search(search());
    expect(matches.single.driverName, 'Ahmed Khan');
    service.savePreferences({'Prefer conversation'});
    expect((await service.search(search())).single.driverName, 'Bilal Ahmed');
    final trip = search();
    final withTwoBags = RiderSearch(
      pickup: trip.pickup,
      destination: trip.destination,
      seats: trip.seats,
      luggageBags: 2,
    );
    expect(await service.search(withTwoBags), isEmpty);
  });
}
