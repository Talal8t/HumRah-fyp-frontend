import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/models/driver_ride_request.dart';

DriverRideRequest request({
  double? approvedFare,
  String source = 'IIS request',
}) => DriverRideRequest(
  id: '1',
  riderName: 'Rider',
  initials: 'R',
  riderRating: 0,
  completedRides: 0,
  pickupName: 'Pickup',
  dropoffName: 'Drop-off',
  requestedSeats: 1,
  estimatedContributionPkr: 250,
  routeMatchLabel: source,
  requestedAt: DateTime.utc(2030),
  approvedFare: approvedFare,
);

void main() {
  test(
    'live pending request waits for Rider approval including a zero fare',
    () {
      expect(request().awaitingFareApproval, isTrue);
      expect(request().contributionLabel, 'Waiting for Rider fare approval');
      expect(request(approvedFare: 0).awaitingFareApproval, isFalse);
      expect(request(approvedFare: 0).contributionLabel, 'PKR 0.00');
      expect(request(approvedFare: 250).contributionLabel, 'PKR 250.00');
      final accepted = request(approvedFare: 250)
          .copyWith(status: DriverRequestStatus.accepted, lockedFare: 240);
      expect(accepted.approvedFare, 250);
      expect(accepted.awaitingFareApproval, isFalse);
      expect(accepted.contributionLabel, 'PKR 240.00');
    },
  );

  test('demo requests retain their local acceptance behavior', () {
    expect(request(source: 'On route').awaitingFareApproval, isFalse);
  });
}
