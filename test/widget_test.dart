import 'package:fyp/services/humrah_api.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fyp/Screens/Driver/driver_vehicle_seats.dart';
import 'package:fyp/Screens/Driver/driver_review_publish.dart';

import 'driver_ride_session_test.dart' show samplePublishedRide;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/main.dart';
import 'package:fyp/Screens/Rider/riderhome.dart';
import 'package:fyp/Screens/Rider/rider_journey_screen.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:fyp/Screens/Common/profilescreen.dart';
import 'package:fyp/services/account_session.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:fyp/Screens/Common/splash.dart';
import 'package:fyp/Screens/Rider/rider_search_flow.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/widgets/app_button.dart';

void main() {
  setUpAll(() async {
    final cache = await Directory('build/test-map-cache')
        .create(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => cache.absolute.path,
        );
  });
  testWidgets('HumRah starts at the existing splash screen', (tester) async {
    await tester.pumpWidget(const HumRahApp());
    expect(find.byType(Splash), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final size in [const Size(320, 568), const Size(393, 852)]) {
    testWidgets('Seat selection and matching work at $size without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = MockRiderRideService(delay: Duration.zero);
      addTearDown(service.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: RiderSeatSelectionScreen(
            service: service,
            pickup: MockRiderRideService.locations.first,
            destination: MockRiderRideService.locations[3],
          ),
        ),
      );
      final continueButton = find.widgetWithText(AppButton, 'Continue');
      expect(tester.widget<AppButton>(continueButton).onPressed, isNull);
      await tester.scrollUntilVisible(find.text('Rear left'), 100);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rear left'));
      await tester.pump();
      expect(tester.widget<AppButton>(continueButton).onPressed, isNotNull);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      expect(find.text('Matching Rides'), findsOneWidget);
      expect(find.text('Ahmed Khan'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.widgetWithText(AppButton, 'View Ride'));
      await tester.pumpAndSettle();
      expect(find.text('Ride Details'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Request to Join'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Join Request'), findsOneWidget);
      final send = find.widgetWithText(AppButton, 'Send Request');
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500));
      expect(service.bookings.single.bookingId, isNull);
      expect(
        find.textContaining("Waiting for Ahmed Khan's response"),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  testWidgets(
    'Personal information remains saved after reopening in the other mode',
    (tester) async {
      String savedName = 'Ahmed Khan';
      final api = HumrahApi(
        client: MockClient((request) async {
          if (request.method == 'PUT') {
            expect(request.url.path, '/api/profile/personal');
            savedName = (jsonDecode(request.body) as Map)['fullName'] as String;
            return http.Response('', 204);
          }
          return http.Response(
            jsonEncode({
              'fullName': savedName,
              'email': 'ahmed.khan@example.com',
            }),
            200,
          );
        }),
      )..token = 'test-token';
      final account = AccountSession.instance;
      account.fullName = 'Ahmed Khan';
      account.email = 'ahmed.khan@example.com';
      account.gender = null;
      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(
            api: api,
            mode: HumRahMode.rider,
            userName: 'Ahmed Khan',
            userEmail: 'ahmed.khan@example.com',
          ),
        ),
      );
      await tester.tap(find.text('Personal Information'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Information'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'Ayesha Khan');
      final save = find.text('Save Changes');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(account.fullName, 'Ayesha Khan');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(
            api: api,
            mode: HumRahMode.driver,
            userName: 'Ahmed Khan',
            userEmail: 'ahmed.khan@example.com',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ayesha Khan'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  for (final size in [const Size(320, 568), const Size(393, 852)]) {
    testWidgets('Journey states render without overflow at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = MockRiderRideService(delay: Duration.zero);
      addTearDown(service.dispose);
      await tester.pumpWidget(
        MaterialApp(home: RiderHomeScreen(service: service)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Rider Home');
      await tester.pumpWidget(const SizedBox.shrink());
      final trip = RiderSearch(
        pickup: MockRiderRideService.locations.first,
        destination: MockRiderRideService.locations[3],
        seats: {SeatPosition.rearLeft},
      );
      final offer = (await tester.runAsync(() => service.search(trip)))!.first;
      final booking = (await tester.runAsync(() => service.request(offer)))!;
      service.simulateDriverResponse(booking, RiderBookingStage.waiting);
      for (final stage in RiderBookingStage.values) {
        booking.stage = stage;
        await tester.pumpWidget(
          MaterialApp(
            home: RiderJourneyScreen(
              key: ValueKey(stage),
              service: service,
              booking: booking,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: stage.label);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
  testWidgets('Failed search opens recovery and Try Again reloads results', (
    tester,
  ) async {
    final service = MockRiderRideService(delay: Duration.zero)
      ..failNextSearch = true;
    addTearDown(service.dispose);
    final trip = RiderSearch(
      pickup: MockRiderRideService.locations.first,
      destination: MockRiderRideService.locations[3],
      seats: {SeatPosition.rearLeft},
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RiderMatchingRidesScreen(service: service, search: trip),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Ahmed Khan'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Back from change vehicle restores the saved configuration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => DriverVehicleSeatsScreen(
                  draft: samplePublishedRide().draft,
                  initialVehicles: const [
                    VehicleOption(
                      id: 7,
                      name: 'Honda Civic',
                      registrationNumber: 'TEST',
                      year: 2020,
                      passengerCapacity: 4,
                    ),
                  ],
                ),
              ),
            ),
            child: const Text('Open vehicles'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open vehicles'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Change vehicle'));
    await tester.tap(find.text('Change vehicle'));
    await tester.pumpAndSettle();
    expect(find.text('Honda Civic'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Change vehicle'), findsOneWidget);
    expect(find.text('Honda Civic'), findsNothing);
    expect(find.text('Open vehicles'), findsNothing);
  });

  testWidgets('Back from departure editing returns to Review & Publish', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DriverReviewPublishScreen(draft: samplePublishedRide().draft),
      ),
    );
    final edit = find.text('Edit').first;
    await tester.ensureVisible(edit);
    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Departure'));
    await tester.pumpAndSettle();
    expect(find.byType(DriverReviewPublishScreen), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(DriverReviewPublishScreen), findsOneWidget);
  });
}
