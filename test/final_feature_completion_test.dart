import 'dart:convert';

import 'package:fyp/services/ride_message_service.dart';

import 'package:flutter/material.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/notification_service.dart';
import 'package:fyp/services/ride_request_service.dart';
import 'package:fyp/widgets/offline_route_preview.dart';
import 'package:fyp/models/journey_state.dart';

class FeatureSession extends SessionService {
  @override
  Future<String?> getSessionId() async => 'feature-session';
  @override
  Future<String?> getToken() async => 'fixture-token';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ApiService api;
  late ProtectedApiService protected;
  late List<http.Request> sent;
  late http.Response reply;
  bool fail = false;
  setUp(() {
    sent = [];
    fail = false;
    reply = http.Response('{}', 200);
    api = ApiService(
      baseUrl: 'http://127.0.0.1:5285',
      client: MockClient((request) async {
        // ProtectedApiService ki asal pre-write verification bhi fixture mein kamyab ho.
        if (request.url.path == '/api/Auth/me') return http.Response('{}', 200);
        sent.add(request);
        if (fail) throw http.ClientException('Synthetic offline');
        return reply;
      }),
    );
    protected = ProtectedApiService(api: api, session: FeatureSession());
  });
  tearDown(() => api.close());
  test(
    'Unread count uses total endpoint, not notification page length',
    () async {
      reply = http.Response('{"unreadCount":123}', 200);
      expect(
        await NotificationService(protectedApi: protected).getUnreadCount(),
        123,
      );
      expect(sent.single.url.path, '/api/notifications/unread-count');
      expect(sent.single.url.query, isEmpty);
    },
  );
  test('Reading a notification publishes local unread invalidation', () async {
    reply = http.Response('', 204);
    final before = NotificationService.readChanges.value;
    await NotificationService(protectedApi: protected).markAsRead(12);
    expect(NotificationService.readChanges.value, before + 1);
    expect(sent.single.method, 'PATCH');
    expect(sent.single.url.path, '/api/notifications/12/read');
  });
  test('Read-all publishes invalidation only on success', () async {
    final service = NotificationService(protectedApi: protected);
    final before = NotificationService.readChanges.value;
    reply = http.Response('', 403);
    await expectLater(
      service.markAllAsRead(),
      throwsA(isA<ApiResponseException>()),
    );
    expect(NotificationService.readChanges.value, before);
    reply = http.Response('', 204);
    await service.markAllAsRead();
    expect(NotificationService.readChanges.value, before + 1);
  });
  test(
    'Invitation identity and route labels preserve Urdu and emoji from bytes',
    () async {
      const rider = 'احمد 🚗';
      reply = http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'requestId': 7,
            'riderName': rider,
            'pickupLocation': 'راولپنڈی',
          }),
        ),
        200,
      );
      final request = await RideRequestService(protectedApi: protected)
          .getRequestById(7);
      expect(request['riderName'], rider);
      expect(request['pickupLocation'], 'راولپنڈی');
    },
  );
  test('Uncertain withdrawal sends only one PATCH', () async {
    fail = true;
    await expectLater(
      RideRequestService(protectedApi: protected).cancelRequest(7),
      throwsA(isA<http.ClientException>()),
    );
    expect(sent.length, 1);
    expect(sent.single.method, 'PATCH');
    expect(sent.single.url.path, '/api/ride-requests/7/cancel');
  });
  test('Route point accepts direct and group stop contracts', () {
    expect(
      readRoutePoint({'latitude': 33.5, 'longitude': 73.1})!.latitude,
      33.5,
    );
    expect(
      readRoutePoint({
        'location': {'latitude': 33.5, 'longitude': 73.1},
      })!.longitude,
      73.1,
    );
  });
  test('Invalid route coordinates are not previewable', () {
    expect(readRoutePoint({'latitude': 91, 'longitude': 73}), isNull);
    expect(readRoutePoint({'latitude': double.nan, 'longitude': 73}), isNull);
    expect(readRoutePoint({'latitude': '33', 'longitude': 73}), isNull);
  });
  test(
    'Schedule display keeps Pakistan clock independent of device timezone',
    () {
      expect(
        JourneyState.displayPakistanDateTime('2026-12-08T10:43:00Z'),
        '8 Dec 2026, 3:43 PM PKT',
      );
    },
  );
  test(
    'Session notifier changes on login/logout but not token rotation',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final session = SessionService();
      final before = SessionService.sessionChanges.value;
      Map<String, dynamic> data(String id) => {
        'accessToken': 'fixture-access',
        'refreshToken': 'fixture-refresh',
        'sessionId': id,
        'sessionExpiresAt': '2030-01-01T00:00:00Z',
      };
      await session.saveSession(data('a'));
      expect(SessionService.sessionChanges.value, before + 1);
      await session.saveSession(data('a'));
      expect(SessionService.sessionChanges.value, before + 1);
      await session.saveSession(data('b'));
      expect(SessionService.sessionChanges.value, before + 2);
      await session.clearSession();
      expect(SessionService.sessionChanges.value, before + 3);
    },
  );
  testWidgets('Compact header keeps bell action and legacy Safety support', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: HumRahTopBar(
              onMenuTap: () {},
              onSafetyTap: () {},
              trailingAction: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    expect(find.byIcon(Icons.shield_outlined), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HumRahTopBar(onMenuTap: () {}, onSafetyTap: () {}),
        ),
      ),
    );
    expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
  });

  testWidgets(
    'Safety navigation preserves an unsaved form on the previous route',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      await SessionService().saveSession({
        'accessToken': 'fixture-access',
        'refreshToken': 'fixture-refresh',
        'sessionId': 'feature-session',
        'sessionExpiresAt': '2030-01-01T00:00:00Z',
      });
      final text = TextEditingController(text: 'Unsaved route name');
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  HumRahTopBar(
                    onMenuTap: () {},
                    onSafetyTap: () => HumRahTopBar.openSafetyCentre(context),
                  ),
                  TextField(controller: text),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.shield_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Safety Centre'), findsOneWidget);
      expect(text.text, 'Unsaved route name');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(text.text, 'Unsaved route name');
      await tester.pumpWidget(const SizedBox.shrink());
      text.dispose();
    },
  );
  test(
    'Private chat preserves Urdu and emoji through its shared JSON reader',
    () async {
      const message = 'راستے میں ہوں 🚗';
      reply = http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'rideShareId': 3,
            'bookingId': 4,
            'canSend': true,
            'items': [
              {'messageId': 9, 'messageText': message},
            ],
          }),
        ),
        200,
      );
      final conversation = await RideMessageService(protectedApi: protected)
          .getMessages(3, 4);
      expect((conversation['items'] as List).single['messageText'], message);
    },
  );
}
