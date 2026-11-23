import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/Screens/Driver/driver_rider_ratings.dart';

import 'dart:async';

import 'package:fyp/Screens/Driver/driver_my_rides.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/helpers/route_setup_helper.dart';
import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/models/road_route.dart';

import 'package:fyp/services/driver_ride_requests_service.dart';
import 'package:fyp/services/ride_publish_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/topbar.dart';

// ============================================
// POST-RIDE SCREEN KI THREE STAGES
// ============================================

enum DriverPostRideStage { dropOffSummary, finalDestination, rideCompleted }

class DriverPostRideFlowScreen extends StatefulWidget {
  final PublishedRide publishedRide;
  final DriverRideRequestsService requestsService;

  // Jo rider abhi drop hua hai.
  final DriverRideRequest droppedRider;

  // Future My Rides/Groups navigation.
  final VoidCallback? onViewMyRides;
  final VoidCallback? onInviteRiders;

  const DriverPostRideFlowScreen({
    super.key,
    required this.publishedRide,
    required this.requestsService,
    required this.droppedRider,
    this.onViewMyRides,
    this.onInviteRiders,
  });

  @override
  State<DriverPostRideFlowScreen> createState() =>
      _DriverPostRideFlowScreenState();
}

class _DriverPostRideFlowScreenState extends State<DriverPostRideFlowScreen> {
  final RouteSetupHelper _routeHelper = RouteSetupHelper();

  DriverPostRideStage _stage = DriverPostRideStage.dropOffSummary;

  LatLng? _driverPoint;
  RoadRoute? _destinationRoute;

  bool _loadingRoute = false;
  bool _processing = false;
  bool _destinationReached = false;

  String? _routeError;

  int _routeVersion = 0;

  // Demo arrival sirf Flutter debug mode mein.
  static const bool _demoDestinationArrival = bool.fromEnvironment(
    'HUMRAH_DEMO_FINAL_DESTINATION',
    defaultValue: bool.fromEnvironment('HUMRAH_DEMO'),
  );

  DriverRideRequestsService get _service => widget.requestsService;

  LatLng get _finalPoint => widget.publishedRide.draft.destinationPoint;

  // ============================================
  // RIDER PROGRESS
  // ============================================

  int get _servedCount {
    return _service.requests
        .where((rider) => rider.status == DriverRequestStatus.droppedOff)
        .length;
  }

  bool get _hasUnresolvedRiders {
    return _service.requests.any(
      (rider) =>
          rider.status == DriverRequestStatus.accepted ||
          rider.status == DriverRequestStatus.onboard,
    );
  }

  // ============================================
  // LIFECYCLE
  // ============================================

  @override
  void dispose() {
    ++_routeVersion;
    _routeHelper.dispose();
    super.dispose();
  }

