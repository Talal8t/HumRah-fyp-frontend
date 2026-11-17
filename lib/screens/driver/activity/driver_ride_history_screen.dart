import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRideHistoryScreen extends StatelessWidget {
  // Backend ke baghair temporary ride data
  // Map keys ERD ke RideShare fields se match karti hain
  final List<Map<String, dynamic>> rides;

  const DriverRideHistoryScreen({super.key, this.rides = const []});

  // Sirf completed rides history mein show karo
  List<Map<String, dynamic>> get completedRides {
    return rides.where((ride) {
      final status = ride['RideStatus']?.toString().trim().toLowerCase();

      return status == 'completed';
    }).toList();
  }

  // DateTime ya ISO date string ko readable format mein badlo
  String _formatDate(dynamic value) {
    DateTime? date;

    if (value is DateTime) {
      date = value;
    } else if (value is String) {
      date = DateTime.tryParse(value);
    }

    if (date == null) {
      return 'Date unavailable';
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Existing Figma style mein reusable information card
  Widget _informationCard({
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.grey,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Ride data ho to uska route aur status show karo
  Widget _rideCard(Map<String, dynamic> ride) {
    final origin = ride['Origin']?.toString() ?? 'Not provided';
    final destination = ride['Destination']?.toString() ?? 'Not provided';

    final distance = ride['RouteDistanceKm'];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Origin → Destination
          Text(
            '$origin → $destination',
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'DEPARTURE DATE',
            style: TextStyle(
              color: AppColors.grey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            _formatDate(ride['DepartureTime']),
            style: const TextStyle(color: AppColors.black, fontSize: 14),
          ),

          if (distance is num) ...[
            const SizedBox(height: 12),

            const Text(
              'ROUTE DISTANCE',
              style: TextStyle(color: AppColors.grey, fontSize: 11),
            ),

            const SizedBox(height: 5),

            Text(
              '${distance.toStringAsFixed(1)} km',
              style: const TextStyle(color: AppColors.black, fontSize: 14),
            ),
          ],

          const SizedBox(height: 12),

          // Sirf completed ride hi yahan aayegi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F3ED),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Completed',
              style: TextStyle(
                color: Color(0xFF20816B),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = completedRides;

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah topbar reuse karo
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,
              onMenuTap: () => Navigator.pop(context),
              onSafetyTap: () {},
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ride History',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Your previous driving journeys.',
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),

                    const SizedBox(height: 15),

                    // Agar completed rides nahi to Figma empty state
                    if (history.isEmpty)
                      _informationCard(
                        title: 'No completed rides yet',
                        description:
                            'When you finish a trip, its route, '
                            'date, status, summary and ratings '
                            'will appear here.',
                      )
                    else
                      // Actual completed rides dynamically display karo
                      for (final ride in history) _rideCard(ride),

                    const SizedBox(height: 15),

                    _informationCard(
                      title: 'Counting completed rides',
                      description:
                          'Published or cancelled rides are not '
                          'counted as completed journeys.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
