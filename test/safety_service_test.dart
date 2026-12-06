import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/safety_service.dart';

// Yeh fake session sirf tests ke liye hai.
class TestSafetySession extends SessionService {
  String? currentId = 'session-a';

  @override
  Future<String?> getSessionId() async => currentId;

  @override
  Future<String?> getToken() async => 'test-token';
}

void main() {
  late TestSafetySession session;
  late ApiService api;
  late SafetyService safety;
  late List<http.Request> requests;
  late http.Response nextResponse;
  const eventId = '00000000-0000-4000-8000-000000000001';
  const sosBody =
      '{"eventId":10,"emergencyServicesContacted":false,'
      '"contacts":[],"notice":"Emergency services were not contacted."}';

  setUp(() {
    session = TestSafetySession();
    requests = [];
    nextResponse = http.Response(sosBody, 200);
    api = ApiService(
      baseUrl: 'http://localhost:5285',
      client: MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/Auth/me') {
          return http.Response('{}', 200);
        }
        return nextResponse;
      }),
    );
    safety = SafetyService(
      protectedApi: ProtectedApiService(api: api, session: session),
      expectedSessionId: 'session-a',
    );
  });

  tearDown(() => api.close());

  test('Generate valid version four UUIDs', () {
    final id = safety.newEventId();
    expect(
      id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(safety.newEventId(), isNot(id));
  });

  test('SOS sends exact DTO and returns actual dispatch flag', () async {
    final result = await safety.sendSos(
      rideId: 1,
      bookingId: 2,
      clientEventId: eventId,
      note: '  Test note  ',
      latitude: 33.6,
      longitude: 73.05,
    );
    expect(requests.map((r) => r.method), ['GET', 'POST']);
    expect(requests.last.url.path, '/api/safety/rides/1/sos');
    expect(requests.last.headers['authorization'], 'Bearer test-token');
    expect(jsonDecode(requests.last.body), {
      'clientEventId': eventId,
      'bookingId': 2,
      'note': 'Test note',
      'latitude': 33.6,
      'longitude': 73.05,
    });
    expect(result['eventId'], 10);
    expect(result['emergencyServicesContacted'], false);
  });

  test('SOS permits missing location and optional booking ID', () async {
    await safety.sendSos(rideId: 1, clientEventId: eventId);
    final data = jsonDecode(requests.last.body) as Map;
    expect(data['bookingId'], isNull);
    expect(data['latitude'], isNull);
    expect(data['longitude'], isNull);
  });

  test('Invalid coordinates rejected before HTTP', () async {
    await expectLater(
      safety.sendSos(rideId: 1, clientEventId: eventId, latitude: 33.6),
      throwsArgumentError,
    );
    expect(requests, isEmpty);
  });

  test('Report issue uses exact DTO', () async {
    nextResponse = http.Response('{"reportId":5,"status":"Pending"}', 200);
    final data = await safety.reportIssue(
      rideId: 1,
      bookingId: 2,
      title: ' Test title ',
      description: ' Test description ',
    );
    expect(requests.last.url.path, '/api/safety/rides/1/issues');
    expect(jsonDecode(requests.last.body), {
      'bookingId': 2,
      'title': 'Test title',
      'description': 'Test description',
    });
    expect(data['reportId'], 5);
  });

  test('History uses authenticated GET without user ID', () async {
    nextResponse = http.Response(
      '[{"reportId":5,"reportStatus":"Pending"}]',
      200,
    );
    final rows = await safety.getMyIssues();
    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/api/safety/issues');
    expect(rows.single['reportId'], 5);
  });

  test('Uncertain server error does not repeat write', () async {
    nextResponse = http.Response('{}', 500);
    await expectLater(
      safety.reportIssue(rideId: 1, title: 'Test', description: 'Example'),
      throwsA(
        isA<ApiResponseException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
    expect(requests.where((r) => r.method == 'POST').length, 1);
  });

  test('Changed session blocks old screen request', () async {
    session.currentId = 'session-b';
    await expectLater(
      safety.getMyIssues(),
      throwsA(isA<SessionChangedException>()),
    );
    expect(requests, isEmpty);
  });

  test('Malformed SOS response is not treated as successful', () async {
    nextResponse = http.Response('{"eventId":1}', 200);
    await expectLater(
      safety.sendSos(rideId: 1, clientEventId: eventId),
      throwsA(isA<FormatException>()),
    );
    expect(requests.where((r) => r.method == 'POST').length, 1);
  });
}
