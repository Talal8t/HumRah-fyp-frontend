import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_activity_service.dart';

import 'driver_ride_history_screen.dart';

class DriverActivityRatingsScreen extends StatefulWidget {
  final bool isRider;

  const DriverActivityRatingsScreen({super.key, this.isRider = false});

  @override
  State<DriverActivityRatingsScreen> createState() =>
      _DriverActivityRatingsScreenState();
}

class _DriverActivityRatingsScreenState
    extends State<DriverActivityRatingsScreen> {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final activityService = ProfileActivityService(
    protectedApi: protectedApi,
  );

  // Backend se received activity information
  int _totalRides = 0;
  int _completedRides = 0;
  int _ratingCount = 0;

  double? _averageRating;

  List<Map<String, dynamic>> _history = [];
  List<Map<String, dynamic>> _receivedRatings = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Screen open hote hi API call karo
    loadActivity();
  }

  // ==========================================
  // LOAD ACTUAL DRIVER ACTIVITY
  // ==========================================

  Future<void> loadActivity() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = widget.isRider
          ? await activityService.getRiderActivity()
          : await activityService.getDriverActivity();
      // JSON lists ko Dart Maps ki list mein convert karo
      final history = List<Map<String, dynamic>>.from(result['history']);

      final ratings = List<Map<String, dynamic>>.from(
        result['receivedRatings'],
      );

      if (!mounted) return;

      setState(() {
        // Backend calculated values directly use karo
        _totalRides = result['totalRides'];

        _completedRides = result['completedRides'];

        _ratingCount = result['ratingCount'];

        // Rating null bhi ho sakti hai
        _averageRating = (result['averageRating'] as num?)?.toDouble();

        _history = history;

        _receivedRatings = ratings;
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load driver activity.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // DRIVER RATING TEXT
  // ==========================================

  String get _ratingText {
    if (_averageRating == null) {
      return 'Not rated yet';
    }

    return '${_averageRating!.toStringAsFixed(1)} / 5';
  }

  // ==========================================
  // FORMAT DATE
  // ==========================================

  String _formatDate(dynamic value) {
    if (value == null) {
      return 'Date unavailable';
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) {
      return 'Date unavailable';
    }

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  // ==========================================
  // OPEN RIDE HISTORY
  // ==========================================

  Future<void> _openRideHistory() async {
    // Loading ya API error ke waqt screen open na karo
    if (_isLoading || _errorMessage != null) {
      return;
    }

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) => DriverRideHistoryScreen(
          // Backend se received ride history
          rides: _history,

          // Backend se received total rides
          totalRides: _totalRides,
        ),
      ),
    );

    if (!mounted) return;

    // Wapas aane par latest activity retrieve karo
    await loadActivity();
  }

  // ==========================================
  // REUSABLE DETAIL
  // ==========================================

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

  // ==========================================
  // COMMON CARD DESIGN
  // ==========================================

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFFFFFEFC),

      borderRadius: BorderRadius.circular(17),

      border: Border.all(color: AppColors.border),
    );
  }

  // ==========================================
  // DRIVER OVERVIEW CARD
  // ==========================================

  Widget _buildOverviewCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            widget.isRider ? 'RIDER RATING' : 'DRIVER RATING',

            style: TextStyle(
              color: AppColors.grey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.orange, size: 27),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  _ratingText,

                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            '$_ratingCount received ratings',

            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),

          const SizedBox(height: 13),

          const Divider(color: AppColors.border, height: 1),

          const SizedBox(height: 13),

          _detail(label: 'TOTAL RIDES', value: '$_totalRides'),

          const SizedBox(height: 13),

          _detail(label: 'COMPLETED RIDES', value: '$_completedRides'),
        ],
      ),
    );
  }

  // ==========================================
  // EMPTY STATE CARD
  // ==========================================

  Widget _emptyCard(String title, String message) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            title,

            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            message,

            style: const TextStyle(
              fontSize: 12,
              color: AppColors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // RECEIVED RATING CARD
  // ==========================================

  Widget _reviewCard(Map<String, dynamic> rating) {
    final score = rating['score'];

    final review = rating['reviewText']?.toString().trim() ?? '';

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
                score is num
                    ? '${score.toStringAsFixed(1)} / 5'
                    : 'Rating unavailable',

                style: const TextStyle(
                  color: AppColors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Spacer(),

              Text(
                _formatDate(rating['createdAt']),

                style: const TextStyle(color: AppColors.grey, fontSize: 11),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Written review optional hai
          Text(
            review.isEmpty ? 'No written review' : review,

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
  void dispose() {
    api.close();

    super.dispose();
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

              onSafetyTap: () {
                HumRahTopBar.openSafetyCentre(context);
              },
            ),

            Expanded(
              child: RefreshIndicator(
                color: AppColors.orange,

                onRefresh: loadActivity,

                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),

                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        widget.isRider
                            ? 'Rider Activity & Ratings'
                            : 'Driver Activity & Ratings',

                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        widget.isRider
                            ? 'Completed journeys and driver feedback.'
                            : 'Completed journeys and rider feedback.'
                                  'Completed journeys and rider feedback.',

                        style: TextStyle(fontSize: 12, color: AppColors.grey),
                      ),

                      const SizedBox(height: 15),

                      // LOADING STATE
                      if (_isLoading)
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.orange,
                          ),
                        )
                      // ERROR STATE
                      else if (_errorMessage != null) ...[
                        Center(
                          child: Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                        ),

                        Center(
                          child: TextButton(
                            onPressed: loadActivity,

                            child: const Text('Retry'),
                          ),
                        ),
                      ]
                      // ACTUAL DATABASE DATA
                      else ...[
                        _buildOverviewCard(),

                        const SizedBox(height: 15),

                        // COMPLETED RIDES EMPTY STATE
                        if (_completedRides == 0) ...[
                          _emptyCard(
                            'No completed journeys',
                            'Your completed journeys will '
                                'appear here after trips are finished.',
                          ),

                          const SizedBox(height: 15),
                        ],

                        // RECEIVED RATINGS
                        Text(
                          widget.isRider
                              ? 'Recent Driver Feedback'
                              : 'Recent Rider Feedback',

                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 12),

                        if (_receivedRatings.isEmpty)
                          _emptyCard(
                            'No recent ratings',
                            'Received rider feedback will '
                                'appear here.',
                          )
                        else ...[
                          Text(
                            'Showing ${_receivedRatings.length} '
                            'of $_ratingCount ratings',

                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 12),

                          for (final rating in _receivedRatings)
                            _reviewCard(rating),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // STICKY RIDE HISTORY BUTTON
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

          child: SizedBox(
            width: double.infinity,
            height: 54,

            child: ElevatedButton(
              onPressed: _isLoading || _errorMessage != null
                  ? null
                  : _openRideHistory,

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

                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
