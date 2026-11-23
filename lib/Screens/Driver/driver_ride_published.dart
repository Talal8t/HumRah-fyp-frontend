import 'package:flutter/material.dart';

import 'package:fyp/services/ride_publish_service.dart';
import 'package:fyp/models/ride_details_configuration.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRidePublishedScreen extends StatelessWidget {
  final PublishedRide publishedRide;

  // Later real Ride Requests screen open hogi.
  final VoidCallback? onViewRequests;

  const DriverRidePublishedScreen({
    super.key,
    required this.publishedRide,
    this.onViewRequests,
  });

  void _showRequests(BuildContext context) {
    if (onViewRequests != null) {
      onViewRequests!();
      return;
    }

    // Abhi mock publisher koi rider requests
    // create nahi karta, isliye empty state.
    showDialog<void>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Ride Requests'),

        content: const Text(
          '0 pending requests.\n\n'
          'No riders have requested to join '
          'this demo ride.',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showRideDetails(BuildContext context) {
    final draft = publishedRide.draft;
    final config = draft.vehicleConfiguration;
    final details = draft.rideDetails;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,

      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Published Ride Details',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                Text('Ride ID: ${publishedRide.rideId}'),

                const SizedBox(height: 10),

                Text('From: ${draft.pickupText}'),

                const SizedBox(height: 8),

                Text('To: ${draft.destinationText}'),

                const SizedBox(height: 8),

                Text('Vehicle: ${config?.vehicle.name ?? "-"}'),

                const SizedBox(height: 8),

                Text('Seats: ${config?.seatsCount ?? 0}'),

                const SizedBox(height: 8),

                Text(
                  'Journey cost: PKR '
                  '${details?.journeyCostPkr.toStringAsFixed(0) ?? "-"}',
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,

                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _departureText(BuildContext context) {
    final details = publishedRide.draft.rideDetails;

    if (details == null || details.departureMode == DepartureMode.leaveNow) {
      return 'Leave Now';
    }

    final departure = details.scheduledDeparture;

    if (departure == null) return '-';

    final date = MaterialLocalizations.of(context).formatMediumDate(departure);

    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(departure));

    return '$date · $time';
  }

  @override
  Widget build(BuildContext context) {
    final draft = publishedRide.draft;

    final offeredSeats = draft.vehicleConfiguration?.seatsCount ?? 0;

    // Mock mode mein requests 0 hain,
    // isliye abhi sari seats available hain.
    final remainingSeats = offeredSeats;

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

              child: HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: true,

                onMenuTap: () {
                  // Published ride dobara
                  // publish nahi honi chahiye.
                  Navigator.popUntil(context, (route) => route.isFirst);
                },

                onSafetyTap: () {},
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Center(
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 66,
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Center(
                      child: Text(
                        'Your Ride Is Published!',
                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Center(
                      child: Text(
                        'Your ride is visible to '
                        'eligible riders.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.grey),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(17),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(16),

                        border: Border.all(color: AppColors.border),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          const Text(
                            'Published Ride',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'Published',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            '${draft.pickupText} → '
                            '${draft.destinationText}',
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Departure: '
                            '${_departureText(context)}',
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Remaining Seats: '
                            '$remainingSeats',
                          ),

                          const SizedBox(height: 14),

                          TextButton(
                            onPressed: () {
                              _showRideDetails(context);
                            },

                            child: const Text('View Ride Details'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(16),

                        border: Border.all(color: AppColors.border),
                      ),

                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Waiting for Ride Requests',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 12),

                          Text(
                            '0 pending requests',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),

                          SizedBox(height: 8),

                          Text(
                            'No ride requests yet.\n'
                            'New requests will appear here '
                            'when eligible riders ask to join.',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            'Demo data: live rider requests '
                            'are not connected yet.',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Container(
              width: double.infinity,

              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: 'View Ride Requests',
                height: 54,
                borderRadius: 12,
                onPressed: () {
                  _showRequests(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
