import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:fyp/Screens/Driver/driverjourney.dart';
import 'package:fyp/Screens/Rider/riderjourney.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';
import 'package:fyp/services/gps_service.dart';
import 'package:fyp/services/journey_map_data_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_lifecycle_service.dart';
import 'package:fyp/services/ride_tracking_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/widgets/live_tracking_widget.dart';

ProtectedApiService fixtureApi() =>
    ProtectedApiService(api: ApiService(), session: SessionService());

class FixtureLifecycle extends RideLifecycleService {
  FixtureLifecycle() : super(protectedApi: fixtureApi());
  late Future<Map<String, dynamic>> Function(int) read;
  @override
  Future<Map<String, dynamic>> getRideState(int rideId) => read(rideId);
}

class FixtureFinances extends DriverRideService {
  FixtureFinances() : super(protectedApi: fixtureApi());
  bool fail = false;
  final summary = <String, dynamic>{'fixture': 'last valid finances'};
  @override
  Future<Map<String, dynamic>> getFinancialSummary(
    int rideId, {
    required Map<String, dynamic> rideState,
  }) async {
    if (fail) throw TimeoutException('fixture');
    return summary;
  }
}

class FixtureGps extends GpsService {
  int samples = 0;
  @override
  Future<Position> getCurrentPosition() async => Position(
    longitude: 73 + (++samples / 10000),
    latitude: 33,
    timestamp: DateTime.now(),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 1,
    heading: 0,
    headingAccuracy: 1,
    speed: 0,
    speedAccuracy: 1,
  );
}

class FixtureGeolocator extends GeolocatorPlatform {
  bool permitted = true;
  @override
  Future<LocationPermission> checkPermission() async =>
      permitted ? LocationPermission.whileInUse : LocationPermission.denied;
  @override
  Future<bool> isLocationServiceEnabled() async => true;
}

class FixtureTracking extends RideTrackingService {
  FixtureTracking() : super(protectedApi: fixtureApi());
  Object? failure;
  final samples = <double>[];
  final consents = <bool>[];
  @override
  Future<Map<String, dynamic>> getTracking(int rideId) async => {
    'rideShareId': rideId,
    'rideStatus': 'InProgress',
    'riders': [],
    'driver': {'bookingId': null, 'locationSharingEnabled': false},
  };
  @override
  Future<Map<String, dynamic>> setSharing({
    required int rideId,
    int? bookingId,
    required bool enabled,
  }) async {
    consents.add(enabled);
    return {'bookingId': bookingId, 'locationSharingEnabled': enabled};
  }

  @override
  Future<Map<String, dynamic>> updateLocation({
    required int rideId,
    int? bookingId,
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    required DateTime capturedAt,
    int? headingDegrees,
    double? speedKmh,
  }) async {
    samples.add(longitude);
    if (failure != null) throw failure!;
    return {
      'bookingId': bookingId,
      'locationSharingEnabled': true,
      'isLocationStale': false,
      'capturedAt': capturedAt.toUtc().toIso8601String(),
    };
  }
}

Map<String, dynamic> snapshot(
  int rideId, {
  bool active = false,
  bool complete = false,
}) => {
  'rideShareId': rideId,
  'rowVersion': 'fixture-version',
  'rideStatus': complete
      ? 'Completed'
      : active
      ? 'InProgress'
      : 'Scheduled',
  'rideMode': 'Immediate',
  'canStart': true,
  'canComplete': false,
  'origin': 'Fixture origin',
  'destination': 'Fixture destination',
  'passengers': <Map<String, dynamic>>[
    {
      'bookingId': 7,
      'bookingStatus': complete ? 'Completed' : 'Confirmed',
      'riderName': 'Fixture rider',
      'canArrive': active,
      'seatNumbers': [1],
    },
  ],
};

Future<void> saveSession(String id) => SessionService().saveSession({
  'accessToken': 'fixture-access',
  'refreshToken': 'fixture-refresh',
  'sessionId': id,
  'sessionExpiresAt': '2030-01-01T00:00:00Z',
});

