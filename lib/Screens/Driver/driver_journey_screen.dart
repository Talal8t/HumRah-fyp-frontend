import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driver_post_ride_flow.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/Screens/Driver/driver_pre_pickup.dart';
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

// ===========================================
// TEEN FIGMA SCREENS KI STAGES
// ===========================================

enum DriverJourneyStage { riderOnboard, activeRide, arrivedAtDropOff }

class DriverJourneyScreen extends StatefulWidget {
  final PublishedRide publishedRide;
  final DriverRideRequestsService requestsService;

  // Pehle boarded rider ka ID
  final String initialRiderId;

  const DriverJourneyScreen({
    super.key,
    required this.publishedRide,
    required this.requestsService,
    required this.initialRiderId,
  });

  @override
  State<DriverJourneyScreen> createState() => _DriverJourneyScreenState();
}

class _DriverJourneyScreenState extends State<DriverJourneyScreen> {
  final RouteSetupHelper _routeHelper = RouteSetupHelper();

  DriverJourneyStage _stage = DriverJourneyStage.riderOnboard;

  LatLng? _driverPoint;
  RoadRoute? _roadRoute;

  bool _loading = false;
  bool _processing = false;
  String? _error;

  String? _arrivedRiderId;
  int _routeVersion = 0;
  Timer? _sampleTimer;
  StreamSubscription<Position>? _positionSubscription;
  DateTime? _lastFix;
  int _samplePosition = 0;

  // Sirf debug testing ke liye.
  static const bool _demoDropOff = bool.fromEnvironment(
    'HUMRAH_DEMO_DROPOFF_ARRIVAL',
    defaultValue: bool.fromEnvironment('HUMRAH_DEMO'),
  );

  DriverRideRequestsService get _service => widget.requestsService;

  // ===========================================
  // CURRENT RIDERS FROM SHARED SERVICE
  // ===========================================

  List<DriverRideRequest> get _onboardRiders {
    return _service.requests
        .where((r) => r.status == DriverRequestStatus.onboard)
        .toList();
  }

  List<DriverRideRequest> get _waitingPickups {
    return _service.requests
        .where((r) => r.status == DriverRequestStatus.accepted)
        .toList();
  }

  // Current rider ko initial ID se prefer karo.
  // Warna pehla remaining onboard rider lo.
  DriverRideRequest? get _currentRider {
    final riders = _onboardRiders;

    for (final rider in riders) {
      if (rider.id == widget.initialRiderId) {
        return rider;
      }
    }

    return riders.isEmpty ? null : riders.first;
  }

  DriverRideRequest? get _nextPickup {
    final pickups = _waitingPickups;

    return pickups.isEmpty ? null : pickups.first;
  }

  DriverRideRequest? get _arrivedRider {
    for (final rider in _onboardRiders) {
      if (rider.id == _arrivedRiderId) return rider;
    }

    return null;
  }

  bool get _targetIsPickup {
    return _stage != DriverJourneyStage.arrivedAtDropOff && _nextPickup != null;
  }

  DriverRideRequest? get _targetRider {
    if (_stage == DriverJourneyStage.arrivedAtDropOff) {
      return _arrivedRider;
    }

    return _targetIsPickup ? _nextPickup : _currentRider;
  }

  LatLng? get _targetPoint {
    final rider = _targetRider;

    if (rider == null) return null;

    return _targetIsPickup ? rider.pickupPoint : rider.dropoffPoint;
  }

  String get _targetName {
    final rider = _targetRider;

    if (rider == null) return 'No next stop';

    return _targetIsPickup ? rider.pickupName : rider.dropoffName;
  }

  // ===========================================
  // LIFECYCLE
  // ===========================================

