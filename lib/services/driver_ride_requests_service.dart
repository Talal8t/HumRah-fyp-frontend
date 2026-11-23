import 'package:latlong2/latlong.dart';

import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:flutter/foundation.dart';

import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:fyp/services/ride_publish_service.dart';

// Demo waiting duration.
// Default 300 seconds = 5 minutes.
const int kPickupWaitSeconds = int.fromEnvironment(
  'HUMRAH_PICKUP_WAIT_SECONDS',
  defaultValue: 300,
);

// ==========================================
// SERVICE CONTRACT
// ==========================================

abstract class DriverRideRequestsService extends ChangeNotifier {
  List<DriverRideRequest> get requests;

  bool get isRefreshing;
  bool get isConnected;
  String? get lastError;

  int get remainingSeats;
  int get acceptedSeats;
  int get pendingCount;
  // Driver ki complete ride lifecycle.
  bool get rideCompleted;
  bool get rideCancelled => false;
  Future<void> cancelRide() async {
    throw UnsupportedError('Cancellation is unavailable.');
  }

  DateTime? get rideStartedAt;
  DateTime? get rideCompletedAt;

  // Sirf sari rider obligations resolve hone ke baad.
  Future<void> completeRide();
  List<DriverRideRequest> get pendingRequests;
  List<DriverRideRequest> get previousRequests;

  bool isProcessing(String requestId);

  Future<void> refresh();
  Future<void> accept(String requestId);
  Future<void> decline(String requestId);

  // Pickup par arrival time read karo.
  DateTime? arrivalTimeFor(String requestId);

  // Arrival time sirf pehli baar save hoga.
  DateTime recordArrival(String requestId, DateTime arrivedAt);

  // Waiting period ke baad no-show mark karo.
  Future<void> markNoShow(String requestId);
  // Pickup waiting ke baad rider onboard.
  Future<void> boardRider(String requestId);

  // Driver drop-off location par pohanch gaya.
  void recordDropOffArrival(String requestId, DateTime arrivedAt);

  // Rider ko drop-off confirm karo.
  Future<void> confirmDropOff(String requestId);
}

// ==========================================
// MOCK REQUEST SERVICE
// ==========================================

class MockDriverRideRequestsService extends DriverRideRequestsService {
  final PublishedRide publishedRide;

  final List<DriverRideRequest> _requests = [];
  // Confirmed drop-off arrival timestamps.
  final Map<String, DateTime> _dropOffArrivals = {};
  // Multiple requests ke actions track karo.
  final Set<String> _processingIds = {};

  // Rider arrival time memory mein store hoga.
  final Map<String, DateTime> _arrivalTimes = {};

  bool _isRefreshing = false;
  String? _lastError;

  MockDriverRideRequestsService({required this.publishedRide}) {
    _loadDemoRequests();
  }
  // Ride ki start aur completion timing.
  DateTime? _rideStartedAt;
  DateTime? _rideCompletedAt;

  // Duplicate completion calls block karne ke liye.
  bool _rideCompleting = false;
  bool _rideCompleted = false;
  bool _rideCancelled = false;

  @override
  bool get rideCancelled => _rideCancelled;

  @override
  Future<void> cancelRide() async {
    if (_rideCancelled) return;
    if (_rideCompleted ||
        _rideStartedAt != null ||
        _requests.any((r) => r.status == DriverRequestStatus.onboard)) {
      throw StateError('An active or completed ride cannot be cancelled here.');
    }
    if (_processingIds.isNotEmpty) {
      throw StateError('Wait for the current rider action to finish.');
    }
    _rideCancelled = true;
    for (var i = 0; i < _requests.length; i++) {
      final request = _requests[i];
      if (request.status == DriverRequestStatus.requested ||
          request.status == DriverRequestStatus.accepted) {
        _requests[i] = request.copyWith(
          status: DriverRequestStatus.withdrawn,
          assignedSeats: const [],
        );
      }
    }
    notifyListeners();
  }

  @override
  bool get rideCompleted => _rideCompleted;

  @override
  DateTime? get rideStartedAt => _rideStartedAt;

  @override
  DateTime? get rideCompletedAt => _rideCompletedAt;

  // ==========================================
  // BASIC GETTERS
  // ==========================================

  @override
  List<DriverRideRequest> get requests => List.unmodifiable(_requests);

  @override
  bool get isRefreshing => _isRefreshing;

  @override
  bool get isConnected => true;

  @override
  String? get lastError => _lastError;

