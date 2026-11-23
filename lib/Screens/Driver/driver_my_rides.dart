import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/services/driver_ride_session.dart';
import 'package:fyp/services/ride_publish_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/Screens/Driver/driver_published_details.dart';
import 'package:fyp/Screens/Driver/driver_journey_screen.dart';
import 'package:fyp/Screens/Driver/driver_pre_pickup.dart';
import 'package:fyp/Screens/Driver/driver_post_ride_flow.dart';

class DriverMyRidesScreen extends StatefulWidget {
  final DriverRideSession? session;
  final bool initialHistory;
  const DriverMyRidesScreen({
    super.key,
    this.session,
    this.initialHistory = false,
  });
  @override
  State<DriverMyRidesScreen> createState() => _DriverMyRidesScreenState();
}

class _DriverMyRidesScreenState extends State<DriverMyRidesScreen> {
  late bool _history = widget.initialHistory;
  DriverRideSession get _session =>
      widget.session ?? DriverRideSession.instance;

  @override
  void initState() {
    super.initState();
    if (widget.session == null) {
      _session.loadHistory().catchError((Object error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            HumrahSnackBar(
              source: 'driver_my_rides.dart:39',
              content: Text(error.toString()),
            ),
          );
        }
      });
    }
  }

  Future<void> _openRide(PublishedRide ride) async {
    final service = _session.requestsFor(ride.rideId);
    if (int.tryParse(ride.rideId) != null) {
      try {
        await service.refresh();
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            HumrahSnackBar(
              source: 'driver_my_rides.dart:57',
              content: Text(error.toString()),
            ),
          );
        }
        return;
      }
      if (!mounted) return;
    }
    final onboard = service.requests.where(
      (r) => r.status == DriverRequestStatus.onboard,
    );
    final accepted = service.requests.where(
      (r) => r.status == DriverRequestStatus.accepted,
    );
    final dropped = service.requests.where(
      (r) => r.status == DriverRequestStatus.droppedOff,
    );
    // Wohi service pass karo taa ke seats aur journey progress preserve rahein.
    Widget screen = DriverPublishedDetailsScreen(
      publishedRide: ride,
      requestsService: service,
    );
    if (onboard.isNotEmpty) {
      screen = DriverJourneyScreen(
        publishedRide: ride,
        requestsService: service,
        initialRiderId: onboard.first.id,
      );
    } else if (accepted.isNotEmpty) {
      screen = DriverPrePickupScreen(
        publishedRide: ride,
        requestsService: service,
        acceptedRequest: accepted.first,
      );
    } else if (dropped.isNotEmpty && !service.rideCompleted) {
      screen = DriverPostRideFlowScreen(
        publishedRide: ride,
        requestsService: service,
        droppedRider: dropped.last,
      );
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _card(PublishedRide ride) {
    final service = _session.requestsFor(ride.rideId);
    final draft = ride.draft;
    final completed = service.rideCompleted;
    final cancelled = service.rideCancelled;
    final started = service.rideStartedAt != null;
    final departure = draft.rideDetails?.scheduledDeparture ?? ride.publishedAt;
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatMediumDate(departure);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(departure),
    );
    final seats = service.remainingSeats;
    final pending = service.pendingCount;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F2),
        border: Border.all(color: AppColors.orange),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${draft.pickupText} → ${draft.destinationText}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Text(
            cancelled
                ? 'Ride cancelled'
                : completed
                ? 'Ride completed'
                : started
                ? 'Ride in progress'
                : 'Waiting for riders',
          ),
          const SizedBox(height: 8),
          Text(
            '$date · $time',
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Text(draft.vehicleConfiguration?.vehicle.name ?? 'Vehicle'),
          const SizedBox(height: 8),
          Text('$seats seats available · $pending pending requests'),
          const SizedBox(height: 8),
          const Text(
            'Offline demo ride',
            style: TextStyle(fontSize: 11, color: AppColors.grey),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _openRide(ride),
              child: Text(started ? 'View Active Ride →' : 'View Ride →'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _session,
    builder: (context, _) {
      final rides = _session.rides
          .where(
            (ride) =>
                (_session.requestsFor(ride.rideId).rideCompleted ||
                    _session.requestsFor(ride.rideId).rideCancelled) ==
                _history,
          )
          .toList()
          .reversed
          .toList();
      return Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          child: Column(
            children: [
              HumRahTopBar(
                showBackButton: true,
                onMenuTap: () => Navigator.pop(context),
                onSafetyTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  HumrahSnackBar(
                    source: 'driver_my_rides.dart:191',
                    content: Text(
                      'Use the Safety & Security section in your profile.',
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Center(
                      child: Text(
                        '● DRIVER MODE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'My Rides',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            title: 'Current & Upcoming',
                            fontSize: 12,
                            variant: _history
                                ? AppButtonVariant.outlined
                                : AppButtonVariant.primary,
                            onPressed: () => setState(() => _history = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AppButton(
                            title: 'History',
                            variant: _history
                                ? AppButtonVariant.primary
                                : AppButtonVariant.outlined,
                            onPressed: () => setState(() => _history = true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (rides.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Text(
                          _history ? 'No completed rides yet.' : 'No published rides yet. Offer a ride from Home to see it here.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ...rides.map(_card),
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
