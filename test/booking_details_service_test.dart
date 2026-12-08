import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/booking_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';

// Fake session sirf automated tests ke liye hai.
class TestBookingSession extends SessionService {
  String? currentId = 'session-a';

  @override
  Future<String?> getSessionId() async => currentId;

  @override
  Future<String?> getToken() async => 'test-jwt';

  @override
  Future<SessionStatus> refreshSession(
    ApiService api,
    String rejectedToken,
  ) async {
    currentId = null;
    return SessionStatus.signedOut;
  }
}

void main() {
  late TestBookingSession session;
  late ApiService api;
  late BookingService service;
  late List<http.Request> requests;
  late http.Response nextResponse;
  late bool changeSession;
  late bool failConnection;

  // Actual DTO shape; values sirf test fixtures hain.
  final booking = <String, dynamic>{
    'bookingId': 25,
    'requestId': 10,
    'rideShareId': 12,
    'tripPlanId': 15,
    'driverUserId': 2,
    'riderUserId': 3,
    'bookingStatus': 'Confirmed',
    'pickupLocation': 'Pickup',
    'dropoffLocation': 'Destination',
    'confirmedAt': '2026-12-06T12:00:00Z',
    'scheduledPickupAt': '2026-12-07T03:00:00Z',
    'pickupTime': null,
    'dropoffTime': null,
    'seatNumbers': [1, 2],
    'preferenceAgreement': {'1': true, '2': false},
    'estimatedAmount': 125.50,
    'maximumAcceptedAmount': 150,
    'lockedAmount': 140,
    'currentAmount': null,
    'finalAmount': null,
    'calculationStatus': 'Locked',
    'currency': 'PKR',
    'canCancel': true,
  };

  setUp(() {
    session = TestBookingSession();
    requests = [];
    changeSession = false;
    failConnection = false;
    nextResponse = http.Response(jsonEncode(booking), 200);
    api = ApiService(
      baseUrl: 'http://127.0.0.1:5285',
      client: MockClient((request) async {
        requests.add(request);
        if (changeSession) session.currentId = 'session-b';
        if (failConnection) throw http.ClientException('Connection failed');
        return nextResponse;
      }),
    );
    service = BookingService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );
  });

  tearDown(() => api.close());

  Future<Map<String, dynamic>> readBooking() =>
      service.getBookingById(25, expectedSessionId: 'session-a');

  test('Individual booking sends exact authenticated GET', () async {
    final result = await readBooking();
    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/api/bookings/25');
    expect(requests.single.url.query, isEmpty);
    expect(requests.single.headers['authorization'], 'Bearer test-jwt');
    expect(result, booking);
  });

  test('Nullable fare and times remain null', () async {
    final result = await readBooking();
    expect(result['finalAmount'], isNull);
    expect(result['currentAmount'], isNull);
    expect(result['pickupTime'], isNull);
    expect(result['estimatedAmount'], 125.50);
    expect(result['preferenceAgreement'], {'1': true, '2': false});
  });

  test('Released seat list is not replaced with invented seats', () async {
    nextResponse = http.Response(
      jsonEncode({
        ...booking,
        'bookingStatus': 'Cancelled',
        'seatNumbers': <int>[],
        'canCancel': false,
      }),
      200,
    );
    final result = await readBooking();
    expect(result['seatNumbers'], isEmpty);
    expect(result['canCancel'], false);
  });

  test('Invalid booking ID blocked before HTTP', () async {
    for (final id in [0, -1, 2147483648]) {
      await expectLater(
        service.getBookingById(id, expectedSessionId: 'session-a'),
        throwsArgumentError,
      );
    }
    expect(requests, isEmpty);
  });

  test('Reject malformed JSON and mismatched booking identity', () async {
    for (final body in [
      'not json',
      '[]',
      '{}',
      jsonEncode({...booking, 'bookingId': 26}),
    ]) {
      nextResponse = http.Response(body, 200);
      await expectLater(readBooking(), throwsA(isA<FormatException>()));
    }
  });

  test('HTTP errors retain status for unavailable or retry UI', () async {
    for (final status in [403, 404, 409, 503]) {
      nextResponse = http.Response('{}', status);
      await expectLater(
        readBooking(),
        throwsA(
          isA<ApiResponseException>().having(
            (e) => e.statusCode,
            'statusCode',
            status,
          ),
        ),
      );
    }
  });

  test('Expired session cannot return private booking', () async {
    nextResponse = http.Response('{}', 401);
    await expectLater(readBooking(), throwsA(isA<SessionChangedException>()));
    expect(requests.length, 1);
  });

  test('Old screen session blocks GET before network', () async {
    session.currentId = 'session-b';
    await expectLater(readBooking(), throwsA(isA<SessionChangedException>()));
    expect(requests, isEmpty);
  });

  test('Session change during GET discards response', () async {
    changeSession = true;
    await expectLater(readBooking(), throwsA(isA<SessionChangedException>()));
    expect(requests.length, 1);
  });

  test('Connection failure does not fabricate booking details', () async {
    failConnection = true;
    await expectLater(readBooking(), throwsA(anything));
    expect(requests.length, 1);
  });

  test('Existing list method retains ride filtering', () async {
    nextResponse = http.Response(
      jsonEncode([
        booking,
        {...booking, 'bookingId': 26, 'rideShareId': 99},
      ]),
      200,
    );
    final result = await service.getRideBookings(12);
    expect(requests.single.url.path, '/api/bookings');
    expect(result.single['bookingId'], 25);
  });
}