  @override
  void initState() {
    super.initState();

    // Screen open hote hi current GPS
    // aur next target ka road route lo.
    unawaited(_loadRoute());
    if (kDebugMode && _demoDropOff) {
      _sampleTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        final points = widget.publishedRide.draft.selectedRoute.points;
        if (!mounted || points.isEmpty || _service.rideCompleted) return;
        setState(() {
          _driverPoint = points[_samplePosition % points.length];
          _samplePosition++;
        });
      });
    }
  }

  @override
  void dispose() {
    ++_routeVersion;
    _sampleTimer?.cancel();
    unawaited(_positionSubscription?.cancel());

    _routeHelper.dispose();
    super.dispose();
  }

  // ===========================================
  // REAL ROAD ROUTE FROM GPS
  // ===========================================

  Future<void> _loadRoute() async {
    final version = ++_routeVersion;
    final target = _targetPoint;

    setState(() {
      _loading = true;
      _error = null;
      _roadRoute = null;
    });

    if (target == null) {
      setState(() {
        _loading = false;
        _error = 'Next pickup/drop-off coordinates unavailable.';
      });
      return;
    }

    try {
      // Fresh location read.
      final driver = kDebugMode && _demoDropOff
          ? target
          : await _routeHelper.getCurrentLocation();

      if (!mounted || version != _routeVersion) return;

      if (!(kDebugMode && _demoDropOff)) {
        _positionSubscription ??=
            Geolocator.getPositionStream(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.bestForNavigation,
                distanceFilter: 5,
              ),
            ).listen(
              (fix) {
                if (!mounted ||
                    _service.rideCompleted ||
                    !fix.accuracy.isFinite ||
                    fix.accuracy < 0 ||
                    fix.accuracy > 50 ||
                    DateTime.now().difference(fix.timestamp) >
                        const Duration(seconds: 30) ||
                    (_lastFix != null && !fix.timestamp.isAfter(_lastFix!))) {
                  return;
                }
                _lastFix = fix.timestamp;
                setState(
                  () => _driverPoint = LatLng(fix.latitude, fix.longitude),
                );
              },
              onError: (Object error) {
                if (mounted) {
                  setState(
                    () => _error = 'Live GPS is unavailable. Last known position is shown.',
                  );
                }
              },
            );
      }
      final meters = const Distance().as(LengthUnit.Meter, driver, target);

      RoadRoute? route;

      // 30m ke andar routing request optional.
      if (meters > 30) {
        route = await _routeHelper.calculateBestRoute(
          pickup: driver,
          destination: target,
          stopovers: const <Stopover>[],
        );

        if (!mounted || version != _routeVersion) {
          return;
        }

        if (route == null || route.points.length < 2) {
          throw StateError('Road route could not be calculated.');
        }
      }

      setState(() {
        if (_lastFix == null || kDebugMode && _demoDropOff) {
          _driverPoint = driver;
        }
        _roadRoute = kDebugMode && _demoDropOff
            ? widget.publishedRide.draft.selectedRoute
            : route;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || version != _routeVersion) {
        return;
      }

      debugPrint('Journey routing error: $error');

      setState(() {
        _loading = false;
        _error = 'Unable to load GPS or road route.';
      });
    }
  }

  // ===========================================
  // ROUTE ESTIMATES
  // ===========================================

  String get _etaLabel {
    final route = _roadRoute;

    if (route == null) return '-- min';

    return '${route.durationMinutes.ceil()} min';
  }

  String get _distanceLabel {
    final route = _roadRoute;

    if (route == null) return '-- km';

    if (route.distanceKm < 1) {
      return '${(route.distanceKm * 1000).round()} m';
    }

    return '${route.distanceKm.toStringAsFixed(1)} km';
  }

  String _seatLabel(DriverRideRequest rider) {
    if (rider.assignedSeats.isEmpty) {
      return 'Not assigned';
    }

    return rider.assignedSeats.map((seat) => seat.label).join(', ');
  }

  // ===========================================
  // STAGE 1 -> STAGE 2
  // ===========================================

  void _continueRide() {
    if (_currentRider == null) return;

    setState(() {
      _stage = DriverJourneyStage.activeRide;
    });

    unawaited(_loadRoute());
  }

  // ===========================================
  // NAVIGATE TO ANOTHER ACCEPTED PICKUP
  // ===========================================

  Future<void> _openNextPickup() async {
    final rider = _nextPickup;
    if (rider == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverPrePickupScreen(
          publishedRide: widget.publishedRide,
          acceptedRequest: rider,
          requestsService: _service,
        ),
      ),
    );

    if (!mounted) return;

    // Previous pickup process se wapas aane
    // par updated rider statuses read karo.
    setState(() {});
    unawaited(_loadRoute());
  }

  // ===========================================
  // STAGE 2 -> STAGE 3
  // ===========================================

  Future<void> _verifyDropOff() async {
    if (_processing) return;

    final rider = _currentRider;
    final target = rider?.dropoffPoint;

    if (rider == null || target == null) {
      _showMessage('Rider drop-off location missing.');
      return;
    }

    setState(() => _processing = true);

    try {
      // Debug demo mein requested drop-off
      // par simulated GPS location use karo.
      final isDemo = kDebugMode && _demoDropOff;

      final driver = isDemo ? target : await _routeHelper.getCurrentLocation();

      if (!mounted) return;

      final distance = const Distance().as(LengthUnit.Meter, driver, target);

      // Real GPS arrival validation.
      if (distance > 30) {
        throw StateError(
          'You are ${distance.toStringAsFixed(0)}m '
          'from drop-off. Move closer first.',
        );
      }

      // Service mein arrival record karo.
      _service.recordDropOffArrival(rider.id, DateTime.now());

      if (!mounted) return;

      setState(() {
        _driverPoint = driver;
        _arrivedRiderId = rider.id;

        _stage = DriverJourneyStage.arrivedAtDropOff;
      });

      if (isDemo) {
        _showMessage('Demo drop-off arrival simulated.');
      }
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  // ===========================================
  // CONFIRM DROP-OFF
  // ===========================================

  Future<void> _confirmDropOff() async {
    if (_processing) return;

    final rider = _arrivedRider;
    if (rider == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Drop-off?'),
        content: Text(
          'Confirm that ${rider.riderName} '
          'has safely left the vehicle at '
          '${rider.dropoffName}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() => _processing = true);

    try {
      await _service.confirmDropOff(rider.id);

      if (!mounted) return;

      // Request ki latest state lo, kyunke
      // ab status Dropped off ho chuki hai.
      final droppedRider = _service.requests.firstWhere(
        (request) => request.id == rider.id,
      );

      // Underlying journey screen ko active state
      // mein restore karo. Summary screen iske
      // upar open hogi.
      setState(() {
        _stage = DriverJourneyStage.activeRide;
        _arrivedRiderId = null;
      });

      // Figma ka next Rider Drop-off Summary.
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => DriverPostRideFlowScreen(
            publishedRide: widget.publishedRide,
            requestsService: _service,
            droppedRider: droppedRider,
          ),
        ),
      );

      if (!mounted) return;

      // Summary se Continue Ride par wapas aaye
      // to next rider ki route recalculate karo.
      if (_onboardRiders.isNotEmpty || _waitingPickups.isNotEmpty) {
        unawaited(_loadRoute());
      }
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  // ===========================================
  // FEEDBACK
  // ===========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driver_journey_screen.dart:515',
        content: Text(message),
      ),
    );
  }

  // ===========================================
  // REUSABLE CARD
  // ===========================================

  Widget _card({required Widget child, bool highlighted = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? AppColors.orange : AppColors.border,
        ),
      ),
      child: child,
    );
  }

  Widget _infoLine(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.grey),
          const SizedBox(width: 8),
          Text(
            '$label  ',
            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================
  // CURRENT / NEXT RIDER CARD
  // ===========================================

  Widget _riderCard({
    required DriverRideRequest rider,
    required String label,
    bool highlight = false,
    bool showSeat = true,
  }) {
    return _card(
      highlighted: highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: const Color(0xFFEDEAE4),
                child: Text(
                  rider.initials,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  rider.riderName,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (highlight && _stage == DriverJourneyStage.riderOnboard)
                const Text(
                  'ONBOARD',
                  style: TextStyle(color: AppColors.orange, fontSize: 11),
                ),
            ],
          ),

          _infoLine(
            Icons.place_outlined,
            label == 'Next pickup' ? 'Pickup' : 'Drop-off',
            label == 'Next pickup' ? rider.pickupName : rider.dropoffName,
          ),

          if (showSeat)
            _infoLine(
              Icons.event_seat_outlined,
              'Assigned seat',
              _seatLabel(rider),
            ),

          if (!showSeat)
            _infoLine(Icons.access_time, 'ETA', '$_etaLabel · $_distanceLabel'),
        ],
      ),
    );
  }

  // ===========================================
  // VIEW ALL RIDERS / PICKUPS / DROP-OFFS
  // ===========================================

  void _viewAllRiders() {
    final riders = _service.requests
        .where(
          (r) =>
              r.status == DriverRequestStatus.accepted ||
              r.status == DriverRequestStatus.onboard ||
              r.status == DriverRequestStatus.droppedOff,
        )
        .toList();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text(
                'All riders',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (riders.isEmpty)
                const ListTile(title: Text('No assigned riders')),
              for (final rider in riders)
                ListTile(
                  leading: CircleAvatar(child: Text(rider.initials)),
                  title: Text(rider.riderName),
                  subtitle: Text(
                    '${rider.dropoffName}\n'
                    '${rider.status.label}',
                  ),
                  isThreeLine: true,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================
  // TITLE AND STATUS
  // ===========================================

  String get _title {
    switch (_stage) {
      case DriverJourneyStage.riderOnboard:
        final firstName = _currentRider?.riderName.split(' ').first ?? 'Rider';
        return '$firstName is onboard';

      case DriverJourneyStage.activeRide:
        return 'Ride in progress';

      case DriverJourneyStage.arrivedAtDropOff:
        return 'Arrived at drop-off';
    }
  }

  String get _subtitle {
    switch (_stage) {
      case DriverJourneyStage.riderOnboard:
        return 'Pickup confirmed.';

      case DriverJourneyStage.activeRide:
        return '${_onboardRiders.length} '
            'rider(s) onboard';

      case DriverJourneyStage.arrivedAtDropOff:
        return _targetName;
    }
  }

  String get _buttonTitle {
    switch (_stage) {
      case DriverJourneyStage.riderOnboard:
        return 'Continue Ride';

      case DriverJourneyStage.activeRide:
        return _targetIsPickup
            ? 'Navigate to Next Pickup'
            : 'Continue to Drop-off';

      case DriverJourneyStage.arrivedAtDropOff:
        return 'Confirm Drop-off';
    }
  }

  // ===========================================
  // BOTTOM ACTION
  // ===========================================

  void _handleAction() {
    if (_loading || _processing) return;

    switch (_stage) {
      case DriverJourneyStage.riderOnboard:
        _continueRide();
        break;

      case DriverJourneyStage.activeRide:
        if (_targetIsPickup) {
          unawaited(_openNextPickup());
        } else {
          unawaited(_verifyDropOff());
        }
        break;

      case DriverJourneyStage.arrivedAtDropOff:
        unawaited(_confirmDropOff());
        break;
    }
  }

  // ===========================================
  // DYNAMIC CONTENT FOR ALL THREE STAGES
  // ===========================================

  Widget _stageContent() {
    final rider = _currentRider;

    // =====================================
    // STAGE 1: RIDER ONBOARD
    // =====================================

    if (_stage == DriverJourneyStage.riderOnboard) {
      if (rider == null) {
        return _card(child: const Text('No onboard rider is available.'));
      }

      final next = _nextPickup;

      return Column(
        children: [
          // Jo rider already vehicle mein hai
          _riderCard(rider: rider, label: 'Onboard rider', highlight: true),

          const SizedBox(height: 12),

          // Agla pickup available hai?
          if (next != null)
            _riderCard(rider: next, label: 'Next pickup', showSeat: false)
          else
            _riderCard(rider: rider, label: 'Next drop-off', showSeat: false),

          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _viewAllRiders,
              child: const Text('View all pickups ›'),
            ),
          ),
        ],
      );
    }

    // =====================================
    // STAGE 2: ACTIVE RIDE
    // =====================================

    if (_stage == DriverJourneyStage.activeRide) {
      final next = _targetRider;

      if (next == null) {
        return _card(
          child: const Text('No next pickup or drop-off available.'),
        );
      }

      return Column(
        children: [
          // Current route ke next target ka card
          _riderCard(
            rider: next,
            label: _targetIsPickup ? 'Next pickup' : 'Next drop-off',
            showSeat: false,
          ),

          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _viewAllRiders,
              child: const Text('View all drop-offs ›'),
            ),
          ),
        ],
      );
    }

    // =====================================
    // STAGE 3: ARRIVED AT DROP-OFF
    // =====================================

    if (_stage == DriverJourneyStage.arrivedAtDropOff) {
      final arrived = _arrivedRider;

      if (arrived == null) {
        return _card(child: const Text('Drop-off rider unavailable.'));
      }

      return Column(
        children: [
          // Current drop-off rider ki details
          _riderCard(
            rider: arrived,
            label: 'Current drop-off',
            highlight: true,
          ),

          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _viewAllRiders,
              child: const Text('View all riders ›'),
            ),
          ),
        ],
      );
    }

    // Defensive fallback
    return const SizedBox.shrink();
  }

  // ===========================================
  // SHARED MAP AND PAGE LAYOUT
  // ===========================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _service,
      builder: (context, _) {
        final validRider = _stage == DriverJourneyStage.riderOnboard
            ? _currentRider != null
            : (_currentRider != null || _nextPickup != null);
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
                    onMenuTap: () => Navigator.pop(context),
                    onSafetyTap: () {},
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                    children: [
                      Center(
                        child: Chip(
                          avatar: const Icon(
                            Icons.circle,
                            size: 9,
                            color: AppColors.orange,
                          ),
                          label: const Text(
                            'DRIVER MODE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        _title,
                        style: const TextStyle(
                          color: AppColors.black,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        _subtitle,
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Same OSM map used in all stages.
                      SizedBox(
                        height: 225,
                        child: RouteMap(
                          pickupPoint: null,
                          vehiclePoint: _driverPoint,
                          destinationPoint: _targetPoint,
                          stopovers: const [],
                          routePoints: _roadRoute?.points ?? const [],
                        ),
                      ),

                      if (kDebugMode && _demoDropOff)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text(
                            'Simulated tracking · Sample route, vehicle position, distance and ETA. GPS is not verified.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.orange,
                            ),
                          ),
                        ),
                      if (_loading)
                        const LinearProgressIndicator(color: AppColors.orange),

                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _loadRoute,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh GPS & Route'),
                        ),
                      ],

                      const SizedBox(height: 12),

                      _stageContent(),
                    ],
                  ),
                ),

                // Figma fixed orange bottom button.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: AppButton(
                    title: _processing ? 'Please wait...' : _buttonTitle,
                    height: 54,
                    borderRadius: 12,
                    onPressed:
                        validRider &&
                            !_loading &&
                            !_processing &&
                            (_stage == DriverJourneyStage.riderOnboard ||
                                _targetPoint != null)
                        ? _handleAction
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
}
