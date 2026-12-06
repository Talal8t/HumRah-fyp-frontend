import 'dart:convert';

import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';

// Sirf automated test ke liye fake session. Real app secure storage use karegi.
class TestGroupSession extends SessionService {
  String? currentId = 'session-a';

  @override
  Future<String?> getSessionId() async => currentId;

  @override
  Future<String?> getToken() async => 'test-token';
}

void main() {
  late TestGroupSession session;
  late ApiService api;
  late GroupService groups;
  late List<http.Request> requests;
  late http.Response nextResponse;

  setUp(() {
    session = TestGroupSession();
    requests = [];
    nextResponse = http.Response('{}', 200);
    api = ApiService(
      baseUrl: 'http://localhost:5285',
      client: MockClient((request) async {
        requests.add(request);
        // Existing ProtectedApiService ka write preflight.
        if (request.url.path == '/api/Auth/me') {
          return http.Response('{}', 200);
        }
        return nextResponse;
      }),
    );
    groups = GroupService(
      protectedApi: ProtectedApiService(api: api, session: session),
      expectedSessionId: 'session-a',
    );
  });

  tearDown(() => api.close());

  test('Create group sends exact DTO and JWT', () async {
    nextResponse = http.Response('{"groupId":1,"canManage":true}', 200);
    final result = await groups.createGroup(
      groupName: '  BIIT Students  ',
      description: 'Daily commute',
    );
    expect(result['groupId'], 1);
    expect(requests.map((r) => r.method), ['GET', 'POST']);
    expect(requests.last.url.path, '/api/groups');
    expect(requests.last.headers['authorization'], 'Bearer test-token');
    expect(jsonDecode(requests.last.body), {
      'groupName': 'BIIT Students',
      'description': 'Daily commute',
    });
  });

  test('Route sends ordered stops and latitude/longitude DTOs', () async {
    await groups.createRoute(
      groupId: 1,
      routeName: 'Campus route',
      origin: 'A',
      destination: 'B',
      pickup: const LatLng(33.6, 73.0),
      dropOff: const LatLng(33.7, 73.1),
      stops: const [Stopover(name: 'Stop A', point: LatLng(33.65, 73.05))],
    );
    final data = jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(requests.last.url.path, '/api/groups/1/routes');
    expect(data['pickup'], {'latitude': 33.6, 'longitude': 73.0});
    expect(data['stops'], [
      {
        'locationName': 'Stop A',
        'location': {'latitude': 33.65, 'longitude': 73.05},
      },
    ]);
  });

  test('Schedule sends date-only and PKT time-only fields', () async {
    final day = DateTime.now().toUtc().add(const Duration(days: 2, hours: 5));
    await groups.createSchedule(
      groupId: 1,
      groupRouteId: 2,
      daysOfWeekMask: 31,
      departureTime: const TimeOfDay(hour: 8, minute: 30),
      windowStartTime: const TimeOfDay(hour: 8, minute: 0),
      windowEndTime: const TimeOfDay(hour: 9, minute: 0),
      effectiveFrom: day,
    );
    final data = jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(data['departureTime'], '08:30:00');
    expect(data['daysOfWeekMask'], 31);
    expect(data['effectiveFrom'], day.toIso8601String().split('T').first);
    expect(data['effectiveUntil'], isNull);
  });

  test('NoContent leave operation does not decode empty JSON', () async {
    nextResponse = http.Response('', 204);
    await groups.leaveGroup(1);
    expect(requests.last.method, 'POST');
    expect(requests.last.url.path, '/api/groups/1/leave');
  });

  test('Backend conflicts retain status and message', () async {
    nextResponse = http.Response('{"message":"Invite already sent."}', 409);
    await expectLater(
      groups.inviteUser(groupId: 1, receiverUserId: 2),
      throwsA(
        isA<ApiResponseException>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.message, 'message', 'Invite already sent.'),
      ),
    );
    expect(requests.where((r) => r.method == 'POST').length, 1);
  });

  test('Changed session blocks old screen request before HTTP', () async {
    session.currentId = 'session-b';
    await expectLater(
      groups.getMyGroups(),
      throwsA(isA<SessionChangedException>()),
    );
    expect(requests, isEmpty);
  });
}
