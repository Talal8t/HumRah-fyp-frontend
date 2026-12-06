import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/realtime_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/services/driver_ride_service.dart';
import 'package:fyp/services/booking_service.dart';
import 'package:fyp/services/matching_service.dart';
import 'package:fyp/services/ride_message_service.dart';
import 'package:fyp/Screens/Common/ridechat.dart';
import 'package:fyp/Screens/Driver/driverjourney.dart';

import 'journey_refresh_gps_test.dart' as fixture;

class MemorySession extends SessionService {
  Map<String, dynamic>? data;
  @override
  Future<Map<String, dynamic>?> getSessionData() async => data;
  @override
  Future<void> saveSession(Map<String, dynamic> value) async {
    data = Map.of(value);
  }

  @override
  Future<void> clearSession() async {
    data = null;
  }
}

Map<String, dynamic> credentials(String id, [String token = 'old']) => {
  'sessionId': id,
  'accessToken': token,
  'refreshToken': 'refresh-$token',
  'sessionExpiresAt': '2030-01-01T00:00:00Z',
};

class FixtureRealtime extends RealtimeService {
  FixtureRealtime(
    ApiService api,
    SessionService session,
    Future<void> Function(Set<String>) callback,
  ) : super(
        api: api,
        session: session,
        baseUrl: 'http://fixture',
        onChanged: callback,
      );
  bool started = false;
  @override
  Future<void> connect() async {
    if (!started) {
      started = true;
      await onChanged({'Sync'});
    }
  }

  Future<void> emit(Set<String> resources) => onChanged(resources);
  @override
  Future<void> dispose() async {
    started = false;
  }

  @override
  Future<void> pause() async {
    started = false;
  }
}

class TimeoutProtected extends ProtectedApiService {
  TimeoutProtected() : super(api: ApiService(), session: MemorySession());
  int posts = 0;
  Duration? receivedTimeout;
  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> data, {
    Duration? timeout,
  }) async {
    posts++;
    receivedTimeout = timeout;
    throw TimeoutException('fixture outcome unknown');
  }
}

class FixtureMessages extends RideMessageService {
  FixtureMessages()
    : super(
        protectedApi: ProtectedApiService(
          api: ApiService(),
          session: SessionService(),
        ),
      );
  int reads = 0;
  @override
  Future<Map<String, dynamic>> getMessages(
    int rideId,
    int bookingId, {
    int? beforeId,
  }) async {
    reads++;
    return {
      'rideShareId': rideId,
      'bookingId': bookingId,
      'items': [],
      'canSend': true,
      'hasMore': false,
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Backend resource parsing preserves actual categories and unknown synchronization', () {
    for (final category in RealtimeService.knownResources) {
      expect(
        RealtimeService.resourcesFrom([
          {'resource': category, 'serverTime': 'fixture'},
        ]),
        {category},
      );
    }
    for (final payload in <List<Object?>?>[
      null,
      [],
      ['invalid'],
      [
        {'resource': 'FutureCategory'},
      ],
    ]) {
      expect(RealtimeService.resourcesFrom(payload), {'Sync'});
    }
  });

  test('One shared connection filters resources and reconnect/unknown hints resync all', () async {
    final session = MemorySession()..data = credentials('A');
    final api = ApiService();
    late FixtureRealtime connection;
    int creations = 0;
    final shared = SharedRealtimeService.forTesting(api, session, (callback) {
      creations++;
      return connection = FixtureRealtime(api, session, callback);
    });
    final counts = <String, int>{
      'chat': 0,
      'journey': 0,
      'requests': 0,
      'map': 0,
    };
    void listen(String name, Set<String> resources) {
      shared.subscribe((_) {
        counts[name] = counts[name]! + 1;
      }, resources: resources);
    }

    listen('chat', {'Messages', 'Lifecycle'});
    listen('journey', {'Lifecycle'});
    listen('requests', {'RideRequests', 'Lifecycle'});
    listen('map', {'Tracking', 'Navigation', 'Lifecycle'});
    await Future<void>.delayed(Duration.zero);
    expect(creations, 1);
    counts.updateAll((key, value) => 0);
    await connection.emit({'Messages'});
    expect(counts, {'chat': 1, 'journey': 0, 'requests': 0, 'map': 0});
    await connection.emit({'Tracking'});
    expect(counts['chat'], 1);
    expect(counts['map'], 1);
    await connection.emit({'RideRequests'});
    expect(counts['requests'], 1);
    expect(counts['journey'], 0);
    await connection.emit({'Lifecycle'});
    expect(counts, {'chat': 2, 'journey': 1, 'requests': 2, 'map': 2});
    await connection.emit({'Notifications'});
    expect(counts['journey'], 1);
    await connection.emit({'Sync'});
    await connection.emit({'UnknownCategory'});
    expect(counts, {'chat': 4, 'journey': 3, 'requests': 4, 'map': 4});
    session.data = credentials('B');
    await connection.emit({'Sync'});
    expect(counts['journey'], 3);
    expect(creations, 1);
    await shared.stop();
    api.close();
  });

