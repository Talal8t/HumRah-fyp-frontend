import 'package:latlong2/latlong.dart';
import 'package:fyp/models/vehicle_configuration.dart';

enum DriverRequestStatus {
  requested,
  accepted,
  onboard,
  droppedOff,
  declined,
  withdrawn,
  expired,
  noShow,
}

extension DriverRequestStatusText on DriverRequestStatus {
  String get label {
    switch (this) {
      case DriverRequestStatus.requested:
        return 'Requested';
      case DriverRequestStatus.accepted:
        return 'Accepted';
      case DriverRequestStatus.declined:
        return 'Declined';
      case DriverRequestStatus.withdrawn:
        return 'Withdrawn';
      case DriverRequestStatus.expired:
        return 'Expired';
      case DriverRequestStatus.noShow:
        return 'No-show';
      case DriverRequestStatus.onboard:
        return 'Onboard';

      case DriverRequestStatus.droppedOff:
        return 'Dropped off';
    }
  }
}

class DriverRideRequest {
  final String id;
  final String riderName;
  final String initials;

  final double riderRating;
  final int completedRides;

  final String pickupName;
  final LatLng? pickupPoint;
  final String dropoffName;

  final int requestedSeats;
  final double estimatedContributionPkr;
  final double? lockedFare;
  final double? approvedFare;
  final String routeMatchLabel;

  final DateTime requestedAt;
  final DriverRequestStatus status;
  final List<SeatPosition> assignedSeats;
  // Rider ne jahan utarna hai uski coordinates.
  final LatLng? dropoffPoint;

  DriverRideRequest({
    required this.id,
    required this.riderName,
    required this.initials,
    required this.riderRating,
    required this.completedRides,
    required this.pickupName,
    this.pickupPoint,
    required this.dropoffName,
    required this.requestedSeats,
    required this.estimatedContributionPkr,
    this.lockedFare,
    this.approvedFare,
    required this.routeMatchLabel,
    required this.requestedAt,
    this.status = DriverRequestStatus.requested,
    this.dropoffPoint,
    this.assignedSeats = const [],
  });

  bool get isServerRequest => routeMatchLabel == 'IIS request';
  bool get awaitingFareApproval =>
      isServerRequest && isPending && approvedFare == null;
  String get contributionLabel {
    final amount = lockedFare ?? approvedFare;
    if (amount != null) return 'PKR ${amount.toStringAsFixed(2)}';
    return isServerRequest
        ? 'Waiting for Rider fare approval'
        : 'PKR ${estimatedContributionPkr.toStringAsFixed(0)}';
  }

  bool get isPending => status == DriverRequestStatus.requested;

  DriverRideRequest copyWith({
    DriverRequestStatus? status,
    List<SeatPosition>? assignedSeats,
    double? lockedFare,
  }) {
    return DriverRideRequest(
      id: id,
      riderName: riderName,
      initials: initials,
      riderRating: riderRating,
      completedRides: completedRides,
      pickupName: pickupName,

      // Purani GPS coordinates preserve karo.
      pickupPoint: pickupPoint,

      dropoffName: dropoffName,
      requestedSeats: requestedSeats,
      estimatedContributionPkr: estimatedContributionPkr,
      lockedFare: lockedFare ?? this.lockedFare,
      approvedFare: approvedFare,
      routeMatchLabel: routeMatchLabel,
      requestedAt: requestedAt,
      status: status ?? this.status,
      assignedSeats: assignedSeats ?? this.assignedSeats,
      // Status update ke baad location preserve rahe.
      dropoffPoint: dropoffPoint,
    );
  }
}
