import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/rider_screen_layout.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/Screens/Rider/rider_search_flow.dart';

class RiderJourneyScreen extends StatefulWidget {
  final RiderRideService service;
  final RiderBooking booking;
  const RiderJourneyScreen({
    super.key,
    required this.service,
    required this.booking,
  });
  @override
  State<RiderJourneyScreen> createState() => _RiderJourneyScreenState();
}

class _RiderJourneyScreenState extends State<RiderJourneyScreen> {
  Timer? _timer;
  bool _processing = false;
  String? _error;
  RiderBooking get _booking => widget.booking;
  MockRiderRideService? get _mock => widget.service is MockRiderRideService
      ? widget.service as MockRiderRideService
      : null;
  @override
  void initState() {
    super.initState();
    // Demo timer sirf marker ko move karta hai, booking status khud accept nahi hota.
    if (widget.service is IisRiderRideService) {
      _refreshServerStatus();
      _timer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => _refreshServerStatus(),
      );
    }
    if (_mock != null) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (!_booking.stage.isTerminal &&
            _booking.stage != RiderBookingStage.pending) {
          _mock!.advanceSamplePosition(_booking);
        }
      });
    }
  }

  bool _refreshingServer = false;
  bool _approvingFare = false;

  Future<void> _refreshServerStatus() async {
    final service = widget.service;
    if (service is! IisRiderRideService || _refreshingServer) return;
    if (_booking.stage.isTerminal) {
      _timer?.cancel();
      return;
    }
    _refreshingServer = true;
    try {
      await service.refresh(_booking);
      if (mounted) setState(() {});
    } catch (_) {
      // Agla poll dobara koshish karega.
    } finally {
      _refreshingServer = false;
    }
  }

  Future<void> _approveFare() async {
    final service = widget.service;
    if (service is! IisRiderRideService || _approvingFare) return;
    setState(() => _approvingFare = true);
    try {
      final quote = await service.quote(_booking);
      if (!mounted) return;
      final accept = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Approve fare'),
          content: Text('Maximum contribution: PKR ${quote['amount']}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Not Now'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Approve'),
            ),
          ],
        ),
      );
      if (accept == true && mounted) await service.approve(_booking, quote);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          HumrahSnackBar(
            source: 'rider_journey_screen.dart:106',
            content: Text(error.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _approvingFare = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _cancel() async {
    if (_processing) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this ride request?'),
        content: const Text(
          'The server will confirm whether this request or booking can be cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep ride'),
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
      _processing = true;
      _error = null;
    });
    try {
      await widget.service.cancel(_booking);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _simulate(VoidCallback action) {
    try {
      action();
    } catch (error) {
      setState(() => _error = error.toString());
    }
  }

  Future<void> _verifyVehicle() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Verify your vehicle',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              riderNote('Check these details before getting in.'),
              riderInfo('DRIVER', _booking.offer.driverName),
              riderInfo('VEHICLE', _booking.offer.vehicle),
              riderInfo('NUMBER PLATE', _booking.offer.plate),
              const Divider(),
              const Text('Confirm the driver, vehicle and number plate match.'),
              TextButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  openRiderSafety(context);
                },
                child: const Text('Safety Help'),
              ),
              AppButton(
                title: 'Details Match',
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  void _otherRides() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RiderMatchingRidesScreen(
          service: widget.service,
          search: _booking.offer.search,
        ),
      ),
    );
  }

  void _summary() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        RiderTripSummarySheet(service: widget.service, booking: _booking),
  );
  void _penalty() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Penalty Details',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              riderInfo(
                'REASON',
                _booking.stage == RiderBookingStage.missed
                    ? 'Pickup missed'
                    : 'Rider cancellation',
              ),
              riderInfo('RELATED RIDE', _booking.offer.driverName),
              riderInfo('Pickup', _booking.offer.search.pickup.address),
              riderNote(
                'Sample policy status only. No financial penalty has been calculated or charged. Actual policy and amounts must come from the backend.',
              ),
              AppButton(
                title: 'Done',
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  String get _headline {
    switch (_booking.stage) {
      case RiderBookingStage.pending:
        return "Waiting for ${_booking.offer.driverName}'s response";
      case RiderBookingStage.waiting:
        return '${_booking.offer.driverName} is on the way to your pickup';
      case RiderBookingStage.approaching:
        return 'Your driver is approaching';
      case RiderBookingStage.arrivedAtPickup:
        return 'Your driver has arrived';
      case RiderBookingStage.onboard:
        return 'Your ride has started';
      case RiderBookingStage.active:
        return 'Ride in progress';
      case RiderBookingStage.approachingDropoff:
        return 'Your stop is coming up';
      case RiderBookingStage.arrivedAtDropoff:
        return 'Your destination has been reached.';
      case RiderBookingStage.completed:
        return 'Ride completed';
      case RiderBookingStage.declined:
        return "Your request wasn't accepted";
      case RiderBookingStage.expired:
        return 'Your request expired';
      case RiderBookingStage.cancelled:
        return 'Your ride has been cancelled';
      case RiderBookingStage.driverCancelled:
        return 'Your ride was cancelled by the driver';
      case RiderBookingStage.missed:
        return 'You missed your pickup';
    }
  }

  Widget _sampleControls() => ExpansionTile(
    title: const Text('Offline demo controls', style: TextStyle(fontSize: 12)),
    subtitle: const Text(
      'Simulated driver events; no real GPS or booking updates.',
      style: TextStyle(fontSize: 11),
    ),
    children: [
      if (_booking.stage == RiderBookingStage.pending)
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () => _simulate(
                () => _mock!.simulateDriverResponse(
                  _booking,
                  RiderBookingStage.waiting,
                ),
              ),
              child: const Text('Simulate Accept'),
            ),
            TextButton(
              onPressed: () => _simulate(
                () => _mock!.simulateDriverResponse(
                  _booking,
                  RiderBookingStage.declined,
                ),
              ),
              child: const Text('Simulate Decline'),
            ),
            TextButton(
              onPressed: () => _simulate(
                () => _mock!.simulateDriverResponse(
                  _booking,
                  RiderBookingStage.expired,
                ),
              ),
              child: const Text('Simulate Expiry'),
            ),
          ],
        ),
      if (!_booking.stage.isTerminal &&
          _booking.stage != RiderBookingStage.pending)
        TextButton(
          onPressed: () => _simulate(() => _mock!.simulateNextStage(_booking)),
          child: const Text('Simulate Next Stage'),
        ),
      if ({
        RiderBookingStage.waiting,
        RiderBookingStage.approaching,
        RiderBookingStage.arrivedAtPickup,
      }.contains(_booking.stage))
        TextButton(
          onPressed: () => _simulate(
            () => _mock!.simulateEndedBooking(
              _booking,
              RiderBookingStage.driverCancelled,
            ),
          ),
          child: const Text('Simulate Driver Cancellation'),
        ),
      if (_booking.stage == RiderBookingStage.arrivedAtPickup)
        TextButton(
          onPressed: () => _simulate(
            () =>
                _mock!.simulateEndedBooking(_booking, RiderBookingStage.missed),
          ),
          child: const Text('Simulate Missed Pickup'),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.service,
    builder: (context, _) {
      final stage = _booking.stage;
      final pending = stage == RiderBookingStage.pending;
      final tracking =
          !stage.isTerminal && !pending || stage == RiderBookingStage.completed;
      final canCancel =
          {
            RiderBookingStage.pending,
            RiderBookingStage.waiting,
            RiderBookingStage.approaching,
            RiderBookingStage.arrivedAtPickup,
          }.contains(stage) &&
          (!_booking.offer.isServerOffer ||
              pending ||
              _booking.rideStatus == 'Published');
      final updated = _booking.lastLocationUpdate;
      final stale =
          updated != null &&
          DateTime.now().difference(updated) > const Duration(seconds: 30);
      return RiderPage(
        title: pending ? 'Request sent' : stage.label,
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_mock == null && pending && _booking.approvedFare == null)
              AppButton(
                title: 'Review fare quote',
                isLoading: _approvingFare,
                onPressed: _approvingFare || _processing ? null : _approveFare,
              ),
            if (canCancel)
              AppButton(
                title: pending ? 'Cancel Request' : 'Cancel Ride',
                variant: AppButtonVariant.outlined,
                isLoading: _processing,
                onPressed: _cancel,
              ),
            if (stage == RiderBookingStage.completed)
              AppButton(title: 'View Trip Summary', onPressed: _summary),
            if (stage.isTerminal && stage != RiderBookingStage.completed) ...[
              AppButton(
                title:
                    stage == RiderBookingStage.declined ||
                        stage == RiderBookingStage.expired
                    ? 'View Other Rides'
                    : 'Find Another Ride',
                onPressed: _otherRides,
              ),
              const SizedBox(height: 8),
              AppButton(
                title: 'Back to Home',
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              ),
            ],
          ],
        ),
        children: [
          if (pending)
            RiderCard(
              selected: true,
              children: [
                const SizedBox(height: 12),
                const Center(
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.cream,
                    child: Icon(
                      Icons.schedule_rounded,
                      color: AppColors.orange,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    _booking.offer.driverName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const _WaitingDots(),
                const SizedBox(height: 24),
                Text(
                  _headline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                riderNote(
                  'Your seat is confirmed when the driver accepts your request.',
                ),
              ],
            )
          else ...[
            if (tracking) ...[
              SizedBox(
                height: 260,
                child: RouteMap(
                  pickupPoint: _booking.offer.search.pickup.point,
                  destinationPoint: _booking.offer.search.destination.point,
                  stopovers: const [],
                  routePoints:
                      _mock?.sampleRoute(_booking) ?? _booking.trackingRoute,
                  vehiclePoint: _booking.driverPoint,
                ),
              ),
              const SizedBox(height: 12),
            ],
            RiderCard(
              selected: true,
              children: [
                const Icon(Icons.route_rounded, color: AppColors.orange),
                const SizedBox(height: 8),
                Text(
                  _headline,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (stage == RiderBookingStage.declined ||
                stage == RiderBookingStage.expired)
              riderNote(
                'No seat was confirmed. You can choose another matching ride.',
              ),
            if (stage == RiderBookingStage.missed)
              riderNote(
                'The sample pickup window ended before you were confirmed onboard.',
              ),
            RiderCard(
              children: [
                riderInfo('Driver', _booking.offer.driverName),
                riderInfo('Vehicle', _booking.offer.vehicle),
                riderInfo('Number plate', _booking.offer.plate),
                const Divider(),
                riderInfo('Pickup', _booking.offer.search.pickup.address),
                riderInfo(
                  'Drop-off',
                  _booking.offer.search.destination.address,
                ),
                riderInfo(
                  'Your seats',
                  _booking.offer.isServerOffer
                      ? (_booking.assignedSeatNumbers.isEmpty
                            ? 'No seats assigned'
                            : _booking.assignedSeatNumbers.join(', '))
                      : _booking.offer.search.seats
                            .map((s) => s.label)
                            .join(', '),
                ),
                riderInfo(
                  stage == RiderBookingStage.completed
                      ? (_booking.offer.isServerOffer
                            ? 'Final contribution'
                            : 'Sample final contribution')
                      : (_booking.lockedFare == null
                            ? 'Estimated contribution'
                            : 'Locked contribution'),
                  _booking.offer.isServerOffer
                      ? (_booking.finalFare ??
                                    _booking.lockedFare ??
                                    _booking.approvedFare) ==
                                null
                            ? 'Fare unavailable'
                            : 'PKR ${_booking.finalFare ?? _booking.lockedFare ?? _booking.approvedFare}'
                      : 'PKR ${(_booking.offer.contributionPkr * _booking.offer.search.seats.length * (stage == RiderBookingStage.completed ? 0.94 : 1)).round()}',
                ),
              ],
            ),
            if (stage == RiderBookingStage.arrivedAtPickup)
              AppButton(
                title: 'Verify Vehicle',
                variant: AppButtonVariant.outlined,
                onPressed: _verifyVehicle,
              ),
            if (tracking && !stage.isTerminal) ...[
              const SizedBox(height: 12),
              riderNote(
                '${_mock != null ? 'Simulated tracking' : 'Driver location'} · ${updated == null ? 'Location unavailable.' : 'Last update: ${TimeOfDay.fromDateTime(updated).format(context)}'}',
              ),
              if (_booking.driverPoint == null)
                riderNote('Driver location is currently unavailable.'),
              if (stale)
                const Text(
                  'Location update is stale. Waiting for a new location.',
                  style: TextStyle(color: Colors.deepOrange),
                ),
              riderInfo(
                _mock == null ? 'Estimated arrival' : 'Sample ETA',
                _mock == null
                    ? (_booking.estimatedArrival == null
                          ? 'Unavailable'
                          : '${_booking.estimatedArrival!.inMinutes} min')
                    : stage == RiderBookingStage.waiting
                    ? '8 min'
                    : stage == RiderBookingStage.approaching
                    ? '2 min'
                    : stage == RiderBookingStage.active
                    ? '12 min'
                    : stage == RiderBookingStage.approachingDropoff
                    ? '3 min'
                    : 'At stop',
              ),
            ],
            if (stage == RiderBookingStage.missed ||
                stage == RiderBookingStage.cancelled)
              TextButton(
                onPressed: _penalty,
                child: const Text('View Penalty Details'),
              ),
          ],
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          if (_mock != null && !stage.isTerminal) _sampleControls(),
          const SizedBox(height: 8),
          if (_mock != null)
            riderNote(
              'Offline demo · Requests, booking state, location, ETA and contributions are simulated.',
            ),
          if (_mock == null && pending)
            riderNote(
              _booking.approvedFare == null
                  ? 'Review and approve your fare quote so the Driver can accept your request.'
                  : 'Your fare is approved. Waiting for the Driver to accept your request.',
            ),
        ],
      );
    },
  );
}

class _WaitingDots extends StatefulWidget {
  const _WaitingDots();
  @override
  State<_WaitingDots> createState() => _WaitingDotsState();
}

class _WaitingDotsState extends State<_WaitingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _opacity(int dot) {
    if (MediaQuery.disableAnimationsOf(context)) return 1;
    const values = [
      [0.9, 0.25, 0.25],
      [0.25, 0.9, 0.25],
      [0.25, 0.25, 0.9],
    ];
    final tick = _controller.value * 12;
    final start = tick.floor() % 3;
    final fraction = Curves.easeInOut.transform(tick - tick.floor());
    final a = values[dot][start];
    final b = values[dot][(start + 1) % 3];
    return (a + (b - a) * fraction) / 0.9;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, _) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Opacity(
            opacity: _opacity(index),
            child: SvgPicture.asset('assets/images/figma_waiting_dot1.svg'),
          ),
        ),
      ),
    ),
  );
}

