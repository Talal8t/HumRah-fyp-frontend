import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/screens/driver/activity/driver_ride_history_screen.dart';

class DriverActivityRatingsScreen extends StatelessWidget {
  // Driver ki offered rides
  // Data future mein RideShare records se milega
  final List<Map<String, dynamic>> driverRides;

  // Driver ko received ratings
  // Future mein Rating records se milegi
  final List<Map<String, dynamic>> receivedRatings;

  const DriverActivityRatingsScreen({
    super.key,
    this.driverRides = const [],
    this.receivedRatings = const [],
  });

  // ==========================================
  // COMPLETED RIDES
  // ==========================================
  List<Map<String, dynamic>> get completedRides {
    return driverRides.where((ride) {
      final status = ride['RideStatus']?.toString().trim().toLowerCase();

      return status == 'completed';
    }).toList();
  }

  // ==========================================
  // VALID RATINGS
  // ==========================================
  List<Map<String, dynamic>> get validRatings {
    return receivedRatings.where((rating) {
      final score = rating['Score'];

      // Sirf 1 se 5 tak valid rating accept karo
      return score is num && score >= 1 && score <= 5;
    }).toList();
  }

  // ==========================================
  // AVERAGE DRIVER RATING
  // ==========================================
  double? get averageRating {
    final ratings = validRatings;

    // Zero ratings hon to 0 stars fake show nahi karna
    if (ratings.isEmpty) return null;

    double total = 0;

    for (final rating in ratings) {
      total += (rating['Score'] as num).toDouble();
    }

    return total / ratings.length;
  }

  // ==========================================
  // WRITTEN RIDER REVIEWS
  // ==========================================
  List<Map<String, dynamic>> get writtenReviews {
    return validRatings.where((rating) {
      final review = rating['ReviewText']?.toString().trim() ?? '';

      return review.isNotEmpty;
    }).toList();
  }

  // Figma ke overview fields ka generic widget
  Widget _detail({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          value,
          style: const TextStyle(
            color: AppColors.black,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Figma ke white card ka reusable decoration
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFFFFFEFC),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: AppColors.border),
    );
  }

  // Agar written review available ho to display karo
  Widget _reviewCard(Map<String, dynamic> rating) {
    final score = rating['Score'] as num;
    final review = rating['ReviewText'].toString().trim();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 20, color: AppColors.orange),

              const SizedBox(width: 6),

              Text(
                '${score.toStringAsFixed(1)} / 5',
                style: const TextStyle(
                  color: AppColors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            review,
            style: const TextStyle(
              color: AppColors.grey,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = completedRides.length;
    final rating = averageRating;
    final reviews = writtenReviews;

    // Actual ratings ki average calculate hogi
    final String ratingText = rating == null
        ? 'Not rated yet'
        : '${rating.toStringAsFixed(1)} / 5 '
              '(${validRatings.length} ratings)';

    final String reviewsText = reviews.isEmpty
        ? 'No reviews yet'
        : '${reviews.length} '
              '${reviews.length == 1 ? "review" : "reviews"}';

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah header
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {},
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // FIGMA TITLE
                    const Text(
                      'Driver Activity & Ratings',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Completed journeys and rider feedback.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // ======================================
                    // DRIVER OVERVIEW CARD
                    // ======================================
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: _cardDecoration(),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detail(label: 'DRIVER RATING', value: ratingText),

                          const SizedBox(height: 13),

                          const Divider(color: AppColors.border, height: 1),

                          const SizedBox(height: 13),

                          _detail(
                            label: 'COMPLETED RIDES',
                            value: '$completedCount',
                          ),

                          const SizedBox(height: 13),

                          _detail(label: 'RIDER REVIEWS', value: reviewsText),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ======================================
                    // NO COMPLETED RIDES EMPTY STATE
                    // ======================================
                    if (completedCount == 0)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: _cardDecoration(),

                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'No completed journeys',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              'Your ratings and completed journeys '
                              'will appear here after trips are finished.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // ======================================
                    // WRITTEN RIDER REVIEWS
                    // ======================================
                    if (reviews.isNotEmpty) ...[
                      const SizedBox(height: 15),

                      const Text(
                        'Rider Reviews',
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Database se aayi actual reviews display karo
                      for (final review in reviews) _reviewCard(review),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ======================================
      // FIGMA STICKY BOTTOM BUTTON
      // ======================================
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

          child: SizedBox(
            width: double.infinity,
            height: 54,

            child: ElevatedButton(
              onPressed: () {
                // Same completed ride data history mein bhejo
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DriverRideHistoryScreen(rides: driverRides),
                  ),
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              child: const Text(
                'View Ride History',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