Future<void> flush(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GeolocatorPlatform oldPlatform;
  late FixtureGeolocator platform;
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await saveSession('fixture-A');
    oldPlatform = GeolocatorPlatform.instance;
    platform = FixtureGeolocator();
    GeolocatorPlatform.instance = platform;
  });
  tearDown(() async {
    GeolocatorPlatform.instance = oldPlatform;
    await SharedRealtimeService.instance.stop();
  });

  for (final driver in [true, false]) {
    testWidgets(
      'Initial success, stale retention and recovery, driver=$driver',
      (tester) async {
        final lifecycle = FixtureLifecycle()..read = (id) async => snapshot(id);
        final finances = FixtureFinances();
        await tester.pumpWidget(
          MaterialApp(
            home: driver
                ? DriverJourneyScreen(
                    rideId: 42,
                    lifecycle: lifecycle,
                    financialService: finances,
                  )
                : RiderJourneyScreen(
                    rideId: 42,
                    bookingId: 7,
                    lifecycle: lifecycle,
                  ),
          ),
        );
        await flush(tester);
        final dynamic state = tester.state(
          find.byType(driver ? DriverJourneyScreen : RiderJourneyScreen),
        );
        final original = driver ? state.ride : state.journey;
        expect(original, isNotNull);
        final gpsBefore = driver
            ? null
            : tester.state(find.byType(LiveTrackingWidget));
        expect(state.needsSync, isFalse);
        for (final error in [
          TimeoutException('fixture'),
          http.ClientException('fixture'),
          ApiResponseException(503, 'fixture'),
          StateError('Invalid journey response.'),
          StateError('Unable to verify session.'),
        ]) {
          lifecycle.read = (_) async => throw error;
          if (driver) {
            await state.loadRide();
          } else {
            await state.loadJourney();
          }
          await tester.pump();
          expect(
            identical(driver ? state.ride : state.journey, original),
            isTrue,
          );
          expect(state.needsSync, isTrue);
          expect(state.errorMessage, isNull);
          expect(state.connectionWarning, isNotNull);
          if (!driver) {
            expect(
              tester.state(find.byType(LiveTrackingWidget)),
              same(gpsBefore),
            );
          }
          if (driver) {
            expect(state.actionsDisabled, isTrue);
            expect(state.financialSummary, same(finances.summary));
          }
          expect(find.text('Retry'), findsOneWidget);
        }
        lifecycle.read = (id) async => snapshot(id, active: true);
        if (driver) {
          await state.loadRide();
        } else {
          await state.loadJourney();
        }
        await tester.pump();
        expect(state.connectionWarning, isNull);
        expect(state.needsSync, isFalse);
        if (driver) expect(state.actionsDisabled, isFalse);
        expect(find.text('Complete Driver Stop'), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        await flush(tester);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Initial failure has no fabricated data, driver=$driver', (
      tester,
    ) async {
      final lifecycle = FixtureLifecycle()
        ..read = (_) async => throw TimeoutException('fixture');
      await tester.pumpWidget(
        MaterialApp(
          home: driver
              ? DriverJourneyScreen(rideId: 42, lifecycle: lifecycle)
              : RiderJourneyScreen(
                  rideId: 42,
                  bookingId: 7,
                  lifecycle: lifecycle,
                ),
        ),
      );
      await flush(tester);
      final dynamic state = tester.state(
        find.byType(driver ? DriverJourneyScreen : RiderJourneyScreen),
      );
      expect(driver ? state.ride : state.journey, isNull);
      expect(state.errorMessage, isNotNull);
      expect(state.connectionWarning, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await flush(tester);
    });

    testWidgets('Confirmed access loss clears loaded data, driver=$driver', (
      tester,
    ) async {
      final lifecycle = FixtureLifecycle()..read = (id) async => snapshot(id);
      await tester.pumpWidget(
        MaterialApp(
          home: driver
              ? DriverJourneyScreen(
                  rideId: 42,
                  lifecycle: lifecycle,
                  financialService: FixtureFinances(),
                )
              : RiderJourneyScreen(
                  rideId: 42,
                  bookingId: 7,
                  lifecycle: lifecycle,
                ),
        ),
      );
      await flush(tester);
      final dynamic state = tester.state(
        find.byType(driver ? DriverJourneyScreen : RiderJourneyScreen),
      );
      lifecycle.read = (_) async =>
          throw ApiResponseException(403, 'fixture denial');
      if (driver) {
        await state.loadRide();
      } else {
        await state.loadJourney();
      }
      await tester.pump();
      expect(driver ? state.ride : state.journey, isNull);
      expect(state.sessionInvalid, isTrue);
      expect(find.byType(LiveTrackingWidget), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await flush(tester);
    });

    testWidgets(
      'Delayed previous-account response is rejected, driver=$driver',
      (tester) async {
        final response = Completer<Map<String, dynamic>>();
        final lifecycle = FixtureLifecycle()..read = (_) => response.future;
        await tester.pumpWidget(
          MaterialApp(
            home: driver
                ? DriverJourneyScreen(rideId: 42, lifecycle: lifecycle)
                : RiderJourneyScreen(
                    rideId: 42,
                    bookingId: 7,
                    lifecycle: lifecycle,
                  ),
          ),
        );
        await flush(tester);
        final dynamic state = tester.state(
          find.byType(driver ? DriverJourneyScreen : RiderJourneyScreen),
        );
        await saveSession('fixture-B');
        response.complete(snapshot(42));
        await flush(tester);
        expect(driver ? state.ride : state.journey, isNull);
        expect(state.sessionInvalid, isTrue);
        expect(driver ? state.isFetching : state.isLoading, isFalse);
        await tester.pumpWidget(const SizedBox.shrink());
        await flush(tester);
      },
    );
  }

  testWidgets('Refresh outage preserves GPS State; completion disposes it', (
    tester,
  ) async {
    final lifecycle = FixtureLifecycle()
      ..read = (id) async => snapshot(id, active: true);
    await tester.pumpWidget(
      MaterialApp(
        home: DriverJourneyScreen(
          rideId: 42,
          lifecycle: lifecycle,
          financialService: FixtureFinances(),
        ),
      ),
    );
    await flush(tester);
    final dynamic state = tester.state(find.byType(DriverJourneyScreen));
    final dynamic gps = tester.state(find.byType(LiveTrackingWidget));
    gps.isUploading = true;
    gps.serverSharing = true;
    lifecycle.read = (_) async => throw TimeoutException('fixture');
    await state.loadRide();
    await tester.pump();
    expect(tester.state(find.byType(LiveTrackingWidget)), same(gps));
    expect(gps.isUploading, isTrue);
    expect(gps.closed, isFalse);
    lifecycle.read = (id) async => snapshot(id, complete: true);
    await state.loadRide();
    await tester.pump();
    expect(find.byType(LiveTrackingWidget), findsNothing);
    expect(gps.closed, isTrue);
    expect(gps.isUploading, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await flush(tester);
  });

  testWidgets(
    'Old ride response and disposed State cannot overwrite current journey',
    (tester) async {
      final response = Completer<Map<String, dynamic>>();
      final lifecycle = FixtureLifecycle()
        ..read = (id) =>
            id == 42 ? response.future : Future.value(snapshot(id));
      Widget host(int id) => MaterialApp(
        home: DriverJourneyScreen(
          key: const ValueKey('same-state'),
          rideId: id,
          lifecycle: lifecycle,
          financialService: FixtureFinances(),
        ),
      );
      await tester.pumpWidget(host(42));
      await flush(tester);
      await tester.pumpWidget(host(43));
      response.complete(snapshot(42));
      await flush(tester);
      final dynamic state = tester.state(find.byType(DriverJourneyScreen));
      expect(state.ride['rideShareId'], 43);
      final delayed = Completer<Map<String, dynamic>>();
      lifecycle.read = (_) => delayed.future;
      final Future<void> request = state.loadRide();
      await flush(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      delayed.complete(snapshot(43));
      await request;
      expect(state.isFetching, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  for (final error in [
    TimeoutException('fixture'),
    http.ClientException('fixture'),
    ApiResponseException(503, 'fixture'),
    StateError('Unable to verify session.'),
  ]) {
    testWidgets('Temporary GPS upload failure recovers: ${error.runtimeType}', (
      tester,
    ) async {
      final tracking = FixtureTracking()..failure = error;
      final gps = FixtureGps();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LiveTrackingWidget(
              rideId: 42,
              trackingService: tracking,
              gpsService: gps,
            ),
          ),
        ),
      );
      await flush(tester);
      final dynamic state = tester.state(find.byType(LiveTrackingWidget));
      state.isUploading = true;
      state.serverSharing = true;
      state.consentAttemptedHere = true;
      state.timer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => state.uploadPosition(),
      );
      await state.uploadPosition();
      expect(state.isUploading, isTrue);
      expect(state.timer.isActive, isTrue);
      expect(state.lastSample, isNull);
      expect(state.waitingForGps, isTrue);
      expect(tracking.consents, isEmpty);
      tracking.failure = null;
      await tester.pump(const Duration(seconds: 10));
      await flush(tester);
      expect(tracking.samples.length, 2);
      expect(tracking.samples.first, isNot(tracking.samples.last));
      expect(state.lastSample, isNotNull);
      expect(state.waitingForGps, isFalse);
      state.requestStop();
      await flush(tester);
      expect(state.isUploading, isFalse);
      expect(tracking.consents, [false]);
      expect(state.serverSharing, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      await flush(tester);
    });
  }

  testWidgets('GPS access denial and revoked device permission stop uploads', (
    tester,
  ) async {
    final tracking = FixtureTracking()
      ..failure = ApiResponseException(403, 'fixture');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LiveTrackingWidget(
            rideId: 42,
            trackingService: tracking,
            gpsService: FixtureGps(),
          ),
        ),
      ),
    );
    await flush(tester);
    final dynamic state = tester.state(find.byType(LiveTrackingWidget));
    state.isUploading = true;
    await state.uploadPosition();
    await flush(tester);
    expect(state.isUploading, isFalse);
    expect(tracking.consents, [false]);
    state.isUploading = true;
    platform.permitted = false;
    await state.uploadPosition();
    await flush(tester);
    expect(state.isUploading, isFalse);
    expect(tracking.samples.length, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await flush(tester);
  });

  test(
    'Existing location freshness rejects stale GPS and disabled consent',
    () {
      final data = JourneyMapDataService(protectedApi: fixtureApi());
      data.trackingServerTime = DateTime.now().toUtc();
      final point = <String, dynamic>{
        'locationSharingEnabled': true,
        'isLocationStale': false,
        'latitude': 33.0,
        'longitude': 73.0,
        'capturedAt': DateTime.now().toUtc().toIso8601String(),
      };
      expect(data.isFresh(point), isTrue);
      point['capturedAt'] = DateTime.now()
          .toUtc()
          .subtract(const Duration(minutes: 1))
          .toIso8601String();
      expect(data.isFresh(point), isFalse);
      point['capturedAt'] = DateTime.now().toUtc().toIso8601String();
      point['locationSharingEnabled'] = false;
      expect(data.isFresh(point), isFalse);
      data.dispose();
    },
  );
}
