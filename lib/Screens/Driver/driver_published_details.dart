import 'package:fyp/Screens/Driver/driver_rider_ratings.dart';
import 'package:flutter/material.dart';
import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/services/ride_publish_service.dart';
import 'package:fyp/services/driver_ride_requests_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/Screens/Driver/driver_ride_requests.dart';
import 'package:fyp/Screens/Driver/driver_pre_pickup.dart';
import 'package:fyp/Screens/Common/safety_security_screen.dart';

class DriverPublishedDetailsScreen extends StatefulWidget {
  final PublishedRide publishedRide;
  final DriverRideRequestsService requestsService;
  const DriverPublishedDetailsScreen({
    super.key,
    required this.publishedRide,
    required this.requestsService,
  });
  @override
  State<DriverPublishedDetailsScreen> createState() =>
      _DriverPublishedDetailsScreenState();
}

class _DriverPublishedDetailsScreenState
    extends State<DriverPublishedDetailsScreen> {
  bool _cancelling = false;
  String? _error;
  Future<void> _cancel() async {
    if (_cancelling) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Ride?'),
        content: const Text(
          'This offline ride will no longer accept riders. Any allocated seats will be released.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Ride'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel Ride'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _cancelling = true;
      _error = null;
    });
    try {
      await widget.requestsService.cancelRide();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  Widget _card(List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.requestsService,
    builder: (context, _) {
      final service = widget.requestsService;
      final ride = widget.publishedRide;
      final draft = ride.draft;
      final accepted = service.requests
          .where(
            (r) =>
                r.status == DriverRequestStatus.accepted ||
                r.status == DriverRequestStatus.onboard,
          )
          .toList();
      final closed = service.rideCompleted || service.rideCancelled;
      final departure =
          draft.rideDetails?.scheduledDeparture ?? ride.publishedAt;
      final date =
          '${MaterialLocalizations.of(context).formatMediumDate(departure)} · ${TimeOfDay.fromDateTime(departure).format(context)}';
      return Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          child: Column(
            children: [
              if (service.rideCompleted) DriverRiderRatings(service: service),

              HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: true,
                onMenuTap: () => Navigator.pop(context),
                onSafetyTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SafetySecurityScreen(),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      service.rideCancelled
                          ? 'Ride cancelled'
                          : service.rideCompleted
                          ? 'Ride completed'
                          : 'Published Ride',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _card([
                      const Text(
                        'Journey Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _row('From', draft.pickupText),
                      _row('To', draft.destinationText),
                      Text(date, style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 150,
                        child: RouteMap(
                          pickupPoint: draft.pickupPoint,
                          destinationPoint: draft.destinationPoint,
                          stopovers: draft.stopovers,
                          routePoints: draft.selectedRoute.points,
                        ),
                      ),
                    ]),
                    _card([
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Riders',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${service.pendingCount} pending requests',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (accepted.isEmpty)
                        const Text(
                          'No accepted riders yet.',
                          style: TextStyle(color: AppColors.grey, fontSize: 12),
                        ),
                      ...accepted.map(
                        (rider) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(rider.riderName),
                          subtitle: Text(rider.status.label),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: rider.status == DriverRequestStatus.accepted
                              ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DriverPrePickupScreen(
                                      publishedRide: ride,
                                      acceptedRequest: rider,
                                      requestsService: service,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                      if (!closed)
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DriverRideRequestsScreen(
                                publishedRide: ride,
                                service: service,
                              ),
                            ),
                          ),
                          child: const Text('View Ride Requests'),
                        ),
                    ]),
                    _card([
                      const Text(
                        'Ride details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _row(
                        'Vehicle',
                        '${draft.vehicleConfiguration?.vehicle.name ?? 'Vehicle'} · ${draft.vehicleConfiguration?.vehicle.registrationNumber ?? ''}',
                      ),
                      const Divider(height: 1),
                      _row('Seats', '${service.acceptedSeats} seats allocated'),
                      const Divider(height: 1),
                      _row(
                        'Luggage',
                        draft.vehicleConfiguration?.luggage.label ?? 'None',
                      ),
                      const Divider(height: 1),
                      _row(
                        'Journey Cost',
                        'PKR ${(draft.rideDetails?.journeyCostPkr ?? 0).round()}',
                      ),
                      const Divider(height: 1),
                      _row(
                        'Visibility',
                        draft.rideDetails?.visibility.name ?? 'Public',
                      ),
                    ]),
                    const Text(
                      'Offline demo · No payment, notification or backend publication is performed here.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),
                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: AppButton(
                  title: closed ? 'Back to My Rides' : 'Cancel Ride',
                  variant: AppButtonVariant.outlined,
                  isLoading: _cancelling,
                  onPressed: closed
                      ? () => Navigator.pop(context)
                      : service.rideStartedAt == null
                      ? _cancel
                      : null,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
