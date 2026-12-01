import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRideHistoryScreen extends StatelessWidget {
  // Parent screen se backend ki actual ride history receive karo
  final List<Map<String, dynamic>> rides;

  // Database mein total rides ki count
  final int? totalRides;

  const DriverRideHistoryScreen({
    super.key,
    this.rides = const [],
    this.totalRides,
  });

  // ==========================================
  // FORMAT DEPARTURE DATE AND TIME
  // ==========================================

  String _formatDate(dynamic value) {
    if (value == null) {
      return 'Date unavailable';
    }

    // Backend ki date string ko DateTime mein convert karo
    final date = DateTime.tryParse(value.toString());

    if (date == null) {
      return 'Date unavailable';
    }

    // Date ko device ke local timezone mein convert karo
    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');

    final month = localDate.month.toString().padLeft(2, '0');

    final hour = localDate.hour.toString().padLeft(2, '0');

    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/${localDate.year} • $hour:$minute';
  }

  // ==========================================
  // STATUS TEXT COLOR
  // ==========================================

  Color _statusColor(String status) {
    if (status.toLowerCase() == 'completed') {
      return const Color(0xFF20816B);
    }

    if (status.toLowerCase() == 'cancelled') {
      return Colors.red;
    }

    return AppColors.orange;
  }

  // ==========================================
  // STATUS BACKGROUND COLOR
  // ==========================================

  Color _statusBackground(String status) {
    if (status.toLowerCase() == 'completed') {
      return const Color(0xFFE5F3ED);
    }

    if (status.toLowerCase() == 'cancelled') {
      return const Color(0xFFFFE5E5);
    }

    return const Color(0xFFFFF0E3);
  }

  // ==========================================
  // INFORMATION CARD
  // ==========================================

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

  // ==========================================
  // ACTUAL RIDE CARD
  // ==========================================

  Widget _rideCard(Map<String, dynamic> ride) {
    // Backend ki JSON keys use karo
    final origin = ride['origin']?.toString() ?? 'Not provided';

    final destination = ride['destination']?.toString() ?? 'Not provided';

    final status = ride['status']?.toString().trim() ?? 'Unknown';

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
          // Actual pickup aur destination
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
            'DEPARTURE DATE & TIME',

            style: TextStyle(
              color: AppColors.grey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          // Backend departure date display karo
          Text(
            _formatDate(ride['departureTime']),

            style: const TextStyle(color: AppColors.black, fontSize: 14),
          ),

          const SizedBox(height: 12),

          // Backend ka actual ride status show karo
          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: _statusBackground(status),

              borderRadius: BorderRadius.circular(10),
            ),

            child: Text(
              status,

              style: TextStyle(
                color: _statusColor(status),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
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
                      'Your recent driving journeys.',

                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),

                    const SizedBox(height: 15),

                    // Agar backend ne koi ride return nahi ki
                    if (rides.isEmpty)
                      _informationCard(
                        title: 'No rides yet',

                        description:
                            'Your driving journeys will appear '
                            'here after you publish a ride.',
                      )
                    else ...[
                      // Available history ki count show karo
                      Text(
                        totalRides == null
                            ? 'Showing ${rides.length} recent rides'
                            : 'Showing ${rides.length} '
                                  'of $totalRides rides',

                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Har actual ride ka card generate karo
                      for (final ride in rides) _rideCard(ride),
                    ],

                    const SizedBox(height: 15),

                    _informationCard(
                      title: 'Completed rides will be shown here.',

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
