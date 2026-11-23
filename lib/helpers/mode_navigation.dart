import 'package:flutter/material.dart';
import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/services/driver_ride_session.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:fyp/Screens/Driver/driverhome.dart';
import 'package:fyp/Screens/Driver/driver_my_rides.dart';
import 'package:fyp/Screens/Rider/riderhome.dart';
import 'package:fyp/Screens/Rider/rider_journey_screen.dart';

Future<void> switchHumRahMode(
  BuildContext context,
  HumRahMode target, {
  RiderRideService? riderService,
}) async {
  final rider = riderService ?? IisRiderRideService.instance;
  final driver = DriverRideSession.instance;
  final riderCurrent = rider.bookings.where((b) => b.isCurrent);
  final driverBusy = driver.rides.any((ride) {
    final service = driver.requestsFor(ride.rideId);
    return !service.rideCompleted &&
        !service.rideCancelled &&
        (service.rideStartedAt != null ||
            service.requests.any(
              (r) =>
                  r.status == DriverRequestStatus.accepted ||
                  r.status == DriverRequestStatus.onboard,
            ));
  });
  final blocked = target == HumRahMode.driver
      ? riderCurrent.isNotEmpty
      : driverBusy;
  if (blocked) {
    final viewRide = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mode switching unavailable'),
        content: Text(
          target == HumRahMode.driver
              ? 'Finish or cancel your current Rider activity before switching to Driver Mode.'
              : 'Finish your active ride before switching to Rider Mode.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              target == HumRahMode.driver
                  ? 'Stay in Rider Mode'
                  : 'Stay in Driver Mode',
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('View Current Ride'),
          ),
        ],
      ),
    );
    if (!context.mounted || viewRide != true) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => target == HumRahMode.driver
            ? RiderJourneyScreen(service: rider, booking: riderCurrent.first)
            : const DriverMyRidesScreen(),
      ),
    );
    return;
  }
  if (!context.mounted) return;
  // Mode switch ke baad back button purana mode dobara open nahi karega.
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => target == HumRahMode.driver
          ? const DriverHomeScreen()
          : RiderHomeScreen(service: rider),
    ),
    (_) => false,
  );
}