  // ============================================
  // SHOW FEEDBACK
  // ============================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driver_post_ride_flow.dart:119',
        content: Text(message),
      ),
    );
  }

  Future<void> _showDemoNotice(String message) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('HumRah Demo'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ============================================
  // SCREEN 1: CONTINUE AFTER RIDER DROP-OFF
  // ============================================

  void _continueAfterDropOff() {
    if (_processing) return;

    // Agar accepted/onboard riders baqi hain,
    // existing DriverJourneyScreen par wapas jao.
    if (_hasUnresolvedRiders) {
      Navigator.pop(context);
      return;
    }

    // Ab koi rider obligation pending nahi.
    // Driver apni FINAL destination par jayega.
    setState(() {
      _stage = DriverPostRideStage.finalDestination;
    });

    unawaited(_loadDestinationRoute());
  }

  // ============================================
  // DESTINATION ROAD ROUTE LOAD
  // ============================================

  Future<void> _loadDestinationRoute() async {
    if (_stage != DriverPostRideStage.finalDestination) {
      return;
    }

    final version = ++_routeVersion;

    setState(() {
      _loadingRoute = true;
      _routeError = null;
      _destinationRoute = null;
      _destinationReached = false;
    });

    try {
      // Device ki current GPS location.
      final current = kDebugMode && _demoDestinationArrival
          ? _finalPoint
          : await _routeHelper.getCurrentLocation();

      if (!mounted || version != _routeVersion) return;

      final meters = const Distance().as(
        LengthUnit.Meter,
        current,
        _finalPoint,
      );

      RoadRoute? route;

      // 30 meters se zyada ho to actual
      // OSRM road geometry calculate karo.
      if (meters > 30) {
        route = await _routeHelper.calculateBestRoute(
          pickup: current,
          destination: _finalPoint,
          stopovers: const [],
        );

        if (!mounted || version != _routeVersion) {
          return;
        }

        if (route == null || route.points.length < 2) {
          throw StateError('Road route to destination not found.');
        }
      }

      setState(() {
        _driverPoint = current;
        _destinationRoute = route;
        _loadingRoute = false;

        // Arrival screen par show hogi,
        // completion par fresh GPS dobara check hoga.
        _destinationReached = meters <= 30;
      });
    } catch (error) {
      if (!mounted || version != _routeVersion) return;

      debugPrint('Final destination routing: $error');

      setState(() {
        _loadingRoute = false;
        _routeError = 'Unable to load destination route.';
      });
    }
  }

  // ============================================
  // SHOW FULLSCREEN OSM MAP
  // ============================================

  void _openDestinationMap() {
    final point = _driverPoint;

    if (point == null) {
      _showMessage('Load your GPS location first.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.cream,
          appBar: AppBar(
            title: const Text('Final Destination'),
            backgroundColor: AppColors.cream,
          ),

          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: RouteMap(
                    pickupPoint: point,
                    destinationPoint: _finalPoint,
                    stopovers: const [],
                    routePoints: _destinationRoute?.points ?? const [],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    widget.publishedRide.draft.destinationText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
                  child: Text(
                    'Map route preview. Continuous GPS '
                    'tracking and turn-by-turn navigation '
                    'are not enabled in this demo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================
  // VERIFY FINAL DESTINATION ARRIVAL
  // ============================================

  Future<void> _verifyDestinationArrival() async {
    if (_processing) return;

    setState(() {
      _processing = true;
    });

    try {
      // Real GPS or explicit debug simulation.
      final isDemo = kDebugMode && _demoDestinationArrival;

      final current = isDemo
          ? _finalPoint
          : await _routeHelper.getCurrentLocation();

      if (!mounted) return;

      final meters = const Distance().as(
        LengthUnit.Meter,
        current,
        _finalPoint,
      );

      // Final destination ke 30m andar
      // hona zaroori hai.
      if (meters > 30) {
        throw StateError(
          'You are ${meters.toStringAsFixed(0)}m '
          'from your final destination.',
        );
      }

      setState(() {
        _driverPoint = current;
        _destinationReached = true;
      });

      _showMessage(
        isDemo
            ? 'Demo destination arrival simulated.'
            : 'Final destination arrival verified.',
      );
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  // ============================================
  // COMPLETE ENTIRE DRIVER RIDE
  // ============================================

  Future<void> _completeRide() async {
    if (_processing || !_destinationReached) return;

    setState(() => _processing = true);

    try {
      // Final completion par fresh GPS lo.
      // Purani route preview ki location trust nahi.
      final isDemo = kDebugMode && _demoDestinationArrival;

      final current = isDemo
          ? _finalPoint
          : await _routeHelper.getCurrentLocation();

      if (!mounted) return;

      final meters = const Distance().as(
        LengthUnit.Meter,
        current,
        _finalPoint,
      );

      if (meters > 30) {
        setState(() {
          _destinationReached = false;
        });

        throw StateError(
          'Move closer to final destination '
          'before completing this ride.',
        );
      }

      if (_hasUnresolvedRiders) {
        throw StateError(
          'Resolve remaining rider pickups '
          'and drop-offs first.',
        );
      }

      // Existing service actual lifecycle
      // validation perform karegi.
      await _service.completeRide();

      if (!mounted) return;

      // Backend/mock success ke baad hi
      // completed stage open karo.
      setState(() {
        _stage = DriverPostRideStage.rideCompleted;
        _driverPoint = current;
      });
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  // ============================================
  // REUSABLE UI WIDGETS
  // ============================================

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),

      child: child,
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.black,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _driverModeBadge() {
    return Center(
      child: Chip(
        avatar: const Icon(Icons.circle, color: AppColors.orange, size: 9),
        label: const Text(
          'DRIVER MODE',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String _formatPkr(double amount) {
    return 'PKR ${amount.toStringAsFixed(0)}';
  }

  String _formatTime(DateTime date) {
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(date));
  }

  // ============================================
  // STAGE 1: RIDER DROP-OFF SUMMARY
  // ============================================

  Widget _buildDropOffSummary() {
    final rider = widget.droppedRider;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _driverModeBadge(),
        const SizedBox(height: 20),

        Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFECF8F0),
              child: Icon(Icons.check, color: Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${rider.riderName} dropped off',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  Text(
                    rider.dropoffName,
                    style: const TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFEDEAE4),
                    child: Text(rider.initials),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      rider.riderName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Text(
                    '✓ Dropped off',
                    style: TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  const Icon(Icons.circle, size: 12, color: AppColors.orange),
                  const SizedBox(width: 10),
                  Expanded(child: Text(rider.pickupName)),
                ],
              ),

              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: SizedBox(
                  height: 22,
                  child: VerticalDivider(thickness: 2, color: AppColors.border),
                ),
              ),

              Row(
                children: [
                  const Icon(Icons.circle, size: 12, color: AppColors.black),
                  const SizedBox(width: 10),
                  Expanded(child: Text(rider.dropoffName)),
                ],
              ),

              const Divider(height: 28),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Final Contribution',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  ),
                  Text(
                    _formatPkr(rider.estimatedContributionPkr),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              const Text(
                'Demo contribution estimate — '
                'payment has not been collected.',
                style: TextStyle(color: AppColors.grey, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================
  // FINAL DESTINATION METRICS
  // ============================================

  String get _destinationMetrics {
    if (_destinationReached) {
      return 'Destination reached';
    }

    final route = _destinationRoute;

    if (route == null) return '-- min · -- km';

    return '${route.durationMinutes.ceil()} min · '
        '${route.distanceKm.toStringAsFixed(1)} km';
  }

  // ============================================
  // STAGE 2: FINAL DESTINATION
  // ============================================

  Widget _buildFinalDestination() {
    final draft = widget.publishedRide.draft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _driverModeBadge(),
        const SizedBox(height: 15),

        const Text(
          'All riders dropped off',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          '✓ $_servedCount rider(s) served',
          style: const TextStyle(color: AppColors.grey, fontSize: 13),
        ),

        const SizedBox(height: 14),

        // Full online OSM road route to
        // driver's personal final destination.
        SizedBox(
          height: 235,
          child: RouteMap(
            pickupPoint: _driverPoint,
            destinationPoint: _finalPoint,
            stopovers: const [],
            routePoints: _destinationRoute?.points ?? const [],
            onExpand: _openDestinationMap,
          ),
        ),

        if (_loadingRoute)
          const LinearProgressIndicator(color: AppColors.orange),

        if (_routeError != null) ...[
          const SizedBox(height: 9),
          Text(
            _routeError!,
            style: const TextStyle(color: Colors.redAccent, fontSize: 12),
          ),
          TextButton.icon(
            onPressed: _loadDestinationRoute,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry GPS & Route'),
          ),
        ],

        const SizedBox(height: 12),

        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR DESTINATION',
                style: TextStyle(
                  color: AppColors.orange,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                draft.destinationText,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 17,
                    color: AppColors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _destinationMetrics,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        if (_destinationReached)
          _card(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DESTINATION REACHED',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'You can finish the ride after '
                  'all rider stops are resolved.',
                ),
              ],
            ),
          )
        else
          // Primary button Figma ke mutabiq.
          // Arrival verify karne ka separate action.
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _processing ? null : _verifyDestinationArrival,
              icon: const Icon(Icons.my_location),
              label: Text(_processing ? 'Checking GPS...' : 'I Have Arrived'),
            ),
          ),
      ],
    );
  }

  // ============================================
  // STAGE 3: COMPLETE RIDE SUMMARY
  // ============================================

  Widget _buildRideCompleted() {
    final draft = widget.publishedRide.draft;

    final finalCost = draft.rideDetails?.journeyCostPkr ?? 0.0;

    // Sirf successfully dropped-off riders
    // ki contributions sum karo.
    final contributions = _service.requests
        .where((rider) => rider.status == DriverRequestStatus.droppedOff)
        .fold<double>(0, (sum, rider) => sum + rider.estimatedContributionPkr);

    // Demo share, real settlement nahi.
    final yourShare = (finalCost - contributions)
        .clamp(0.0, double.infinity)
        .toDouble();

    final startedAt = _service.rideStartedAt;
    final completedAt = _service.rideCompletedAt;

    String timeLabel = 'Actual trip timing unavailable';

    if (startedAt != null && completedAt != null) {
      final minutes = completedAt.difference(startedAt).inMinutes;

      timeLabel =
          '${_formatTime(startedAt)} – '
          '${_formatTime(completedAt)} · '
          '$minutes min';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DriverRiderRatings(service: _service),

        _driverModeBadge(),
        const SizedBox(height: 18),

        Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFECF8F0),
              child: Icon(Icons.check, color: AppColors.orange),
            ),

            const SizedBox(width: 12),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ride completed',
                    style: TextStyle(
                      color: AppColors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  Text(
                    "You've reached your destination.",
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Journey Summary',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '✓ Completed',
                    style: TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _detailRow('From', draft.pickupText),
              _detailRow('To', draft.destinationText),

              Text(
                timeLabel,
                style: const TextStyle(color: AppColors.grey, fontSize: 12),
              ),

              const SizedBox(height: 7),

              Text(
                '${draft.selectedRoute.distanceKm.toStringAsFixed(1)} km · '
                '$_servedCount rider(s) served',
                style: const TextStyle(color: AppColors.grey, fontSize: 12),
              ),

              const Divider(height: 28),

              const Text(
                'Cost Summary',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 14),

              _detailRow('Final journey cost', _formatPkr(finalCost)),

              _detailRow('Rider contributions', _formatPkr(contributions)),

              const Divider(height: 16),

              _detailRow('Your share', _formatPkr(yourShare)),

              const SizedBox(height: 7),

              const Text(
                'Demo financial estimates only. '
                'No payments or settlements were processed.',
                style: TextStyle(fontSize: 11, color: AppColors.grey),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Figma: Ride Together Again
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.groups_outlined, color: AppColors.orange),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Ride Together Again',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              const Text(
                'Invite passengers from this '
                'ride to your carpool group.',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    if (widget.onInviteRiders != null) {
                      widget.onInviteRiders!();
                    } else {
                      _showDemoNotice(
                        'Carpool group invitations '
                        'are not connected yet.',
                      );
                    }
                  },
                  child: const Text('Invite Riders ›'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================
  // DYNAMIC BODY
  // ============================================

  Widget _buildCurrentStage() {
    switch (_stage) {
      case DriverPostRideStage.dropOffSummary:
        return _buildDropOffSummary();

      case DriverPostRideStage.finalDestination:
        return _buildFinalDestination();

      case DriverPostRideStage.rideCompleted:
        return _buildRideCompleted();
    }
  }

  // ============================================
  // FIXED BOTTOM BUTTON
  // ============================================

  String get _buttonTitle {
    switch (_stage) {
      case DriverPostRideStage.dropOffSummary:
        return 'Continue Ride';

      case DriverPostRideStage.finalDestination:
        return _destinationReached
            ? 'Complete Ride'
            : 'Continue to Destination';

      case DriverPostRideStage.rideCompleted:
        return 'Done';
    }
  }

  void _handleBottomAction() {
    if (_processing || _loadingRoute) return;

    switch (_stage) {
      case DriverPostRideStage.dropOffSummary:
        _continueAfterDropOff();
        break;

      case DriverPostRideStage.finalDestination:
        if (_destinationReached) {
          unawaited(_completeRide());
        } else {
          _openDestinationMap();
        }
        break;

      case DriverPostRideStage.rideCompleted:
        // Purana active journey flow dobara
        // open nahi hona chahiye.
        Navigator.popUntil(context, (route) => route.isFirst);
        break;
    }
  }

  // ============================================
  // MAIN SCREEN — SHARED STRUCTURE
  // ============================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Completion ke baad Back se
      // active ride reactivate mat karo.
      // Sirf jab riders baqi hon,
      // summary se active journey par return allow.
      canPop:
          _stage == DriverPostRideStage.dropOffSummary && _hasUnresolvedRiders,

      child: Scaffold(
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
                  showBackButton: _stage == DriverPostRideStage.rideCompleted,
                  safetyIconOnly: true,

                  onMenuTap: () {
                    if (_stage == DriverPostRideStage.rideCompleted) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    } else {
                      _showMessage('Continue the current ride step.');
                    }
                  },
                  onSafetyTap: () {},
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                  child: _buildCurrentStage(),
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),

                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),

                child: Column(
                  children: [
                    if (_stage == DriverPostRideStage.rideCompleted)
                      TextButton(
                        onPressed: () {
                          if (widget.onViewMyRides != null) {
                            widget.onViewMyRides!();
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DriverMyRidesScreen(
                                  initialHistory: true,
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text('View in My Rides'),
                      ),

                    AppButton(
                      title: _processing ? 'Please wait...' : _buttonTitle,
                      height: 54,
                      borderRadius: 12,

                      onPressed:
                          !_processing &&
                              !_loadingRoute &&
                              (_stage != DriverPostRideStage.finalDestination ||
                                  _driverPoint != null)
                          ? _handleBottomAction
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
