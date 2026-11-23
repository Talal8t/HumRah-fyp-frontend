import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:latlong2/latlong.dart';

class RiderSearch {
  final PlaceResult pickup;
  final PlaceResult destination;
  final Set<SeatPosition> seats;
  final int luggageBags;
  final bool automaticSeat;
  final DateTime? departure;
  RiderSearch({
    required this.pickup,
    required this.destination,
    required Set<SeatPosition> seats,
    this.luggageBags = 0,
    this.automaticSeat = false,
    this.departure,
  }) : seats = Set.unmodifiable(seats);

  String? validationError(DateTime now) {
    if (pickup.address.trim().isEmpty || destination.address.trim().isEmpty) {
      return 'Select both pickup and destination.';
    }
    if (const Distance().as(LengthUnit.Meter, pickup.point, destination.point) <
        50) {
      return 'Pickup and destination must be different.';
    }
    if ((!automaticSeat && seats.isEmpty) ||
        seats.length > 4 ||
        seats.contains(SeatPosition.motorcyclePassenger)) {
      return 'Select one to four passenger seats.';
    }
    if (luggageBags < 0 || luggageBags > 2) {
      return 'Select up to two luggage bags.';
    }
    if (departure != null && !departure!.isAfter(now)) {
      return 'Choose a future departure time.';
    }
    return null;
  }
}

class RiderOffer {
  final String id;
  final String driverName;
  final String initials;
  final double rating;
  final String vehicle;
  final String plate;
  final Set<SeatPosition> availableSeats;
  final DateTime departure;
  final double contributionPkr;
  final int routeMatch;
  final bool isServerOffer;
  final int? freeSeatCount;
  // Public constructor keeps the search argument used by ride adapters.
  // ignore: prefer_initializing_formals
  final RiderSearch _search;
  RiderSearch get search => _search.automaticSeat && availableSeats.isNotEmpty
      ? RiderSearch(
          pickup: _search.pickup,
          destination: _search.destination,
          seats: {availableSeats.first},
          luggageBags: _search.luggageBags,
          departure: _search.departure,
        )
      : _search;
  final Set<String> preferences;
  final int maxLuggageBags;
  RiderOffer({
    required this.id,
    required this.driverName,
    required this.initials,
    required this.rating,
    required this.vehicle,
    required this.plate,
    required Set<SeatPosition> availableSeats,
    required this.departure,
    required this.contributionPkr,
    required this.routeMatch,
    this.isServerOffer = false,
    this.freeSeatCount,
    required RiderSearch search,
    this.preferences = const {},
    this.maxLuggageBags = 2,
    // ignore: prefer_initializing_formals
  }) : _search = search,
       availableSeats = Set.unmodifiable(availableSeats);
}

enum RiderBookingStage {
  pending('Request Pending'),
  waiting('Waiting for Driver'),
  approaching('Driver Approaching'),
  arrivedAtPickup('Driver Arrived at Pickup'),
  onboard('Rider Onboard'),
  active('Active Ride'),
  approachingDropoff('Approaching Drop-off'),
  arrivedAtDropoff('Arrived at Drop-off'),
  completed('Ride Completed'),
  declined('Request Declined'),
  expired('Request Expired'),
  cancelled('Ride Cancelled'),
  driverCancelled('Driver Cancelled'),
  missed('Pickup Missed');

  const RiderBookingStage(this.label);
  final String label;
  bool get isTerminal => index >= RiderBookingStage.completed.index;
}

class RiderBooking {
  final String requestId;
  // ERD mein RideRequest acceptance ke baad hi RideBooking banti hai.
  String? bookingId;
  String? rideStatus;
  final RiderOffer offer;
  final DateTime requestedAt;
  RiderBookingStage stage = RiderBookingStage.pending;
  double? approvedFare;
  double? lockedFare;
  double? finalFare;
  List<int> assignedSeatNumbers = [];
  int? rating;
  String review = '';
  Set<String> feedback = {};
  DateTime? completedAt;
  DateTime? lastLocationUpdate;
  LatLng? driverPoint;
  List<LatLng> trackingRoute = const [];
  Duration? estimatedArrival;
  int sampleStep = 0;
  RiderBooking({
    required this.requestId,
    required this.offer,
    required this.requestedAt,
  });
  bool get isCurrent => !stage.isTerminal;
}

class SavedRiderRoute {
  final String id;
  final String name;
  final PlaceResult pickup;
  final PlaceResult destination;
  const SavedRiderRoute({
    required this.id,
    required this.name,
    required this.pickup,
    required this.destination,
  });
}
