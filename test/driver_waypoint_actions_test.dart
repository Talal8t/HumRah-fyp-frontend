import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/Screens/Driver/driverjourney.dart';
import 'package:fyp/widgets/pickup_eta_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> passenger(int id, String status, String permission) => {
    'bookingId': id,
    'bookingStatus': status,
    permission: true,
  };

  dynamic journey(
    List<Map<String, dynamic>> passengers, {
    bool complete = false,
  }) {
    // Sirf backend response ki fixture hai; koi network ya database call nahin.
    final dynamic state = const DriverJourneyScreen(rideId: 42).createState();
    state.ride = <String, dynamic>{
      'rideShareId': 42,
      'rideStatus': 'InProgress',
      'nextStopId': 9,
      'nextStopType': 'DriverStop',
      'canCompleteDriverStop': true,
      'canComplete': complete,
      'passengers': passengers,
    };
    return state;
  }

  for (final entry in [
    ('before first pickup', 'Confirmed', 'canArrive', 'Arrived at Pickup'),
    ('between pickups', 'Arrived', 'canPickup', 'Confirm Rider Onboard'),
    (
      'between pickup and drop-off',
      'PickedUp',
      'canDropoff',
      'Confirm Drop-off',
    ),
  ]) {
    test('Waypoint ${entry.$1} cannot replace a passenger action', () {
      final dynamic state = journey([passenger(7, entry.$2, entry.$3)]);
      expect(state.primaryAction.title, entry.$4);
      expect(state.primaryAction.bookingId, 7);
      state.api.close();
    });
  }

  test('Waypoint cannot hide completion after final passenger drop-off', () {
    final dynamic state = journey([
      {'bookingId': 7, 'bookingStatus': 'Completed'},
    ], complete: true);
    expect(state.primaryAction.title, 'Complete Ride');
    state.api.close();
  });

  test('Zero passengers uses authoritative completion permission', () {
    final dynamic state = journey([], complete: true);
    expect(state.primaryAction.title, 'Complete Ride');
    state.ride['canComplete'] = false;
    expect(state.primaryAction, isNull);
    state.api.close();
  });

  test('Backend canComplete wins even with a passenger action flag', () {
    final dynamic state = journey([
      passenger(7, 'PickedUp', 'canDropoff'),
    ], complete: true);
    expect(state.primaryAction.title, 'Complete Ride');
    state.api.close();
  });

  test('Four passengers follow backend flags without local sequencing', () {
    final dynamic state = journey([]);
    final people = <Map<String, dynamic>>[
      {'bookingId': 40, 'bookingStatus': 'Confirmed'},
      {'bookingId': 30, 'bookingStatus': 'Confirmed'},
      {'bookingId': 20, 'bookingStatus': 'Confirmed'},
      {'bookingId': 10, 'bookingStatus': 'Confirmed'},
    ];
    state.ride['passengers'] = people;
    // Passenger 40 ka dropoff passenger 20 ke pickup se pehle allowed hai.
    for (final action in [
      (40, 'canArrive'),
      (40, 'canPickup'),
      (30, 'canArrive'),
      (30, 'canPickup'),
      (40, 'canDropoff'),
      (20, 'canArrive'),
      (20, 'canPickup'),
      (10, 'canArrive'),
      (10, 'canPickup'),
      (30, 'canDropoff'),
      (20, 'canDropoff'),
      (10, 'canDropoff'),
    ]) {
      for (final p in people) {
        p.removeWhere((key, value) => key.startsWith('can'));
      }
      final p = people.singleWhere((p) => p['bookingId'] == action.$1);
      p['bookingStatus'] = action.$2 == 'canDropoff'
          ? 'PickedUp'
          : action.$2 == 'canPickup'
          ? 'Arrived'
          : 'Confirmed';
      p[action.$2] = true;
      expect(state.primaryAction.bookingId, action.$1);
      for (final other in people.where((p) => p['bookingId'] != action.$1)) {
        expect(state.passengerActions(other), isEmpty);
      }
    }
    state.api.close();
  });

  test('Missing GPS cannot fabricate passenger or completion permissions', () {
    final dynamic state = journey([
      {'bookingId': 7, 'bookingStatus': 'Confirmed'},
    ]);
    expect(state.primaryAction, isNull);
    expect(state.passengerActions(state.passengers.first), isEmpty);
    state.ride['canStart'] = true;
    state.ride['rideStatus'] = 'Scheduled';
    expect(state.primaryAction.title, 'Start Ride');
    state.api.close();
  });

  test('Loading, synchronization and error guards remain effective', () {
    final dynamic state = journey([], complete: true);
    state.needsSync = false;
    expect(state.actionsDisabled, isFalse);
    state.isBusy = true;
    expect(state.actionsDisabled, isTrue);
    state.isBusy = false;
    state.errorMessage = 'Temporary API failure';
    expect(state.actionsDisabled, isTrue);
    expect(state.buildFooter(), isNull);
    state.errorMessage = null;
    state.needsSync = true;
    expect(state.actionsDisabled, isTrue);
    state.api.close();
  });

  for (final driverMode in [true, false]) {
    testWidgets(
      'ETA predictions without waypoint controls, driver=$driverMode',
      (tester) async {
        const key = ValueKey('eta-fixture');
        Widget host(bool enabled) => MaterialApp(
          home: Scaffold(
            body: PickupEtaWidget(
              key: key,
              rideId: 42,
              bookingId: driverMode ? null : 7,
              driverMode: driverMode,
              enabled: enabled,
            ),
          ),
        );
        await tester.pumpWidget(host(false));
        final dynamic state = tester.state(find.byType(PickupEtaWidget));
        // Read already in progress rakho taake fixture real API call na kare.
        state.isLoading = true;
        await tester.pumpWidget(host(true));
        state.data = <String, dynamic>{
          'rideStatus': 'InProgress',
          'hasFreshDriverLocation': true,
          'nextBookingId': 7,
          'nextStopId': 9,
          'nextStopType': 'DriverStop',
          'canCompleteDriverStop': true,
          'passengers': <Map<String, dynamic>>[
            {
              'bookingId': 7,
              'bookingStatus': 'Confirmed',
              'isEstimateAvailable': true,
              'driverEtaToPickupMinutes': 7,
              'driverDistanceToPickupKm': 2.5,
              'driverEstimatedArrivalAt': '2026-12-06T12:07:00Z',
              'scheduledPickupAt': '2026-12-06T12:00:00Z',
            },
          ],
        };
        state.setState(() {});
        await tester.pump();
        expect(find.text('7 min'), findsOneWidget);
        expect(find.text('2.5 km'), findsOneWidget);
        expect(find.text('Expected arrival'), findsOneWidget);
        expect(find.text('Scheduled pickup'), findsOneWidget);
        expect(find.text('Complete Driver Stop'), findsNothing);
        expect(find.textContaining('Confirm once'), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        expect(tester.takeException(), isNull);
      },
    );
  }
}
