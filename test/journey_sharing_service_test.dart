import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/journey_sharing_service.dart';

// Fake login sirf tests ke liye.
class TestSharingSession extends SessionService {
  String? currentId = 'session-a';

  @override
  Future<String?> getSessionId() async => currentId;

  @override
  Future<String?> getToken() async => 'test-jwt';
}

void main() {
  late TestSharingSession session;
  late ApiService api;
  late JourneySharingService sharing;
  late List<http.Request> requests;
  late http.Response nextResponse;

  const createBody =
      '{"shareRideId":35,"expiresAt":"2026-12-06T16:00:00Z",'
      '"relativeUrl":"/journey-share#token=test-secret","notice":"LAN only"}';

  setUp(() {
    session = TestSharingSession();
    requests = [];
    nextResponse = http.Response(createBody, 200);
    api = ApiService(
      baseUrl: 'http://192.168.1.10:5285',
      client: MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/Auth/me') return http.Response('{}', 200);
        return nextResponse;
      }),
    );
    sharing = JourneySharingService(
      protectedApi: ProtectedApiService(api: api, session: session),
      expectedSessionId: 'session-a',
    );
  });

  tearDown(() => api.close());

  test('Create share uses actual DTO and preserves URL fragment', () async {
    final result = await sharing.createShare(
      rideId: 12,
      bookingId: 25,
      expiresMinutes: 60,
      includeOwnLocation: true,
    );
    expect(requests.map((r) => r.method), ['GET', 'POST']);
    expect(requests.last.url.path, '/api/safety/rides/12/shares');
    expect(requests.last.headers['authorization'], 'Bearer test-jwt');
    expect(jsonDecode(requests.last.body), {
      'bookingId': 25,
      'expiresMinutes': 60,
      'includeOwnLocation': true,
    });
    expect(
      result['shareUrl'],
      'http://192.168.1.10:5285/journey-share#token=test-secret',
    );
  });

  test('Driver booking optional and location opt-in', () async {
    await sharing.createShare(rideId: 12, expiresMinutes: 60);
    final body = jsonDecode(requests.last.body) as Map;
    expect(body['bookingId'], isNull);
    expect(body['includeOwnLocation'], false);
  });

  test('Invalid duration rejected before request', () async {
    await expectLater(
      sharing.createShare(rideId: 12, expiresMinutes: 1441),
      throwsArgumentError,
    );
    expect(requests, isEmpty);
  });

  test('List existing records without secret tokens', () async {
    nextResponse = http.Response(
      '[{"shareRideId":35,"rideShareId":12,"bookingId":25,'
      '"createdAt":"2026-12-06T15:00:00Z","expiresAt":"2026-12-06T16:00:00Z",'
      '"revokedAt":null,"includeOwnLocation":false}]',
      200,
    );
    final rows = await sharing.getMyShares();
    expect(requests.single.url.path, '/api/safety/shares');
    expect(rows.single['shareRideId'], 35);
    expect(rows.single.containsKey('relativeUrl'), false);
  });

  test('Revoke succeeds with empty HTTP 204 response', () async {
    nextResponse = http.Response('', 204);
    await sharing.revokeShare(35);
    expect(requests.last.method, 'DELETE');
    expect(requests.last.url.path, '/api/safety/shares/35');
  });

  test('Reject external or query-token URLs', () async {
    for (final url in [
      'https://other.example/journey-share#token=test-secret',
      '//other.example/journey-share#token=test-secret',
      '/journey-share?token=test-secret',
      '/journey-share#token=',
    ]) {
      nextResponse = http.Response(
        jsonEncode({
          'shareRideId': 35,
          'expiresAt': '2026-12-06T16:00:00Z',
          'relativeUrl': url,
          'notice': 'LAN only',
        }),
        200,
      );
      await expectLater(
        sharing.createShare(rideId: 12, expiresMinutes: 60),
        throwsA(isA<FormatException>()),
      );
    }
  });

  test('Uncertain create does not repeat POST', () async {
    nextResponse = http.Response('{}', 500);
    await expectLater(
      sharing.createShare(rideId: 12, expiresMinutes: 60),
      throwsA(
        isA<ApiResponseException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
    expect(requests.where((r) => r.method == 'POST').length, 1);
  });

  test('Old session blocks sharing access', () async {
    session.currentId = 'session-b';
    await expectLater(
      sharing.getMyShares(),
      throwsA(isA<SessionChangedException>()),
    );
    expect(requests, isEmpty);
  });
}