  for (final logout in [false, true]) {
    test(
      'Delayed protected GET rejects account switch/logout: logout=$logout',
      () async {
        final session = MemorySession()..data = credentials('A');
        final gate = Completer<http.Response>();
        final api = ApiService(client: MockClient((_) => gate.future));
        final protected = ProtectedApiService(api: api, session: session);
        final request = protected.get('/private');
        final assertion = expectLater(
          request,
          throwsA(isA<SessionChangedException>()),
        );
        await Future<void>.delayed(Duration.zero);
        if (logout) {
          await session.clearSession();
        } else {
          session.data = credentials('B');
        }
        gate.complete(http.Response('{}', 200));
        await assertion;
        api.close();
      },
    );
  }

  test(
    'All protected mutation responses reject a switched session without replay',
    () async {
      for (final method in ['post', 'put', 'patch', 'delete']) {
        final session = MemorySession()..data = credentials('A');
        final gate = Completer<http.Response>();
        int mutations = 0;
        final api = ApiService(
          client: MockClient((request) async {
            if (request.url.path == '/api/Auth/me') {
              return http.Response('{}', 200);
            }
            mutations++;
            return gate.future;
          }),
        );
        final protected = ProtectedApiService(api: api, session: session);
        final Future<http.Response> response = switch (method) {
          'post' => protected.post('/write', {}),
          'put' => protected.put('/write', {}),
          'patch' => protected.patch('/write', {}),
          _ => protected.delete('/write'),
        };
        final assertion = expectLater(
          response,
          throwsA(isA<SessionChangedException>()),
        );
        await Future<void>.delayed(Duration.zero);
        session.data = credentials('B');
        gate.complete(http.Response('{}', 200));
        await assertion;
        expect(mutations, 1);
        api.close();
      }
    },
  );

  test(
    'Concurrent 401 responses use one rotation and accept same-session renewal',
    () async {
      final session = MemorySession()..data = credentials('A');
      int rotations = 0;
      final api = ApiService(
        client: MockClient((request) async {
          if (request.url.path == '/api/auth/refresh') {
            rotations++;
            await Future<void>.delayed(Duration.zero);
            return http.Response(jsonEncode(credentials('A', 'new')), 200);
          }
          return http.Response(
            '{}',
            request.headers['Authorization'] == 'Bearer old' ? 401 : 200,
          );
        }),
      );
      final protected = ProtectedApiService(api: api, session: session);
      final results = await Future.wait(
        List.generate(5, (_) => protected.get('/private')),
      );
      expect(results.every((r) => r.statusCode == 200), isTrue);
      expect(rotations, 1);
      expect(await session.getToken(), 'new');
      api.close();
    },
  );

  test('Delayed refresh cannot overwrite or clear a newer account', () async {
    for (final status in [200, 401]) {
      final session = MemorySession()..data = credentials('A');
      final gate = Completer<http.Response>();
      final api = ApiService(client: MockClient((_) => gate.future));
      final result = session.refreshSession(api, 'old');
      await Future<void>.delayed(Duration.zero);
      session.data = credentials('B', 'account-B');
      gate.complete(http.Response(jsonEncode(credentials('A', 'new')), status));
      expect(await result, SessionStatus.signedOut);
      expect(await session.getSessionId(), 'B');
      expect(await session.getToken(), 'account-B');
      api.close();
    }
  });

  test(
    'Logout does not clear credentials installed by a newer account',
    () async {
      final session = MemorySession()..data = credentials('A');
      final gate = Completer<http.Response>();
      final api = ApiService(client: MockClient((_) => gate.future));
      final result = session.logout(api);
      await Future<void>.delayed(Duration.zero);
      session.data = credentials('B', 'account-B');
      gate.complete(http.Response('{}', 200));
      await result;
      expect(await session.getSessionId(), 'B');
      api.close();
    },
  );

  testWidgets('Ordinary timeout stays 10s while routing can wait beyond 10s', (
    tester,
  ) async {
    final api = ApiService(
      client: MockClient((_) => Completer<http.Response>().future),
    );
    final ordinary = expectLater(
      api.get('/ordinary'),
      throwsA(isA<TimeoutException>()),
    );
    await tester.pump(const Duration(seconds: 11));
    await ordinary;
    bool finished = false;
    Object? timeoutError;
    final slow = api
        .post('/routing', {}, timeout: ApiService.routingTimeout)
        .then(
          (_) {
            finished = true;
          },
          onError: (Object error) {
            timeoutError = error;
            finished = true;
          },
        );
    await tester.pump(const Duration(seconds: 11));
    expect(finished, isFalse);
    await tester.pump(const Duration(seconds: 35));
    await slow;
    expect(finished, isTrue);
    expect(timeoutError, isA<TimeoutException>());
    api.close();
  });

