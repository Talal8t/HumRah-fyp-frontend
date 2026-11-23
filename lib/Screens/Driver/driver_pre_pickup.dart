import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driver_journey_screen.dart';
import 'package:fyp/Screens/Driver/driver_pickup_waiting.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/helpers/route_setup_helper.dart';
import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/models/road_route.dart';
import 'package:fyp/models/stopover.dart';

import 'package:fyp/services/driver_ride_requests_service.dart';
import 'package:fyp/services/ride_publish_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverPrePickupScreen extends StatefulWidget {
  final PublishedRide publishedRide;
  final DriverRideRequest acceptedRequest;
  final DriverRideRequestsService requestsService;

  const DriverPrePickupScreen({
    super.key,
    required this.publishedRide,
    required this.acceptedRequest,
    required this.requestsService,
  });

  @override
  State<DriverPrePickupScreen> createState() => _DriverPrePickupScreenState();
}

class _DriverPrePickupScreenState extends State<DriverPrePickupScreen> {
  // Existing route aur GPS services reuse hongi.
  final RouteSetupHelper _routeHelper = RouteSetupHelper();

  LatLng? _driverPoint;
  RoadRoute? _routeToPickup;

  bool _isLoading = false;
  String? _error;

  // GPS se pickup ki direct distance.
  double? _directDistanceMeters;

  // Demo message draft only.
  String _messageDraft = '';

  int _loadVersion = 0;

  LatLng? get _riderPickup => widget.acceptedRequest.pickupPoint;

  bool get _isAtPickup {
    final distance = _directDistanceMeters;

    // 30m ki proximity sirf map preview ke liye.
    // Arrival confirmation separate hogi.
    return distance != null && distance <= 30;
  }

  bool get _canNavigate {
    return !_isLoading &&
        _driverPoint != null &&
        _riderPickup != null &&
        (_routeToPickup != null || _isAtPickup);
  }

  // =========================================
  // INITIALIZE
  // =========================================

  @override
  void initState() {
    super.initState();

    // Screen khulte hi driver GPS aur route lo.
    unawaited(_loadPickupRoute());
  }

  @override
  void dispose() {
    ++_loadVersion;
    _routeHelper.dispose();
    super.dispose();
  }

  // =========================================
  // GPS -> RIDER PICKUP ROAD ROUTE
  // =========================================