class RiderTripSummarySheet extends StatefulWidget {
  final RiderRideService service;
  final RiderBooking booking;
  const RiderTripSummarySheet({
    super.key,
    required this.service,
    required this.booking,
  });
  @override
  State<RiderTripSummarySheet> createState() => _RiderTripSummarySheetState();
}

class _RiderTripSummarySheetState extends State<RiderTripSummarySheet> {
  late final TextEditingController _comment = TextEditingController(
    text: widget.booking.review,
  );
  late int _rating = widget.booking.rating ?? 0;
  late final Set<String> _tags = Set.of(widget.booking.feedback);
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _rating == 0) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.rate(widget.booking, _rating, _comment.text, _tags);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to save the rating. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final live = widget.booking.offer.isServerOffer;
    final estimate =
        widget.booking.offer.contributionPkr *
        widget.booking.offer.search.seats.length;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Trip Summary',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close summary',
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  riderNote(
                    live ? 'Ride completed' : 'Ride completed · Offline demo',
                  ),
                  RiderCard(
                    children: [
                      riderInfo('Driver', widget.booking.offer.driverName),
                      riderInfo('Vehicle', widget.booking.offer.vehicle),
                      riderInfo(
                        'Route',
                        '${widget.booking.offer.search.pickup.address} → ${widget.booking.offer.search.destination.address}',
                      ),
                      const Divider(),
                      const Text(
                        'Contribution Summary',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (live)
                        riderInfo(
                          'Final contribution',
                          widget.booking.finalFare == null
                              ? 'Unavailable'
                              : 'PKR ${widget.booking.finalFare}',
                        ),
                      if (!live) ...[
                        riderInfo(
                          'Sample shared contribution',
                          'PKR ${(estimate * .8).round()}',
                        ),
                        riderInfo(
                          'Sample detour contribution',
                          'PKR ${(estimate * .08).round()}',
                        ),
                        riderInfo(
                          'Sample platform fee',
                          'PKR ${(estimate * .06).round()}',
                        ),
                        const Divider(),
                        riderInfo(
                          'Sample Final Contribution',
                          'PKR ${(estimate * .94).round()}',
                        ),
                      ],
                    ],
                  ),
                  const Text(
                    'Rate your driver',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      5,
                      (index) => Flexible(
                        child: IconButton(
                          tooltip: 'Rate ${index + 1} star',
                          onPressed: _saving
                              ? null
                              : () => setState(() => _rating = index + 1),
                          icon: Icon(
                            index < _rating ? Icons.star : Icons.star_border,
                            color: AppColors.orange,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: ['Safe driving', 'On time', 'Friendly']
                        .map(
                          (tag) => FilterChip(
                            label: Text(tag),
                            selected: _tags.contains(tag),
                            onSelected: _saving
                                ? null
                                : (selected) => setState(() {
                                    selected
                                        ? _tags.add(tag)
                                        : _tags.remove(tag);
                                  }),
                          ),
                        )
                        .toList(),
                  ),
                  TextField(
                    controller: _comment,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Add a comment (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_error != null)
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        title: 'Not now',
                        variant: AppButtonVariant.outlined,
                        onPressed: _saving
                            ? null
                            : () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppButton(
                        title: 'Submit Rating',
                        fontSize: 13,
                        isLoading: _saving,
                        onPressed: _rating == 0 ? null : _save,
                      ),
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