  @override
  List<DriverRideRequest> get pendingRequests =>
      _requests.where((r) => r.isPending).toList();

  @override
  List<DriverRideRequest> get previousRequests =>
      _requests.where((r) => !r.isPending).toList();

  @override
  int get pendingCount => pendingRequests.length;

  @override
  bool isProcessing(String requestId) {
    return _processingIds.contains(requestId);
  }

  // ==========================================
  // DUMMY REQUESTS — FIGMA EXAMPLE
  // ==========================================

  void _loadDemoRequests() {
    final now = DateTime.now();

    _requests.addAll([
      // Sirf ek Ali request.
      DriverRideRequest(
        id: 'demo-request-ali',
        riderName: 'Ali Raza',
        initials: 'AR',
        riderRating: 4.8,
        completedRides: 23,

        // Demo route ke origin ki coordinates.
        pickupName: publishedRide.draft.pickupText,
        pickupPoint: publishedRide.draft.pickupPoint,
        dropoffName: publishedRide.draft.destinationText,
        // Demo mein rider ka drop-off driver ke
        // selected destination ke barabar hai.
        // Actual rider ka drop-off backend se aayega.
        dropoffPoint: publishedRide.draft.destinationPoint,

        requestedSeats: 1,
        estimatedContributionPkr: 250,
        routeMatchLabel: 'Strong route match',
        requestedAt: now.subtract(const Duration(minutes: 3)),
      ),

      DriverRideRequest(
        id: 'demo-request-sana',
        riderName: 'Sana Iqbal',
        initials: 'SI',
        riderRating: 4.7,
        completedRides: 16,
        pickupName: 'Faizabad',
        dropoffName: 'I-8 Markaz',
        requestedSeats: 1,
        estimatedContributionPkr: 180,
        routeMatchLabel: 'Route match',
        requestedAt: now.subtract(const Duration(hours: 2)),
        status: DriverRequestStatus.withdrawn,
      ),

      DriverRideRequest(
        id: 'demo-request-fahad',
        riderName: 'Fahad Malik',
        initials: 'FM',
        riderRating: 4.6,
        completedRides: 11,
        pickupName: 'Saddar',
        dropoffName: 'Islamabad',
        requestedSeats: 1,
        estimatedContributionPkr: 220,
        routeMatchLabel: 'Route match',
        requestedAt: now.subtract(const Duration(hours: 5)),
        status: DriverRequestStatus.expired,
      ),
    ]);
  }

  // ==========================================
  // AVAILABLE AND ALLOCATED SEATS
  // ==========================================

  List<SeatPosition> get _offeredSeats {
    final config = publishedRide.draft.vehicleConfiguration;

    if (config == null) return [];

    // Sirf driver ki offered seats include karo.
    return config.vehicle.availableSeats
        .where(config.offeredSeats.contains)
        .toList();
  }

  List<SeatPosition> get _allocatedSeats {
    return _requests
        .where(
          (request) =>
              request.status == DriverRequestStatus.accepted ||
              request.status == DriverRequestStatus.onboard,
        )
        .expand((request) => request.assignedSeats)
        .toList();
  }

  @override
  Future<void> boardRider(String requestId) async {
    if (_processingIds.contains(requestId)) {
      throw StateError('Request already processing.');
    }

    _processingIds.add(requestId);
    notifyListeners();

    try {
      final request = _findRequest(requestId);

      // Sirf accepted rider board ho sakta hai.
      if (request.status != DriverRequestStatus.accepted) {
        throw StateError('Rider is not accepted.');
      }

      // Pickup arrival pehle verify hona zaroori hai.
      if (_arrivalTimes[requestId] == null) {
        throw StateError('Pickup arrival not recorded.');
      }

      if (request.assignedSeats.isEmpty) {
        throw StateError('No passenger seat assigned.');
      }

      await Future.delayed(const Duration(milliseconds: 350));

      final latest = _findRequest(requestId);

      if (latest.status != DriverRequestStatus.accepted) {
        throw StateError('Rider status changed.');
      }

      _rideStartedAt ??= DateTime.now();

      // Seat wahi allocated rahegi.
      _replaceRequest(latest.copyWith(status: DriverRequestStatus.onboard));
    } finally {
      _processingIds.remove(requestId);
      notifyListeners();
    }
  }

