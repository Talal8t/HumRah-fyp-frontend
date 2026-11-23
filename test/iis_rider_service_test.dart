import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('Rider search, request and approval use IIS contracts', () async {
    final paths = <String>[];
    var rideStatus = 'InProgress';
    var bookingStatus = 'Confirmed';
    Map? savedRating;
    final api = HumrahApi(
      client: MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer test-token');
        paths.add(request.url.path);
        dynamic response;
        if (request.url.path.endsWith('/search')) {
          expect((jsonDecode(request.body) as Map)['seats'], 1);
          response = [
            {
              'rideId': 42,
              'departureAt': '2030-01-01T12:00:00Z',
              'availableSeats': 2,
            },
          ];
        } else if (request.url.path.endsWith('/requests')) {
          response = {'requestId': 7};
        } else if (request.url.path.endsWith('/approve')) {
          expect(jsonDecode(request.body), {
            'rideVersion': 'version',
            'routeId': 'route',
            'amount': 250,
          });
          response = {};
        } else if (request.url.path.endsWith('/ratings/bookings/8/mine')) {
          response = {
            'canRate': savedRating == null,
            'alreadyRated': savedRating != null,
            'myRating': savedRating,
          };
        } else if (request.url.path.endsWith('/ratings/bookings/8')) {
          expect(request.method, 'POST');
          savedRating = jsonDecode(request.body) as Map;
          response = savedRating;
        } else if (request.url.path.endsWith('/8/eta')) {
          response = {
            'nextStopSeconds': 180,
            'tracking': {
              'location': {'latitude': 33.6, 'longitude': 73, 'isStale': false},
            },
          };
        } else if (request.url.path.endsWith('/8/cancel')) {
          expect(request.method, 'POST');
          bookingStatus = 'Cancelled';
          response = {};
        } else if (request.url.path.endsWith('/42/7')) {
          response = {
            'requestStatus': 'Accepted',
            'rideStatus': rideStatus,
            'approvedFare': 250,
            'booking': {
              'bookingId': 8,
              'status': bookingStatus,
              'seatNumbers': [1],
              'lockedFare': 250,
            },
          };
        } else {
          response = {
            'rideVersion': 'version',
            'routeId': 'route',
            'amount': 250,
          };
        }
        return http.Response(jsonEncode(response), 200);
      }),
    )..token = 'test-token';
    final service = IisRiderRideService(api: api);
    addTearDown(service.dispose);
    final offers = await service.search(
      RiderSearch(
        pickup: const PlaceResult(
          address: 'Pickup',
          point: LatLng(33.5, 73),
          source: 'test',
        ),
        destination: const PlaceResult(
          address: 'Drop-off',
          point: LatLng(33.7, 73),
          source: 'test',
        ),
        seats: {},
        automaticSeat: true,
      ),
    );
    expect(offers.single.freeSeatCount, 2);
    final booking = await service.request(offers.single);
    final quote = await service.quote(booking);
    expect(booking.approvedFare, isNull);
    await service.approve(booking, quote);
    await service.refresh(booking);
    expect(booking.approvedFare, 250);
    expect(booking.stage, RiderBookingStage.waiting);
    expect(booking.bookingId, '8');
    expect(booking.assignedSeatNumbers, [1]);
    expect(booking.lockedFare, 250);
    expect(booking.driverPoint, const LatLng(33.6, 73));
    expect(booking.estimatedArrival, const Duration(minutes: 3));
    rideStatus = 'Published';
    await service.cancel(booking);
    expect(booking.stage, RiderBookingStage.cancelled);
    expect(booking.driverPoint, isNull);
    bookingStatus = 'Completed';
    rideStatus = 'Completed';
    await service.refresh(booking);
    await service.rate(booking, 5, 'Good trip', {'On time'});
    expect(booking.rating, 5);
    expect(booking.review, 'Good trip');
    expect(booking.feedback, {'On time'});
    expect(paths, [
      '/api/rider/rides/search',
      '/api/rides/42/requests',
      '/api/rides/42/requests/7/fare-quote',
      '/api/rides/42/requests/7/fare-quote/approve',
      '/api/rider/ride-history/42/7',
      '/api/bookings/8/eta',
      '/api/rides/42/bookings/8/cancel',
      '/api/rider/ride-history/42/7',
      '/api/rider/ride-history/42/7',
      '/api/ratings/bookings/8/mine',
      '/api/ratings/bookings/8',
      '/api/ratings/bookings/8/mine',
    ]);
  });

  test('saved routes use server IDs and refresh after each change', () async {
    Map<String, dynamic>? saved;
    final methods = <String>[];
    final api = HumrahApi(
      client: MockClient((request) async {
        methods.add('${request.method} ${request.url.path}');
        if (request.method == 'GET') {
          return http.Response(jsonEncode([?saved]), 200);
        }
        if (request.method == 'DELETE') {
          saved = null;
        } else {
          saved = {
            ...jsonDecode(request.body) as Map<String, dynamic>,
            'id': 12,
          };
        }
        return http.Response('', 204);
      }),
    )..token = 'test-token';
    final service = IisRiderRideService(api: api);
    addTearDown(service.dispose);

    const pickup = PlaceResult(
      address: 'Pickup',
      point: LatLng(33.5, 73),
      source: 'test',
    );
    const destination = PlaceResult(
      address: 'Destination',
      point: LatLng(33.7, 73),
      source: 'test',
    );
    await service.loadSavedRoutes();
    expect(service.savedRoutes, isEmpty);
    await service.saveRoute(
      const SavedRiderRoute(
        id: '',
        name: 'Home',
        pickup: pickup,
        destination: destination,
      ),
    );
    expect(service.savedRoutes.single.id, '12');
    expect(service.savedRoutes.single.pickup.point, pickup.point);
    await service.saveRoute(
      const SavedRiderRoute(
        id: '12',
        name: 'Work',
        pickup: pickup,
        destination: destination,
      ),
    );
    expect(service.savedRoutes.single.name, 'Work');
    await service.deleteRoute('12');
    expect(service.savedRoutes, isEmpty);
    expect(methods, [
      'GET /api/rider/saved-routes',
      'POST /api/rider/saved-routes',
      'GET /api/rider/saved-routes',
      'PUT /api/rider/saved-routes/12',
      'GET /api/rider/saved-routes',
      'DELETE /api/rider/saved-routes/12',
      'GET /api/rider/saved-routes',
    ]);
  });
}