  test('Publication, request and acceptance use bounded timeouts without POST replay', () async {
    final api = TimeoutProtected();
    final rides = DriverRideService(protectedApi: api);
    await expectLater(rides.publishRide({}), throwsA(isA<TimeoutException>()));
    expect(api.posts, 1);
    expect(api.receivedTimeout, ApiService.routingTimeout);
    final booking = BookingService(protectedApi: api);
    await expectLater(
      booking.acceptRequest(1, 'version', {}),
      throwsA(isA<TimeoutException>()),
    );
    expect(api.posts, 2);
    expect(api.receivedTimeout, ApiService.routingTimeout);
    final matching = MatchingService(protectedApi: api);
    await expectLater(
      matching.sendRideRequest({'rideShareId': 42, 'tripPlanId': 7}),
      throwsA(isA<TimeoutException>()),
    );
    expect(api.posts, 3);
    expect(api.receivedTimeout, ApiService.routingTimeout);
    api.api.close();
  });

  testWidgets(
    'Fallback polling and simultaneous events queue one non-overlapping follow-up',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      await fixture.saveSession('A');
      final lifecycle = fixture.FixtureLifecycle();
      int calls = 0, active = 0, maximum = 0;
      Completer<Map<String, dynamic>>? pending;
      lifecycle.read = (id) async {
        calls++;
        active++;
        if (active > maximum) maximum = active;
        final result = pending == null
            ? fixture.snapshot(id)
            : await pending.future;
        active--;
        return result;
      };
      await tester.pumpWidget(
        MaterialApp(
          home: DriverJourneyScreen(
            rideId: 42,
            lifecycle: lifecycle,
            financialService: fixture.FixtureFinances(),
          ),
        ),
      );
      await fixture.flush(tester);
      final dynamic state = tester.state(find.byType(DriverJourneyScreen));
      final initial = calls;
      pending = Completer<Map<String, dynamic>>();
      await tester.pump(const Duration(seconds: 5));
      await fixture.flush(tester);
      expect(calls, initial + 1);
      for (int i = 0; i < 10; i++) {
        state.scheduleRefresh();
      }
      await tester.pump(const Duration(milliseconds: 400));
      expect(calls, initial + 1);
      final gate = pending;
      pending = null;
      gate.complete(fixture.snapshot(42));
      await fixture.flush(tester);
      expect(calls, initial + 2);
      expect(maximum, 1);
      // GET debounce timer se pehle finish ho toh bhi teesri duplicate read nahin honi chahiye.
      pending = Completer<Map<String, dynamic>>();
      final Future<void> fast = state.loadRide();
      await fixture.flush(tester);
      state.scheduleRefresh();
      final fastGate = pending;
      pending = null;
      fastGate.complete(fixture.snapshot(42));
      await fast;
      await fixture.flush(tester);
      await tester.pump(const Duration(milliseconds: 400));
      await fixture.flush(tester);
      expect(calls, initial + 4);
      expect(maximum, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await fixture.flush(tester);
      await SharedRealtimeService.instance.stop();
    },
  );
  testWidgets(
    'Chat clears previous-session history and pending message after account switch',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      await fixture.saveSession('A');
      final service = FixtureMessages();
      await tester.pumpWidget(
        MaterialApp(
          home: RideChatScreen(
            rideId: 42,
            bookingId: 7,
            participantName: 'Fixture',
            participantRole: 'Driver',
            messageService: service,
          ),
        ),
      );
      await fixture.flush(tester);
      final dynamic state = tester.state(find.byType(RideChatScreen));
      expect(service.reads, 1);
      state.messages = <Map<String, dynamic>>[
        {'messageId': 1, 'messageText': 'Private fixture'},
      ];
      state.pendingId = 'fixture-uuid';
      state.pendingText = 'Unconfirmed fixture';
      state.input.text = 'Unconfirmed fixture';
      await fixture.saveSession('B');
      await state.loadMessages();
      await tester.pump();
      expect(state.accessDenied, isTrue);
      expect(state.messages, isEmpty);
      expect(state.pendingId, isNull);
      expect(state.input.text, isEmpty);
      expect(service.reads, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await fixture.flush(tester);
      await SharedRealtimeService.instance.stop();
      service.protectedApi.api.close();
    },
  );
  test(
    'Account switch during a failed request is reported as session loss',
    () async {
      final session = MemorySession()..data = credentials('A');
      final gate = Completer<http.Response>();
      final api = ApiService(client: MockClient((_) => gate.future));
      final result = ProtectedApiService(
        api: api,
        session: session,
      ).get('/private');
      final assertion = expectLater(
        result,
        throwsA(isA<SessionChangedException>()),
      );
      await Future<void>.delayed(Duration.zero);
      session.data = credentials('B');
      gate.completeError(TimeoutException('fixture'));
      await assertion;
      expect(await session.getSessionId(), 'B');
      api.close();
    },
  );

  test('Invalid rotation response discards spent credentials', () async {
    final session = MemorySession()..data = credentials('A');
    final api = ApiService(
      client: MockClient(
        (_) async =>
            http.Response(jsonEncode(credentials('wrong-session', 'new')), 200),
      ),
    );
    expect(await session.refreshSession(api, 'old'), SessionStatus.signedOut);
    expect(await session.getToken(), isNull);
    api.close();
  });
}
