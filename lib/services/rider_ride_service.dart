import 'package:fyp/services/humrah_api.dart';
import 'package:flutter/foundation.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:latlong2/latlong.dart';

// ASP.NET endpoints aane par isi boundary ki implementation replace hogi.
abstract class RiderRideService extends ChangeNotifier {
  List<RiderBooking> get bookings;
  List<SavedRiderRoute> get savedRoutes;
  Set<String> get preferences;
  bool get hasCurrentBooking;
  Future<List<RiderOffer>> search(RiderSearch search);
  Future<RiderBooking> request(RiderOffer offer);
  Future<void> cancel(RiderBooking booking);
  Future<void> rate(
    RiderBooking booking,
    int score,
    String review,
    Set<String> tags,
  );
  Future<void> loadSavedRoutes();
  Future<void> saveRoute(SavedRiderRoute route);
  Future<void> deleteRoute(String id);
  void savePreferences(Set<String> preferences);
}

class MockRiderRideService extends RiderRideService {
  static final MockRiderRideService instance = MockRiderRideService();
  static const locations = [
    PlaceResult(
      address: 'Saddar, Rawalpindi',
      point: LatLng(33.5973, 73.0479),
      source: 'Sample location',
    ),
    PlaceResult(
      address: 'Faizabad',
      point: LatLng(33.6506, 73.0843),
      source: 'Sample location',
    ),
    PlaceResult(
      address: 'Zero Point, Islamabad',
      point: LatLng(33.6751, 73.0515),
      source: 'Sample location',
    ),
    PlaceResult(
      address: 'Blue Area, Islamabad',
      point: LatLng(33.7180, 73.0690),
      source: 'Sample location',
    ),
    PlaceResult(
      address: 'COMSATS Islamabad',
      point: LatLng(33.6518, 73.1566),
      source: 'Sample location',
    ),
    PlaceResult(
      address: 'I-8 Markaz, Islamabad',
      point: LatLng(33.6688, 73.0747),
      source: 'Sample location',
    ),
  ];
  final Duration delay;
  final DateTime Function() clock;
  final List<RiderBooking> _bookings = [];
  final List<SavedRiderRoute> _savedRoutes = [];
  Set<String> _preferences = {};
  bool failNextSearch = false;
  bool failNextRequest = false;
  int _sequence = 0;
  bool _requesting = false;
  MockRiderRideService({
    this.delay = const Duration(milliseconds: 450),
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  void clear() {
    _bookings.clear();
    _savedRoutes.clear();
    notifyListeners();
  }

  @override
  List<RiderBooking> get bookings => List.unmodifiable(_bookings);
  @override
  List<SavedRiderRoute> get savedRoutes => List.unmodifiable(_savedRoutes);
  @override
  Set<String> get preferences => Set.unmodifiable(_preferences);
  @override
  bool get hasCurrentBooking => _bookings.any((b) => b.isCurrent);

  @override
  Future<List<RiderOffer>> search(RiderSearch search) async {
    final error = search.validationError(clock());
    if (error != null) throw ArgumentError(error);
    await Future<void>.delayed(delay);
    if (failNextSearch) {
      failNextSearch = false;
      throw StateError('Sample search failed. Please try again.');
    }
    // Sirf defined sample corridor match hoga; arbitrary road matching ka dawa nahi.
    final from = locations.indexWhere((p) => p.point == search.pickup.point);
    final to = locations.indexWhere((p) => p.point == search.destination.point);
    if (from < 0 || to < 0 || from >= to) return [];
    final departure =
        search.departure ?? clock().add(const Duration(minutes: 10));
    final offers = [
      RiderOffer(
        id: 'DEMO-AHMED',
        preferences: const {
          'Quiet ride',
          'No smoking',
          'Air conditioning',
          'Daily commute',
          'Work',
          'Flexible pickup',
        },
        maxLuggageBags: 2,
        driverName: 'Ahmed Khan',
        initials: 'AK',
        rating: 4.8,
        vehicle: 'Toyota Corolla · White',
        plate: 'ABC-123',
        availableSeats: {SeatPosition.frontPassenger, SeatPosition.rearLeft},
        departure: departure,
        contributionPkr: 250,
        routeMatch: 92,
        search: search,
      ),
      RiderOffer(
        id: 'DEMO-BILAL',
        preferences: const {
          'Conversation okay',
          'No smoking',
          'Air conditioning',
          'University',
          'Flexible pickup',
        },
        maxLuggageBags: 1,
        driverName: 'Bilal Ahmed',
        initials: 'BA',
        rating: 4.9,
        vehicle: 'Honda City · Silver',
        plate: 'ICT-456',
        availableSeats: {
          SeatPosition.rearLeft,
          SeatPosition.rearMiddle,
          SeatPosition.rearRight,
        },
        departure: departure.add(const Duration(minutes: 15)),
        contributionPkr: 220,
        routeMatch: 88,
        search: search,
      ),
      RiderOffer(
        id: 'DEMO-USMAN',
        preferences: const {
          'Quiet ride',
          'No smoking',
          'City-to-city',
          'Weekend travel',
        },
        maxLuggageBags: 0,
        driverName: 'Usman Ali',
        initials: 'UA',
        rating: 4.7,
        vehicle: 'Suzuki Alto · White',
        plate: 'RIL-789',
        availableSeats: {SeatPosition.frontPassenger},
        departure: departure.add(const Duration(minutes: 25)),
        contributionPkr: 200,
        routeMatch: 84,
        search: search,
      ),
    ];
    const labels = {
      'Prefer quiet rides': 'Quiet ride',
      'Prefer conversation': 'Conversation okay',
      'Prefer non-smoking': 'No smoking',
      'Prefer AC': 'Air conditioning',
      'Flexible pickup': 'Flexible pickup',
    };
    final requiredPreferences = _preferences.map((p) => labels[p] ?? p).toSet();
    return offers
        .where(
          (o) =>
              o.availableSeats.containsAll(search.seats) &&
              o.maxLuggageBags >= search.luggageBags &&
              o.preferences.containsAll(requiredPreferences),
        )
        .toList();
  }

  @override
  Future<RiderBooking> request(RiderOffer offer) async {
    final existing = _bookings.where(
      (b) => b.offer.id == offer.id && b.isCurrent,
    );
    if (existing.isNotEmpty) return existing.first;
    if (_requesting || hasCurrentBooking) {
      throw StateError('Finish or cancel your current request first.');
    }
    final error = offer.search.validationError(clock());
    if (error != null) throw ArgumentError(error);
    if (!offer.availableSeats.containsAll(offer.search.seats)) {
      throw StateError('Selected seats are no longer available.');
    }
    if (!offer.departure.isAfter(clock())) {
      throw StateError('This departure has passed. Search again.');
    }
    _requesting = true;
    try {
      await Future<void>.delayed(delay);
      if (failNextRequest) {
        failNextRequest = false;
        throw StateError('Sample request failed. Please retry.');
      }
      final booking = RiderBooking(
        requestId: 'DEMO-REQUEST-${++_sequence}',
        offer: offer,
        requestedAt: clock(),
      );
      _bookings.add(booking);
      notifyListeners();
      return booking;
    } finally {
      _requesting = false;
    }
  }

  void simulateDriverResponse(RiderBooking booking, RiderBookingStage result) {
    _requireOwned(booking);
    if (booking.stage != RiderBookingStage.pending ||
        !{
          RiderBookingStage.waiting,
          RiderBookingStage.declined,
          RiderBookingStage.expired,
        }.contains(result)) {
      throw StateError('This request has already ended.');
    }
    booking.stage = result;
    if (result == RiderBookingStage.waiting) {
      booking.bookingId = booking.requestId.replaceFirst('REQUEST', 'BOOKING');
      booking.driverPoint = booking.offer.search.pickup.point;
      booking.lastLocationUpdate = clock();
    }
    notifyListeners();
  }

  void simulateNextStage(RiderBooking booking) {
    _requireOwned(booking);
    const stages = [
      RiderBookingStage.waiting,
      RiderBookingStage.approaching,
      RiderBookingStage.arrivedAtPickup,
      RiderBookingStage.onboard,
      RiderBookingStage.active,
      RiderBookingStage.approachingDropoff,
      RiderBookingStage.arrivedAtDropoff,
      RiderBookingStage.completed,
    ];
    final current = stages.indexOf(booking.stage);
    if (current < 0 || current == stages.length - 1) {
      throw StateError('No next journey stage.');
    }
    booking.stage = stages[current + 1];
    if (booking.stage == RiderBookingStage.completed) {
      booking.completedAt = clock();
    }
    advanceSamplePosition(booking);
  }

  void simulateEndedBooking(RiderBooking booking, RiderBookingStage result) {
    _requireOwned(booking);
    if (!{
      RiderBookingStage.waiting,
      RiderBookingStage.approaching,
      RiderBookingStage.arrivedAtPickup,
    }.contains(booking.stage)) {
      throw StateError('This booking cannot end before pickup now.');
    }
    if (result != RiderBookingStage.driverCancelled &&
        result != RiderBookingStage.missed) {
      throw ArgumentError('Invalid sample outcome.');
    }
    if (result == RiderBookingStage.missed &&
        booking.stage != RiderBookingStage.arrivedAtPickup) {
      throw StateError('Driver has not arrived at pickup.');
    }
    booking.stage = result;
    notifyListeners();
  }

  // Predetermined sample coordinates hain, GPS ya real road geometry nahi.
  List<LatLng> sampleRoute(RiderBooking booking) => [
    booking.offer.search.pickup.point,
    const LatLng(33.6506, 73.0843),
    const LatLng(33.6751, 73.0515),
    booking.offer.search.destination.point,
  ];
  void advanceSamplePosition(RiderBooking booking) {
    _requireOwned(booking);
    if (!{
      RiderBookingStage.waiting,
      RiderBookingStage.approaching,
      RiderBookingStage.arrivedAtPickup,
      RiderBookingStage.onboard,
      RiderBookingStage.active,
      RiderBookingStage.approachingDropoff,
      RiderBookingStage.arrivedAtDropoff,
      RiderBookingStage.completed,
    }.contains(booking.stage)) {
      return;
    }
    final route = sampleRoute(booking);
    booking.driverPoint = route[booking.sampleStep % route.length];
    booking.sampleStep++;
    booking.lastLocationUpdate = clock();
    notifyListeners();
  }

  void _requireOwned(RiderBooking booking) {
    if (!_bookings.contains(booking)) throw StateError('Unknown request.');
  }

  @override
  Future<void> cancel(RiderBooking booking) async {
    _requireOwned(booking);
    if (!{
      RiderBookingStage.pending,
      RiderBookingStage.waiting,
      RiderBookingStage.approaching,
      RiderBookingStage.arrivedAtPickup,
    }.contains(booking.stage)) {
      throw StateError('This ride cannot be cancelled at this stage.');
    }
    await Future<void>.delayed(delay);
    // Delay ke dauran driver update aaye to state dobara validate karo.
    if (!{
      RiderBookingStage.pending,
      RiderBookingStage.waiting,
      RiderBookingStage.approaching,
      RiderBookingStage.arrivedAtPickup,
    }.contains(booking.stage)) {
      throw StateError('Ride status changed. Please refresh.');
    }
    booking.stage = RiderBookingStage.cancelled;
    notifyListeners();
  }

  @override
  Future<void> rate(
    RiderBooking booking,
    int score,
    String review,
    Set<String> tags,
  ) async {
    _requireOwned(booking);
    if (booking.stage != RiderBookingStage.completed ||
        score < 1 ||
        score > 5 ||
        review.length > 500) {
      throw ArgumentError('Choose 1–5 stars after completing your ride.');
    }
    await Future<void>.delayed(delay);
    booking.rating = score;
    booking.review = review.trim();
    booking.feedback = Set.of(tags);
    notifyListeners();
  }

  @override
  Future<void> loadSavedRoutes() async {}

  @override
  Future<void> saveRoute(SavedRiderRoute route) async {
    if (route.pickup.point == route.destination.point) {
      throw ArgumentError('Pickup and destination must differ.');
    }
    final index = _savedRoutes.indexWhere((r) => r.id == route.id);
    if (index < 0) {
      _savedRoutes.add(route);
    } else {
      _savedRoutes[index] = route;
    }
    notifyListeners();
  }

  @override
  Future<void> deleteRoute(String id) async {
    _savedRoutes.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  @override
  void savePreferences(Set<String> preferences) {
    _preferences = Set.of(preferences);
    notifyListeners();
  }
}

class IisRiderRideService extends RiderRideService {
  static final instance = IisRiderRideService();
  final HumrahApi _api;
  IisRiderRideService({HumrahApi? api}) : _api = api ?? HumrahApi.instance;

  final _bookings = <RiderBooking>[];

  @override
  List<RiderBooking> get bookings => List.unmodifiable(_bookings);
  @override
  bool get hasCurrentBooking => _bookings.any((booking) => booking.isCurrent);
  @override
  List<SavedRiderRoute> get savedRoutes => List.unmodifiable(_savedRoutes);
  final _savedRoutes = <SavedRiderRoute>[];
  @override
  Set<String> get preferences => {};

  void clear() {
    _bookings.clear();
    _savedRoutes.clear();
    notifyListeners();
  }

  Map<String, double> _point(PlaceResult place) => {
    'latitude': place.point.latitude,
    'longitude': place.point.longitude,
  };

  @override
  Future<List<RiderOffer>> search(RiderSearch search) async {
    final from = search.departure ?? DateTime.now();
    final data = await _api.request(
      'POST',
      '/api/rider/rides/search',
      body: {
        'pickup': _point(search.pickup),
        'dropoff': _point(search.destination),
        'departureFrom': from.toUtc().toIso8601String(),
        'departureTo': from
            .add(const Duration(hours: 6))
            .toUtc()
            .toIso8601String(),
        'seats': search.automaticSeat ? 1 : search.seats.length,
        'luggageBags': search.luggageBags,
      },
    ) as List;
    return [
      for (final ride in data.cast<Map<String, dynamic>>())
        RiderOffer(
          id: ride['rideId'].toString(),
          driverName: 'Ride #${ride['rideId']}',
          initials: 'R',
          rating: 0,
          vehicle: 'Vehicle details unavailable',
          plate: '',
          availableSeats: {},
          departure: DateTime.parse(ride['departureAt'] as String).toLocal(),
          contributionPkr: 0,
          routeMatch: 0,
          search: search,
          maxLuggageBags: search.luggageBags,
          isServerOffer: true,
          freeSeatCount: ride['availableSeats'] as int,
        ),
    ];
  }

  @override
  Future<RiderBooking> request(RiderOffer offer) async {
    if (hasCurrentBooking) {
      throw const ApiException('You already have an active request.');
    }
    final search = offer.search;
    final data = await _api.request(
      'POST',
      '/api/rides/${offer.id}/requests',
      body: {
        'pickup': {
          'name': search.pickup.address,
          'point': _point(search.pickup),
        },
        'dropoff': {
          'name': search.destination.address,
          'point': _point(search.destination),
        },
        'seats': search.automaticSeat ? 1 : search.seats.length,
        'luggageBags': search.luggageBags,
      },
    ) as Map;
    final booking = RiderBooking(
      requestId: data['requestId'].toString(),
      offer: offer,
      requestedAt: DateTime.now(),
    );
    _bookings.add(booking);
    notifyListeners();
    return booking;
  }

  String _path(RiderBooking booking) =>
      '/api/rides/${booking.offer.id}/requests/${booking.requestId}';

  Future<Map<String, dynamic>> quote(RiderBooking booking) async =>
      await _api.request('POST', '${_path(booking)}/fare-quote')
          as Map<String, dynamic>;

  Future<void> approve(RiderBooking booking, Map<String, dynamic> quote) async {
    await _api.request(
      'POST',
      '${_path(booking)}/fare-quote/approve',
      body: {
        'rideVersion': quote['rideVersion'],
        'routeId': quote['routeId'],
        'amount': quote['amount'],
      },
    );
    booking.approvedFare = (quote['amount'] as num).toDouble();
    notifyListeners();
  }

  DateTime? _utc(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value.endsWith('Z') ? value : '${value}Z')
        ?.toLocal();
  }

  void _applySnapshot(RiderBooking booking, Map data) {
    final confirmed = data['booking'] as Map?;
    booking.bookingId = confirmed?['bookingId']?.toString();
    booking.rideStatus = data['rideStatus'] as String?;
    booking.approvedFare = (data['approvedFare'] as num?)?.toDouble();
    booking.lockedFare = (confirmed?['lockedFare'] as num?)?.toDouble();
    booking.finalFare = (confirmed?['finalFare'] as num?)?.toDouble();
    booking.assignedSeatNumbers = (confirmed?['seatNumbers'] as List? ?? [])
        .whereType<int>()
        .toList();
    booking.completedAt = _utc(confirmed?['dropoffTime']);
    booking.stage = switch (confirmed?['status'] ?? data['requestStatus']) {
      'Confirmed' || 'Accepted' => RiderBookingStage.waiting,
      'PickupArrived' => RiderBookingStage.arrivedAtPickup,
      'Onboard' => RiderBookingStage.onboard,
      'Completed' => RiderBookingStage.completed,
      'Rejected' => RiderBookingStage.declined,
      'Withdrawn' || 'Cancelled' => RiderBookingStage.cancelled,
      _ => RiderBookingStage.pending,
    };
  }

  Future<void> loadHistory() async {
    final token = _api.token;
    final data = await _api.request('GET', '/api/rider/ride-history') as List;
    if (token != _api.token) return;
    for (final row in data.cast<Map<String, dynamic>>()) {
      final id = row['requestId'].toString();
      final matches = _bookings.where((item) => item.requestId == id);
      if (matches.isNotEmpty) {
        _applySnapshot(matches.first, row);
        continue;
      }
      final pickupLat = row['pickupLatitude'] as num?;
      final pickupLon = row['pickupLongitude'] as num?;
      final dropoffLat = row['dropoffLatitude'] as num?;
      final dropoffLon = row['dropoffLongitude'] as num?;
      final requestedAt = _utc(row['requestedAt']);
      final departure = _utc(row['departureAt']);
      if (pickupLat == null ||
          pickupLon == null ||
          dropoffLat == null ||
          dropoffLon == null ||
          requestedAt == null ||
          departure == null) {
        continue;
      }

      final search = RiderSearch(
        pickup: PlaceResult(
          address: row['pickup'] as String? ?? '',
          point: LatLng(pickupLat.toDouble(), pickupLon.toDouble()),
          source: 'IIS',
        ),
        destination: PlaceResult(
          address: row['dropoff'] as String? ?? '',
          point: LatLng(dropoffLat.toDouble(), dropoffLon.toDouble()),
          source: 'IIS',
        ),
        seats: {},
        automaticSeat: true,
        luggageBags: row['luggageBags'] as int? ?? 0,
      );
      final booking = RiderBooking(
        requestId: id,
        requestedAt: requestedAt,
        offer: RiderOffer(
          id: row['rideShareId'].toString(),
          driverName: row['driverName'] as String? ?? 'Driver',
          initials: 'D',
          rating: 0,
          vehicle: 'Vehicle details unavailable',
          plate: '',
          availableSeats: {},
          departure: departure,
          contributionPkr: 0,
          routeMatch: 0,
          search: search,
          isServerOffer: true,
        ),
      );
      _applySnapshot(booking, row);
      _bookings.add(booking);
    }
    _bookings.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    notifyListeners();
  }

  Future<void> refresh(RiderBooking booking) async {
    final token = _api.token;
    final data = await _api.request(
      'GET',
      '/api/rider/ride-history/${booking.offer.id}/${booking.requestId}',
    ) as Map;
    if (token != _api.token) return;
    _applySnapshot(booking, data);
    // Server stale fix de to marker aur ETA clear rakho.
    booking.driverPoint = null;
    booking.lastLocationUpdate = null;
    booking.estimatedArrival = null;
    final id = booking.bookingId;
    if (id != null &&
        !booking.stage.isTerminal &&
        data['rideStatus'] == 'InProgress') {
      try {
        final eta = await _api.request('GET', '/api/bookings/$id/eta') as Map;
        if (token != _api.token) return;
        final tracking = eta['tracking'] as Map?;
        final location = tracking?['location'] as Map?;
        final lat = location?['latitude'] as num?;
        final lon = location?['longitude'] as num?;
        if (location?['isStale'] == false && lat != null && lon != null) {
          booking.driverPoint = LatLng(lat.toDouble(), lon.toDouble());
          final captured = location?['capturedAt'] as String?;
          booking.lastLocationUpdate = captured == null
              ? null
              : DateTime.tryParse(captured)?.toLocal();
        }
        final seconds = eta['nextStopSeconds'] as num?;
        if (seconds != null) {
          booking.estimatedArrival = Duration(seconds: seconds.round());
        }
      } on ApiException {
        // Booking state valid hai. Tracking abhi available nahi hai.
      }
    }
    notifyListeners();
  }

  @override
  Future<void> cancel(RiderBooking booking) async {
    final id = booking.bookingId;
    if (booking.stage != RiderBookingStage.pending && id == null) {
      throw const ApiException(
        'Cancellation needs a booking ID from the server.',
      );
    }
    await _api.request(
      'POST',
      id == null
          ? '${_path(booking)}/withdraw'
          : '/api/rides/${booking.offer.id}/bookings/$id/cancel',
    );
    await refresh(booking);
  }

  @override
  Future<void> rate(
    RiderBooking booking,
    int score,
    String review,
    Set<String> tags,
  ) async {
    final id = booking.bookingId;
    if (id == null || booking.stage != RiderBookingStage.completed) {
      throw const ApiException('Rating requires a completed booking.');
    }
    final token = _api.token;
    final path = '/api/ratings/bookings/$id';
    var status = await _api.request('GET', '$path/mine') as Map;
    if (token != _api.token) return;
    if (status['alreadyRated'] != true) {
      if (status['canRate'] != true) {
        throw const ApiException('This booking is not eligible for rating.');
      }
      await _api.request(
        'POST',
        path,
        body: {
          'score': score,
          'reviewText': review.trim(),
          'feedbackTags': tags.toList(),
        },
      );
      if (token != _api.token) return;
      // Rating ko saved tab dikhao jab server se wapas mil jaye.
      status = await _api.request('GET', '$path/mine') as Map;
    }
    if (token != _api.token) return;
    final saved = status['myRating'] as Map?;
    if (saved == null) {
      throw const ApiException('The saved rating could not be loaded.');
    }
    booking.rating = saved['score'] as int?;
    booking.review = saved['reviewText'] as String? ?? '';
    booking.feedback = (saved['feedbackTags'] as List? ?? [])
        .cast<String>()
        .toSet();
    notifyListeners();
  }

  @override
  Future<void> loadSavedRoutes() async {
    final token = _api.token;
    final rows = await _api.request('GET', '/api/rider/saved-routes') as List;
    if (token != _api.token) return;

    PlaceResult place(Map row) => PlaceResult(
      address: row['address'] as String,
      point: LatLng(
        (row['latitude'] as num).toDouble(),
        (row['longitude'] as num).toDouble(),
      ),
      source: 'IIS',
    );

    final routes = [
      for (final row in rows.cast<Map>())
        SavedRiderRoute(
          id: row['id'].toString(),
          name: row['name'] as String? ?? '',
          pickup: place(row['pickup'] as Map),
          destination: place(row['destination'] as Map),
        ),
    ];
    _savedRoutes
      ..clear()
      ..addAll(routes);
    notifyListeners();
  }

  @override
  Future<void> saveRoute(SavedRiderRoute route) async {
    final id = int.tryParse(route.id);
    Map<String, Object> place(PlaceResult result) => {
      'address': result.address,
      'latitude': result.point.latitude,
      'longitude': result.point.longitude,
    };
    await _api.request(
      id == null ? 'POST' : 'PUT',
      id == null ? '/api/rider/saved-routes' : '/api/rider/saved-routes/$id',
      body: {
        'name': route.name,
        'pickup': place(route.pickup),
        'destination': place(route.destination),
      },
    );
    // List ko server ke saved records se dobara refresh karo.
    await loadSavedRoutes();
  }

  @override
  Future<void> deleteRoute(String id) async {
    await _api.request('DELETE', '/api/rider/saved-routes/$id');
    await loadSavedRoutes();
  }

  @override
  void savePreferences(Set<String> preferences) =>
      throw const ApiException('Use the account preferences screen.');
}