  Future<void> _loadPickupRoute() async {
    final version = ++_loadVersion;
    final pickup = _riderPickup;

    if (pickup == null) {
      setState(() {
        _isLoading = false;
        _error = 'Precise rider pickup coordinates are unavailable.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _routeToPickup = null;
      _driverPoint = null;
      _directDistanceMeters = null;
    });

    try {
      // Device ki REAL GPS location lo.
      final currentLocation = kDebugMode && _demoArrivalEnabled
          ? pickup
          : await _routeHelper.getCurrentLocation();

      if (!mounted || version != _loadVersion) {
        return;
      }

      final directMeters = const Distance().as(
        LengthUnit.Meter,
        currentLocation,
        pickup,
      );

      RoadRoute? calculatedRoute;

      // Bohat paas ho to unnecessary routing
      // API request avoid karo.
      if (directMeters > 30) {
        calculatedRoute = await _routeHelper.calculateBestRoute(
          pickup: currentLocation,
          destination: pickup,
          stopovers: const <Stopover>[],
        );

        if (!mounted || version != _loadVersion) {
          return;
        }

        if (calculatedRoute == null || calculatedRoute.points.length < 2) {
          throw StateError('A road route to the pickup was not found.');
        }
      }

      setState(() {
        _driverPoint = currentLocation;
        _directDistanceMeters = directMeters;
        _routeToPickup = calculatedRoute;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || version != _loadVersion) {
        return;
      }

      debugPrint('Pre-pickup routing error: $error');

      setState(() {
        _isLoading = false;
        _error =
            'Could not load GPS or pickup route. '
            'Check location permission and internet.';
      });
    }
  }

  // =========================================
  // ROUTE METRICS
  // =========================================

  String get _etaText {
    if (_isAtPickup) return 'At pickup';

    final route = _routeToPickup;

    if (route == null) return '--';

    return '${route.durationMinutes.ceil()} min';
  }

  String get _distanceText {
    if (_isAtPickup) {
      return 'Nearby';
    }

    final route = _routeToPickup;

    if (route == null) return '--';

    if (route.distanceKm < 1) {
      return '${(route.distanceKm * 1000).round()} m away';
    }

    return '${route.distanceKm.toStringAsFixed(1)} km away';
  }

  String get _assignedSeats {
    final seats = widget.acceptedRequest.assignedSeats;

    if (seats.isEmpty) {
      return 'No seat assigned';
    }

    return seats.map((seat) => seat.label).join(', ');
  }

  // =========================================
  // MESSAGE RIDER — LOCAL DEMO
  // =========================================

  Future<void> _openMessageDraft() async {
    var draftText = _messageDraft;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Message ${widget.acceptedRequest.riderName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Demo mode: this message is saved '
                'locally in this screen only. '
                'It is not delivered to the rider.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: draftText,
                onChanged: (value) => draftText = value,
                maxLines: 3,
                maxLength: 200,
                decoration: const InputDecoration(
                  hintText: 'Write a message...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _messageDraft = draftText.trim();
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Save Draft'),
            ),
          ],
        );
      },
    );
  }

  // =========================================
  // CALL RIDER
  // =========================================

  void _showCallInformation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Call Rider'),
        content: const Text(
          'This demo request does not contain '
          'a verified rider phone number. '
          'No phone call has been initiated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // =========================================
  // VIEW ALL ACCEPTED PICKUPS
  // =========================================

  void _viewAllPickups() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: .70,
        child: ListenableBuilder(
          listenable: widget.requestsService,
          builder: (context, _) {
            final accepted = widget.requestsService.requests
                .where(
                  (request) => request.status == DriverRequestStatus.accepted,
                )
                .toList();
            final next = accepted.indexWhere(
              (r) => r.id == widget.acceptedRequest.id,
            );
            if (next > 0) accepted.insert(0, accepted.removeAt(next));
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                Text(
                  'Remaining pickups',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  accepted.isEmpty
                      ? 'No pickups remaining'
                      : 'Pick up riders in the order shown below.',
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < accepted.length; index++)
                  Card(
                    color: Colors.white,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        child: Text((index + 1).toString()),
                      ),
                      title: Text(
                        accepted[index].riderName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(accepted[index].pickupName),
                          Text(
                            accepted[index].assignedSeats
                                .map((seat) => seat.label)
                                .join(', '),
                          ),
                        ],
                      ),
                      trailing: index == 0
                          ? const Icon(
                              Icons.near_me_outlined,
                              color: AppColors.orange,
                              semanticLabel: 'Next pickup',
                            )
                          : null,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // =========================================
  // FULLSCREEN ROUTE PREVIEW
  // =========================================

  void _openNavigationPreview() {
    final driver = _driverPoint;
    final pickup = _riderPickup;

    if (!_canNavigate || driver == null || pickup == null) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (previewContext) {
          return Scaffold(
            backgroundColor: AppColors.cream,
            appBar: AppBar(
              title: const Text('Navigate to Pickup'),
              backgroundColor: AppColors.cream,
            ),

            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: RouteMap(
                      pickupPoint: driver,
                      destinationPoint: pickup,
                      stopovers: const [],
                      routePoints: _routeToPickup?.points ?? const [],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          widget.acceptedRequest.pickupName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '$_etaText · $_distanceText',
                          style: const TextStyle(color: AppColors.grey),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Route preview only. '
                          'Turn-by-turn guidance and '
                          'continuous live GPS tracking '
                          'are not active yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: AppColors.grey),
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(previewContext);

                              // GPS phir se read karke
                              // route update karo.
                              unawaited(_loadPickupRoute());
                            },
                            icon: const Icon(Icons.my_location),
                            label: const Text('Refresh GPS & Route'),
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
      ),
    );
  }

  // =========================================
  // ACCEPTED RIDER CARD
  // =========================================

  Widget _riderCard() {
    final request = widget.acceptedRequest;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.orange.withValues(alpha: 0.12),
                child: Text(
                  request.initials,
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.riderName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Text(
                      'NEXT PICKUP',
                      style: TextStyle(
                        color: AppColors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 26),

          const Text(
            'Pickup',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),

          const SizedBox(height: 5),

          Text(
            request.pickupName,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 16),

          const Text(
            'Assigned seat',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),

          const SizedBox(height: 5),

          Text(
            _assignedSeats,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openMessageDraft,
                  icon: const Icon(Icons.message_outlined, size: 17),
                  label: const Text('Message'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showCallInformation,
                  icon: const Icon(Icons.call_outlined, size: 17),
                  label: const Text('Call'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Arrival verification ke waqt double tap block.
  bool _isCheckingArrival = false;

  // Sirf explicit debug testing ke liye.
  static const bool _demoArrivalEnabled = bool.fromEnvironment(
    'HUMRAH_DEMO_PICKUP_ARRIVAL',
    defaultValue: bool.fromEnvironment('HUMRAH_DEMO'),
  );

  Future<void> _verifyArrivalAndOpenWaiting() async {
    if (_isCheckingArrival) return;

    final pickup = _riderPickup;

    final service = widget.requestsService;
    if (pickup == null && service is! IisDriverRideRequestsService) {
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'driver_pre_pickup.dart:604',
          content: Text('Rider pickup location missing.'),
        ),
      );
      return;
    }

    setState(() {
      _isCheckingArrival = true;
    });

    try {
      // Pehle confirm karo ke request abhi accepted hai.
      final matches = widget.requestsService.requests
          .where((request) => request.id == widget.acceptedRequest.id)
          .toList();

      if (matches.isEmpty ||
          matches.first.status != DriverRequestStatus.accepted) {
        throw StateError('This rider is no longer awaiting pickup.');
      }

      // Debug demo mode explicitly enable ho to
      // GPS verification bypass karke flow test karo.
      final isDemo =
          service is! IisDriverRideRequestsService &&
          kDebugMode &&
          _demoArrivalEnabled;

      final currentPoint = isDemo
          ? pickup!
          : await _routeHelper.getCurrentLocation();
      if (!mounted) return;
      final DateTime arrivedAt;
      if (service is IisDriverRideRequestsService) {
        arrivedAt = await service.arrive(widget.acceptedRequest.id);
      } else {
        final distanceMeters = const Distance().as(
          LengthUnit.Meter,
          currentPoint,
          pickup!,
        );

        // Previous lecture ki 30-meter proximity rule.
        if (distanceMeters > 30) {
          throw StateError(
            'You are ${distanceMeters.toStringAsFixed(0)}m '
            'from pickup. Move closer before arriving.',
          );
        }

        arrivedAt = service.recordArrival(
          widget.acceptedRequest.id,
          DateTime.now(),
        );
      }

      if (!mounted) return;

      if (isDemo) {
        ScaffoldMessenger.of(context).showSnackBar(
          HumrahSnackBar(
            source: 'driver_pre_pickup.dart:666',
            content: Text('Demo arrival simulated — GPS not verified.'),
          ),
        );
      }

      // Next Figma screen open.
      final result = await Navigator.push<PickupWaitingResult>(
        context,

        MaterialPageRoute(
          builder: (_) => DriverPickupWaitingScreen(
            acceptedRequest: matches.first,
            requestsService: widget.requestsService,
            driverArrivalPoint: currentPoint,
            arrivedAt: arrivedAt,
            routeToPickup: _routeToPickup,
          ),
        ),
      );

      if (!mounted) return;

      // No-show record ho to Requests par wapas.
      if (result == PickupWaitingResult.noShow) {
        Navigator.pop(context);
        return;
      }

      // Rider onboard ho to Pre-Pickup replace karke
      // same reusable journey screen open karo.
      if (result == PickupWaitingResult.onboard) {
        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) => DriverJourneyScreen(
              publishedRide: widget.publishedRide,
              requestsService: widget.requestsService,
              initialRiderId: widget.acceptedRequest.id,
            ),
          ),
        );
      }

      if (!mounted) return;

      // Rider no-show mark hua to Pre-Pickup bhi
      // close karo; Requests list refreshed state
      // dikhayegi.
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'driver_pre_pickup.dart:721',
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingArrival = false;
        });
      }
    }
  }

  // =========================================
  // MAIN SCREEN
  // =========================================

  @override
  Widget build(BuildContext context) {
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
                onMenuTap: () => Navigator.pop(context),
                onSafetyTap: () {},
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadPickupRoute,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),

                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),

                  children: [
                    const Text(
                      'Next pickup',
                      style: TextStyle(fontSize: 15, color: AppColors.grey),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      widget.acceptedRequest.riderName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      widget.acceptedRequest.pickupName,
                      style: const TextStyle(color: AppColors.grey),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      '$_etaText  ·  $_distanceText',
                      style: const TextStyle(
                        color: AppColors.orange,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (_error != null) ...[
                      const SizedBox(height: 10),

                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      ),

                      TextButton.icon(
                        onPressed: _loadPickupRoute,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry GPS & Route'),
                      ),
                    ],

                    const SizedBox(height: 10),

                    // REAL OSM ROUTE MAP
                    SizedBox(
                      height: 310,

                      child: _isLoading
                          ? const Card(
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      color: AppColors.orange,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'Finding the pickup route',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Getting your location and directions…',
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RouteMap(
                              // Driver = start marker
                              pickupPoint: _driverPoint,

                              // Accepted rider = next pickup
                              destinationPoint: _riderPickup,

                              stopovers: const [],

                              routePoints: _routeToPickup?.points ?? const [],

                              onExpand: _canNavigate
                                  ? _openNavigationPreview
                                  : null,
                            ),
                    ),

                    const SizedBox(height: 20),

                    _riderCard(),

                    const SizedBox(height: 14),

                    OutlinedButton(
                      onPressed: _viewAllPickups,

                      child: const Row(
                        children: [
                          Expanded(child: Text('View all pickups')),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Figma fixed bottom CTA
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  // Driver GPS verify karne ke baad hi
                  // Pickup Waiting mein ja sakta hai.
                  SizedBox(
                    width: double.infinity,

                    child: OutlinedButton.icon(
                      onPressed: _isCheckingArrival
                          ? null
                          : _verifyArrivalAndOpenWaiting,

                      icon: const Icon(Icons.location_on_outlined),

                      label: Text(
                        _isCheckingArrival
                            ? 'Checking pickup location...'
                            : kDebugMode && _demoArrivalEnabled
                            ? 'Demo: Simulate Pickup Arrival'
                            : 'I Have Arrived at Pickup',
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Existing navigation button preserved.
                  AppButton(
                    title: _isLoading
                        ? 'Loading pickup route...'
                        : 'Navigate to Pickup',

                    height: 54,
                    borderRadius: 12,

                    onPressed: _canNavigate && !_isCheckingArrival
                        ? _openNavigationPreview
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