  @override
  Future<void> completeRide() async {
    if (_rideCancelled) {
      throw StateError('A cancelled ride cannot be completed.');
    }
    // Already complete ho chuki ride
    // dobara create/complete nahi karni.
    if (_rideCompleted) return;

    if (_rideCompleting) {
      throw StateError('Ride completion in progress.');
    }

    _rideCompleting = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      // Koi accepted ya onboard rider
      // unresolved nahi rehna chahiye.
      final unresolved = _requests.any(
        (rider) =>
            rider.status == DriverRequestStatus.accepted ||
            rider.status == DriverRequestStatus.onboard,
      );

      if (unresolved) {
        throw StateError('Resolve all accepted and onboard riders first.');
      }

      // Demo flow mein at least ek rider
      // successfully dropped off hua ho.
      final servedCount = _requests
          .where((rider) => rider.status == DriverRequestStatus.droppedOff)
          .length;

      if (servedCount == 0) {
        throw StateError('No confirmed rider drop-off found.');
      }

      // Ride complete hone par outstanding
      // requests ko expired mark karo.
      for (int i = 0; i < _requests.length; i++) {
        if (_requests[i].status == DriverRequestStatus.requested) {
          _requests[i] = _requests[i].copyWith(
            status: DriverRequestStatus.expired,
          );
        }
      }

      _rideCompletedAt = DateTime.now();
      _rideCompleted = true;

      notifyListeners();
    } finally {
      _rideCompleting = false;
      notifyListeners();
    }
  }

  @override
  void recordDropOffArrival(String requestId, DateTime arrivedAt) {
    final rider = _findRequest(requestId);

    if (rider.status != DriverRequestStatus.onboard) {
      throw StateError('Rider is not onboard.');
    }

    // Ek hi arrival time preserve karo.
    _dropOffArrivals.putIfAbsent(requestId, () => arrivedAt);

    notifyListeners();
  }

  @override
  Future<void> confirmDropOff(String requestId) async {
    if (_processingIds.contains(requestId)) {
      throw StateError('Request already processing.');
    }

    _processingIds.add(requestId);
    notifyListeners();

    try {
      final rider = _findRequest(requestId);

      if (rider.status != DriverRequestStatus.onboard) {
        throw StateError('Rider is not onboard.');
      }

      if (_dropOffArrivals[requestId] == null) {
        throw StateError('Drop-off arrival is not recorded.');
      }

      await Future.delayed(const Duration(milliseconds: 350));

      final latest = _findRequest(requestId);

      if (latest.status != DriverRequestStatus.onboard) {
        throw StateError('Rider status changed.');
      }

      // Drop-off ke baad passenger seat free hogi.
      _replaceRequest(latest.copyWith(status: DriverRequestStatus.droppedOff));
    } finally {
      _processingIds.remove(requestId);
      notifyListeners();
    }
  }

  @override
  int get acceptedSeats => _allocatedSeats.length;

  @override
  int get remainingSeats {
    final available = _offeredSeats.length - acceptedSeats;

    return available < 0 ? 0 : available;
  }

  // ==========================================
  // FIND REQUEST BY UNIQUE ID
  // ==========================================

  DriverRideRequest _findRequest(String requestId) {
    for (final request in _requests) {
      if (request.id == requestId) {
        return request;
      }
    }

    throw StateError('Ride request not found.');
  }

  // ==========================================
  // UPDATE REQUEST
  // ==========================================

  void _replaceRequest(DriverRideRequest updated) {
    final index = _requests.indexWhere((r) => r.id == updated.id);

    if (index < 0) {
      throw StateError('Ride request not found.');
    }

    _requests[index] = updated;

    // Waiting aur Requests screens rebuild hongi.
    notifyListeners();
  }

  // ==========================================
  // REFRESH REQUESTS
  // ==========================================

  @override
  Future<void> refresh() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    _lastError = null;
    notifyListeners();

    try {
      // Demo refresh; backend call nahi hai.
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error) {
      _lastError = 'Unable to refresh ride requests.';
      rethrow;
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // ==========================================
  // ACCEPT REQUEST
  // ==========================================

  @override
  Future<void> accept(String requestId) async {
    if (_rideCancelled || _rideCompleted) {
      throw StateError('This ride is no longer open for requests.');
    }
    if (_processingIds.contains(requestId)) {
      throw StateError('Request is already processing.');
    }

    _processingIds.add(requestId);
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 450));

      final request = _findRequest(requestId);

      if (!request.isPending) {
        throw StateError('Request is no longer pending.');
      }

      if (request.requestedSeats <= 0) {
        throw StateError('Invalid seat request.');
      }

      if (request.requestedSeats > remainingSeats) {
        throw StateError('Not enough passenger seats available.');
      }

      // Pehle se occupied seats identify karo.
      final usedSeats = _allocatedSeats.toSet();

      // Sirf available seats choose karo.
      final availableSeats = _offeredSeats
          .where((seat) => !usedSeats.contains(seat))
          .toList();

      if (availableSeats.length < request.requestedSeats) {
        throw StateError('Requested seats are not available.');
      }

      // Available seats rider ko assign karo.
      final assigned = availableSeats.take(request.requestedSeats).toList();

      // Mock state update.
      _replaceRequest(
        request.copyWith(
          status: DriverRequestStatus.accepted,
          assignedSeats: assigned,
        ),
      );
    } finally {
      _processingIds.remove(requestId);
      notifyListeners();
    }
  }

  // ==========================================
  // DECLINE REQUEST
  // ==========================================

  @override
  Future<void> decline(String requestId) async {
    if (_processingIds.contains(requestId)) {
      throw StateError('Request is already processing.');
    }

    _processingIds.add(requestId);
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 350));

      final request = _findRequest(requestId);

      if (!request.isPending) {
        throw StateError('Request is no longer pending.');
      }

      _replaceRequest(request.copyWith(status: DriverRequestStatus.declined));
    } finally {
      _processingIds.remove(requestId);
      notifyListeners();
    }
  }

  // ==========================================
  // GET ARRIVAL TIME
  // ==========================================

  @override
  DateTime? arrivalTimeFor(String requestId) {
    return _arrivalTimes[requestId];
  }

  // ==========================================
  // RECORD PICKUP ARRIVAL
  // ==========================================

  @override
  DateTime recordArrival(String requestId, DateTime arrivedAt) {
    final request = _findRequest(requestId);

    if (request.status != DriverRequestStatus.accepted) {
      throw StateError('Rider is not accepted.');
    }

    // Pehla arrival time hi preserve karo.
    final saved = _arrivalTimes.putIfAbsent(requestId, () => arrivedAt);

    notifyListeners();
    return saved;
  }

  // ==========================================
  // MARK RIDER AS NO-SHOW
  // ==========================================

  @override
  Future<void> markNoShow(String requestId) async {
    if (_processingIds.contains(requestId)) {
      throw StateError('Request is already processing.');
    }

    _processingIds.add(requestId);
    notifyListeners();

    try {
      final request = _findRequest(requestId);
      final arrivedAt = _arrivalTimes[requestId];

      // Sirf accepted rider no-show ho sakta hai.
      if (request.status != DriverRequestStatus.accepted) {
        throw StateError('Rider is not awaiting pickup.');
      }

      if (arrivedAt == null) {
        throw StateError('Pickup arrival is not recorded.');
      }

      // Waiting duration calculate karo.
      final elapsed = DateTime.now().difference(arrivedAt).inSeconds;

      if (elapsed < kPickupWaitSeconds) {
        throw StateError('Pickup waiting period is not complete.');
      }

      await Future.delayed(const Duration(milliseconds: 350));

      // Async delay ke baad latest status check.
      final latest = _findRequest(requestId);

      if (latest.status != DriverRequestStatus.accepted) {
        throw StateError('Rider status has changed.');
      }

      // No-show ke baad seats release ho jayengi.
      _replaceRequest(
        latest.copyWith(
          status: DriverRequestStatus.noShow,
          assignedSeats: const [],
        ),
      );
    } finally {
      _processingIds.remove(requestId);
      notifyListeners();
    }
  }
}

