import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driver_published_details.dart';
import 'package:fyp/services/driver_ride_session.dart';

import 'package:fyp/Screens/Driver/driver_ride_requests.dart';

import 'package:fyp/models/ride_details_configuration.dart';
import 'package:fyp/services/driver_ride_requests_service.dart';
import 'package:fyp/services/ride_publish_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRidePublishedScreen extends StatefulWidget {
  final PublishedRide publishedRide;

  // Future mein real service inject kar sakte hain.
  final DriverRideRequestsService? requestsService;

  const DriverRidePublishedScreen({
    super.key,
    required this.publishedRide,
    this.requestsService,
  });

  @override
  State<DriverRidePublishedScreen> createState() =>
      _DriverRidePublishedScreenState();
}

class _DriverRidePublishedScreenState extends State<DriverRidePublishedScreen> {
  late final DriverRideRequestsService _requests;

  @override
  void initState() {
    super.initState();

    // Agar parent ne service nahi di to
    // mock service create karo.

    _requests =
        widget.requestsService ??
        DriverRideSession.instance.register(widget.publishedRide);
  }

  // =========================================
  // DEPARTURE FORMAT
  // =========================================

  String _departureText() {
    final details = widget.publishedRide.draft.rideDetails;

    if (details == null || details.departureMode == DepartureMode.leaveNow) {
      return 'Leave Now';
    }

    final date = details.scheduledDeparture;
    if (date == null) return '-';

    final d = MaterialLocalizations.of(context).formatMediumDate(date);

    final t = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(date));

    return '$d · $t';
  }

  // =========================================
  // VIEW RIDE REQUESTS
  // =========================================

  void _openRideRequests() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverRideRequestsScreen(
          publishedRide: widget.publishedRide,

          // SAME service instance pass karo.
          service: _requests,
        ),
      ),
    );
  }

  // =========================================
  // VIEW PUBLISHED RIDE DETAILS
  // =========================================

  void _showRideDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverPublishedDetailsScreen(
          publishedRide: widget.publishedRide,
          requestsService: _requests,
        ),
      ),
    );
  }

  // =========================================
  // REFRESH REQUESTS
  // =========================================

  Future<void> _refresh() async {
    try {
      await _requests.refresh();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'driver_ride_published.dart:116',
          content: Text('Refresh failed: $error'),
        ),
      );
    }
  }

  // =========================================
  // PUBLISHED RIDE SUMMARY
  // =========================================

  Widget _rideSummary() {
    final draft = widget.publishedRide.draft;

    return Container(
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
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Published Ride',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),

              Text(
                'Published',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              const Icon(Icons.circle, color: Colors.green, size: 13),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  draft.pickupText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.only(left: 6),
            child: SizedBox(
              height: 22,
              child: VerticalDivider(color: AppColors.border, thickness: 2),
            ),
          ),

          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.orange, size: 18),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  draft.destinationText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const Divider(height: 28),

          _summaryRow('Departure', _departureText()),

          const SizedBox(height: 14),

          _summaryRow(
            'Remaining Seats',
            '${_requests.remainingSeats} seats remaining',
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
        ),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }

  // =========================================
  // WAITING FOR RIDER REQUESTS
  // =========================================

  Widget _waitingCard() {
    final pending = _requests.pendingCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Waiting for Ride Requests',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Text(
            '$pending pending request${pending == 1 ? '' : 's'}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 10),

          if (pending == 0)
            const Text(
              'No ride requests yet.\n'
              'You’ll see requests here when '
              'eligible riders ask to join.',
              style: TextStyle(fontSize: 12, color: AppColors.grey),
            )
          else
            Text(
              '$pending rider request${pending == 1 ? '' : 's'} '
              'waiting for your decision.',
              style: const TextStyle(fontSize: 12, color: AppColors.grey),
            ),

          if (_requests.remainingSeats == 0) ...[
            const SizedBox(height: 12),

            const Text(
              'All offered seats are allocated '
              'to accepted bookings.',
              style: TextStyle(color: AppColors.orange, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================
  // ERROR AND RECONNECT UI
  // =========================================

  Widget _connectionStatus() {
    if (_requests.isConnected && _requests.lastError == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _requests.isConnected
                ? 'Unable to refresh ride details'
                : 'Live updates temporarily unavailable',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 7),

          const Text(
            'Your last confirmed ride details '
            'remain available. Try again.',
            style: TextStyle(fontSize: 12),
          ),

          TextButton(
            onPressed: _requests.isRefreshing ? null : _refresh,
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  // =========================================
  // MAIN SCREEN
  // =========================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _requests,

      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.cream,

          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),

                  child: HumRahTopBar(
                    showBackButton: true,
                    safetyIconOnly: true,

                    // Publish already ho chuki hai.
                    // Back se Review par dobara
                    // Publish allow nahi karna.
                    onMenuTap: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },

                    onSafetyTap: () {},
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,

                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),

                      padding: const EdgeInsets.all(20),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          const Center(
                            child: Icon(
                              Icons.check_circle,
                              size: 65,
                              color: Colors.green,
                            ),
                          ),

                          const SizedBox(height: 13),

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

                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          _connectionStatus(),

                          if (!_requests.isConnected ||
                              _requests.lastError != null)
                            const SizedBox(height: 14),

                          _rideSummary(),

                          const SizedBox(height: 16),

                          _waitingCard(),
                        ],
                      ),
                    ),
                  ),
                ),

                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),

                  child: Column(
                    children: [
                      AppButton(
                        title: 'View Ride Requests',
                        height: 54,
                        borderRadius: 12,
                        onPressed: _openRideRequests,
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,

                        child: OutlinedButton(
                          onPressed: _showRideDetails,
                          child: const Text('View Ride Details'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