// IIS ride IDs use the real request service. Demo fixtures use the mock class.
class IisDriverRideRequestsService extends DriverRideRequestsService {
  final PublishedRide ride;
  final _rows = <DriverRideRequest>[];
  final _bookings = <String, int>{};
  int? bookingIdFor(String requestId) => _bookings[requestId];
  final _arrivals = <String, DateTime>{};
  final _working = <String>{};
  bool _refreshing = false;
  String? _error;
  DateTime? _started;
  DateTime? _completed;
  bool _disposed = false;
  String? _serverStatus;
  @override
  bool get rideCancelled => _serverStatus == 'Cancelled';
  bool _sendingLocation = false;
  Timer? _locationTimer;

  IisDriverRideRequestsService(this.ride);

  String get _path => '/api/rides/${ride.rideId}/requests';
  String get _journey => '/api/driver/rides/${ride.rideId}';

  @override
  List<DriverRideRequest> get requests => List.unmodifiable(_rows);
  @override
  bool get isRefreshing => _refreshing;
  @override
  bool get isConnected => _error == null;
  @override
  String? get lastError => _error;
  @override
  int get remainingSeats =>
      (ride.draft.vehicleConfiguration?.seatsCount ?? 0) - acceptedSeats;
  @override
  int get acceptedSeats => _rows
      .where((item) => _bookings.containsKey(item.id))
      .fold(0, (total, item) => total + item.assignedSeats.length);
  @override
  int get pendingCount => pendingRequests.length;
  @override
  bool get rideCompleted => _completed != null || _serverStatus == 'Completed';
  @override
  DateTime? get rideStartedAt => _started;
  @override
  DateTime? get rideCompletedAt => _completed;
  @override
  List<DriverRideRequest> get pendingRequests =>
      _rows.where((item) => item.isPending).toList();
  @override
  List<DriverRideRequest> get previousRequests =>
      _rows.where((item) => !item.isPending).toList();
  @override
  bool isProcessing(String requestId) => _working.contains(requestId);

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _changed();
    try {
      final result = await HumrahApi.instance.request(
        'GET',
        '/api/driver/ride-history/${ride.rideId}/requests',
      ) as List;
      if (_disposed) return;
      _restoreRequests(result);
      _error = null;
    } catch (error) {
      _error = error.toString();
      rethrow;
    } finally {
      _refreshing = false;
      _changed();
    }
  }

  void restoreJourney(String? status, DateTime? started, DateTime? completed) {
    _started = started;
    _completed = completed;
    _serverStatus = status;
    if (status == 'InProgress' && !_disposed) {
      _locationTimer ??= Timer.periodic(
        const Duration(seconds: 15),
        (_) => _sendLocation(),
      );
    }
  }

  LatLng? _point(Map row, String name) {
    final lat = row['${name}Latitude'] as num?;
    final lon = row['${name}Longitude'] as num?;
    return lat == null || lon == null
        ? null
        : LatLng(lat.toDouble(), lon.toDouble());
  }

  DateTime? _utc(Object? value) => value is String
      ? DateTime.tryParse(value.endsWith('Z') ? value : '${value}Z')?.toLocal()
      : null;

  void _restoreRequests(List result) {
    final available =
        ride.draft.vehicleConfiguration?.vehicle.availableSeats ?? [];
    _rows.removeWhere((item) => !_working.contains(item.id));
    for (final item in result.cast<Map<String, dynamic>>()) {
      final id = item['requestId'].toString();
      if (_working.contains(id)) continue;
      _bookings.remove(id);
      _arrivals.remove(id);
      final booking = item['booking'] as Map?;
      final bookingId = booking?['bookingId'] as int?;
      if (bookingId != null) _bookings[id] = bookingId;
      final arrivedAt = _utc(booking?['arrivedAt']);
      if (arrivedAt != null) _arrivals[id] = arrivedAt;
      final status = switch (booking?['status'] ?? item['requestStatus']) {
        'Confirmed' ||
        'PickupArrived' ||
        'Accepted' => DriverRequestStatus.accepted,
        'Onboard' => DriverRequestStatus.onboard,
        'Completed' => DriverRequestStatus.droppedOff,
        'Rejected' => DriverRequestStatus.declined,
        'Cancelled' || 'Withdrawn' => DriverRequestStatus.withdrawn,
        _ => DriverRequestStatus.requested,
      };
      _rows.add(
        DriverRideRequest(
          id: id,
          riderName: item['riderName'] as String? ?? 'Rider',
          initials: 'R',
          riderRating: 0,
          completedRides: 0,
          pickupName: item['pickup'] as String? ?? '',
          pickupPoint: _point(item, 'pickup'),
          dropoffName: item['dropoff'] as String? ?? '',
          dropoffPoint: _point(item, 'dropoff'),
          requestedSeats: item['seats'] as int? ?? 0,
          estimatedContributionPkr: 0,
          lockedFare: (booking?['lockedFare'] as num?)?.toDouble(),
          approvedFare: (item['approvedFare'] as num?)?.toDouble(),
          routeMatchLabel: 'IIS request',
          requestedAt: _utc(item['requestedAt']) ?? ride.publishedAt,
          status: status,
          assignedSeats: [
            for (final number
                in (booking?['seatNumbers'] as List? ?? []).whereType<int>())
              if (number > 0 && number <= available.length)
                available[number - 1],
          ],
        ),
      );
    }
  }

  Future<void> _decide(String id, bool accept) async {
    if (!_working.add(id)) return;
    _changed();
    try {
      final index = _rows.indexWhere((item) => item.id == id && item.isPending);
      if (index < 0) return;
      if (accept && _rows[index].awaitingFareApproval) {
        throw const ApiException(
          'The Rider must review and approve the fare before you can accept.',
        );
      }
      final response = await HumrahApi.instance.request(
        'POST',
        '$_path/$id/${accept ? 'accept' : 'reject'}',
      );
      final currentIndex = _rows.indexWhere((item) => item.id == id);
      if (currentIndex < 0 || _disposed) return;
      final row = _rows[currentIndex];
      if (accept) {
        final data = response as Map<String, dynamic>;
        final available =
            ride.draft.vehicleConfiguration!.vehicle.availableSeats;
        final assigned = <SeatPosition>[
          for (final number in (data['seatNumbers'] as List).cast<int>())
            if (number > 0 && number <= available.length) available[number - 1],
        ];
        _bookings[id] = data['bookingId'] as int;
        _rows[currentIndex] = row.copyWith(
          status: DriverRequestStatus.accepted,
          assignedSeats: assigned,
          lockedFare: (data['lockedFare'] as num).toDouble(),
        );
      } else {
        _rows[currentIndex] = row.copyWith(
          status: DriverRequestStatus.declined,
        );
      }
    } finally {
      _working.remove(id);
      _changed();
    }
  }

  @override
  Future<void> accept(String requestId) => _decide(requestId, true);
  @override
  Future<void> decline(String requestId) => _decide(requestId, false);

  @override
  DateTime? arrivalTimeFor(String requestId) => _arrivals[requestId];
  @override
  DateTime recordArrival(String requestId, DateTime arrivedAt) =>
      throw UnsupportedError('Use the server arrival action.');

  Future<DateTime> arrive(String requestId) async {
    if (_started == null) {
      final start =
          await HumrahApi.instance.request('POST', '$_journey/start') as Map;
      _started = DateTime.parse(start['occurredAt'] as String);
      if (!_disposed) {
        _sendLocation();
        _locationTimer ??= Timer.periodic(
          const Duration(seconds: 15),
          (_) => _sendLocation(),
        );
      }
    }
    final data = await _bookingAction(requestId, 'arrive');
    final time = DateTime.parse(data['occurredAt'] as String);
    _arrivals[requestId] = time;
    _changed();
    return time;
  }

  Future<Map> _bookingAction(String id, String action) async {
    final booking = _bookings[id];
    if (booking == null) throw const ApiException('Booking ID is unavailable.');
    return await HumrahApi.instance.request(
      'POST',
      '$_journey/bookings/$booking/$action',
    ) as Map;
  }

  Future<void> _move(
    String id,
    String action,
    DriverRequestStatus status,
  ) async {
    await _bookingAction(id, action);
    final index = _rows.indexWhere((item) => item.id == id);
    if (index >= 0) _rows[index] = _rows[index].copyWith(status: status);
    _changed();
  }

  @override
  Future<void> boardRider(String requestId) =>
      _move(requestId, 'board', DriverRequestStatus.onboard);
  @override
  Future<void> confirmDropOff(String requestId) =>
      _move(requestId, 'dropoff', DriverRequestStatus.droppedOff);
  @override
  void recordDropOffArrival(String requestId, DateTime arrivedAt) {}
  @override
  Future<void> markNoShow(String requestId) async {
    throw const ApiException('The API does not support a no-show action.');
  }

  Future<void> _sendLocation() async {
    if (_sendingLocation ||
        _disposed ||
        rideCompleted ||
        !HumrahApi.instance.isLoggedIn) {
      return;
    }
    _sendingLocation = true;
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (_disposed || rideCompleted || !HumrahApi.instance.isLoggedIn) return;
      await HumrahApi.instance.request(
        'POST',
        '/api/rides/${ride.rideId}/location',
        body: {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'accuracyMeters': position.accuracy,
          'capturedAt': position.timestamp.toUtc().toIso8601String(),
        },
      );
    } catch (_) {
      // GPS ya network temporary fail ho to agla fix bhejo.
    } finally {
      _sendingLocation = false;
    }
  }

  @override
  Future<void> completeRide() async {
    final result =
        await HumrahApi.instance.request('POST', '$_journey/complete') as Map;
    _locationTimer?.cancel();
    _completed = DateTime.parse(result['occurredAt'] as String);
    _changed();
  }

  @override
  void dispose() {
    _disposed = true;
    _locationTimer?.cancel();
    super.dispose();
  }
}
