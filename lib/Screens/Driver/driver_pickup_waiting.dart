import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/models/road_route.dart';

import 'package:fyp/services/driver_ride_requests_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/topbar.dart';

// Pickup Waiting se Pre-Pickup ko
// clear result return hoga.
enum PickupWaitingResult { onboard, noShow }

class DriverPickupWaitingScreen extends StatefulWidget {
  final DriverRideRequest acceptedRequest;
  final DriverRideRequestsService requestsService;

  // Arrival par GPS ki recorded coordinates
  final LatLng driverArrivalPoint;

  // Pre-Pickup screen se received road route
  final RoadRoute? routeToPickup;

  // Arrival ka original time
  final DateTime arrivedAt;

  const DriverPickupWaitingScreen({
    super.key,
    required this.acceptedRequest,
    required this.requestsService,
    required this.driverArrivalPoint,
    required this.arrivedAt,
    this.routeToPickup,
  });

  @override
  State<DriverPickupWaitingScreen> createState() =>
      _DriverPickupWaitingScreenState();
}

class _DriverPickupWaitingScreenState extends State<DriverPickupWaitingScreen> {
  Timer? _timer;
  bool _isBoarding = false;
  late final DateTime _arrivalTime;

  bool _isReportingNoShow = false;

  // Demo message abhi rider ko send nahi hota.
  String _messageDraft = '';

  // ==========================================
  // INITIALIZE WAITING TIMER
  // ==========================================

  Future<void> _confirmRiderOnboard() async {
    if (_isBoarding) return;

    final rider = widget.acceptedRequest;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Rider Onboard'),

          content: Text(
            'Has ${rider.riderName} entered the vehicle '
            'and taken the assigned seat?',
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
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() => _isBoarding = true);

    try {
      // Shared service status update karegi:
      // Accepted -> Onboard.
      await widget.requestsService.boardRider(rider.id);

      if (!mounted) return;

      // Pre-Pickup ko result return karo.
      Navigator.pop(context, PickupWaitingResult.onboard);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'driver_pickup_waiting.dart:112',
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isBoarding = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();

    // Agar user screen dobara open kare,
    // pehla saved arrival time hi use hoga.
    _arrivalTime =
        widget.requestsService.arrivalTimeFor(widget.acceptedRequest.id) ??
        widget.arrivedAt;

    // Har second UI timer refresh karo.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    // Screen close hone par timer cleanup.
    _timer?.cancel();
    super.dispose();
  }

  // ==========================================
  // WAITING TIME CALCULATIONS
  // ==========================================

  int get _elapsedSeconds {
    final seconds = DateTime.now().difference(_arrivalTime).inSeconds;

    return seconds < 0 ? 0 : seconds;
  }

  int get _remainingSeconds {
    final remaining = kPickupWaitSeconds - _elapsedSeconds;

    return remaining < 0 ? 0 : remaining;
  }

  bool get _waitingWindowEnded => _remainingSeconds == 0;

  bool get _pickupWindowEndingSoon =>
      _remainingSeconds > 0 && _remainingSeconds <= 60;

  String _formatSeconds(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainder.toString().padLeft(2, '0')}';
  }

  String get _assignedSeatLabel {
    final seats = widget.acceptedRequest.assignedSeats;

    if (seats.isEmpty) return 'Not assigned';

    return seats.map((seat) => seat.label).join(', ');
  }

  // ==========================================
  // SHOW FEEDBACK
  // ==========================================

  void _showMessage(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driver_pickup_waiting.dart:194',
        content: Text(text),
      ),
    );
  }

  // ==========================================
  // MESSAGE RIDER — DEMO DRAFT
  // ==========================================

  Future<void> _messageRider() async {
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
                'Demo mode: messages are not '
                'delivered until SignalR chat '
                'is connected.',
                style: TextStyle(fontSize: 12),
              ),

              const SizedBox(height: 12),

              TextFormField(
                initialValue: draftText,
                onChanged: (value) => draftText = value,
                maxLength: 200,
                maxLines: 3,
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
                _messageDraft = draftText.trim();
                Navigator.pop(dialogContext);

                _showMessage('Message saved as local demo draft.');
              },
              child: const Text('Save Draft'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // CALL RIDER — SAFE DEMO STATE
  // ==========================================

  void _callRider() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Call Rider'),
          content: const Text(
            'Verified rider contact details '
            'are not available in demo data. '
            'No call has been placed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // REPORT RIDER NO-SHOW
  // ==========================================

  Future<void> _reportNoShow() async {
    if (_isReportingNoShow || !_waitingWindowEnded) {
      return;
    }

    // Driver se explicit confirmation lo.
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Rider didn\'t show up?'),

          content: Text(
            'Have you checked the pickup point '
            'and tried to contact '
            '${widget.acceptedRequest.riderName}?\n\n'
            'Confirming no-show will remove '
            'this rider from the booking '
            'and release their assigned seats.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Keep Waiting'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Confirm No-Show'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _isReportingNoShow = true;
    });

    try {
      // In-memory mock service.
      // Real implementation backend API call hogi.
      await widget.requestsService.markNoShow(widget.acceptedRequest.id);

      if (!mounted) return;

      // true = no-show successfully recorded
      Navigator.pop(context, PickupWaitingResult.noShow);
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isReportingNoShow = false;
        });
      }
    }
  }

  // ==========================================
  // REUSABLE CARD
  // ==========================================

  Widget _card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),

      child: child,
    );
  }

  // ==========================================
  // RIDER WAITING CARD
  // ==========================================

  Widget _riderCard() {
    final rider = widget.acceptedRequest;

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: AppColors.orange.withValues(alpha: 0.12),

                child: Text(
                  rider.initials,
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  rider.riderName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ),

              const Text(
                'Waiting',
                style: TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const Divider(height: 28),

          const Text(
            'Pickup',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),

          const SizedBox(height: 5),

          Text(
            rider.pickupName,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              const Icon(Icons.access_time, color: AppColors.orange, size: 21),

              const SizedBox(width: 10),

              Text(
                'Waiting · '
                '${_formatSeconds(_elapsedSeconds)}',

                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          const Text(
            'Assigned seat',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),

          const SizedBox(height: 5),

          Text(
            _assignedSeatLabel,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _messageRider,
                  icon: const Icon(Icons.message_outlined, size: 17),
                  label: const Text('Message'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _callRider,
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

  // ==========================================
  // PICKUP WINDOW STATUS
  // ==========================================

  Widget _pickupWindowStatus() {
    if (_waitingWindowEnded) {
      return _card(
        const Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.orange),

            SizedBox(width: 10),

            Expanded(
              child: Text(
                'Pickup waiting window has ended. '
                'You may report a no-show after '
                'checking for the rider.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    if (_pickupWindowEndingSoon) {
      return _card(
        Row(
          children: [
            const Icon(Icons.warning_amber_outlined, color: AppColors.orange),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                'Pickup window ending soon · '
                '${_formatSeconds(_remainingSeconds)} left',
                style: const TextStyle(fontSize: 12, color: AppColors.black),
              ),
            ),
          ],
        ),
      );
    }

    return _card(
      Text(
        'Waiting window: '
        '${_formatSeconds(_remainingSeconds)} remaining',
        style: const TextStyle(color: AppColors.grey, fontSize: 12),
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final rider = widget.acceptedRequest;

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

                onMenuTap: () {
                  Navigator.pop(context);
                },

                onSafetyTap: () {},
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),

                children: [
                  Text(
                    'Waiting for ${rider.riderName}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'You\'re at the pickup point.',
                    style: TextStyle(color: AppColors.grey, fontSize: 13),
                  ),

                  const SizedBox(height: 18),

                  // OSM map: driver ki arrival position
                  // aur rider ka pickup marker.
                  SizedBox(
                    height: 290,

                    child: RouteMap(
                      pickupPoint: widget.driverArrivalPoint,

                      destinationPoint: rider.pickupPoint,

                      stopovers: const [],

                      routePoints: widget.routeToPickup?.points ?? const [],
                    ),
                  ),

                  const SizedBox(height: 18),

                  _riderCard(),

                  const SizedBox(height: 14),

                  _pickupWindowStatus(),

                  const SizedBox(height: 14),

                  // Figma ka contextual no-show action.
                  // Waiting window complete hone se
                  // pehle disabled rahega.
                  TextButton.icon(
                    onPressed: _waitingWindowEnded && !_isReportingNoShow
                        ? _reportNoShow
                        : null,

                    icon: const Icon(Icons.person_off_outlined),

                    label: Text(
                      _isReportingNoShow
                          ? 'Updating request...'
                          : 'Rider didn\'t show up',
                    ),

                    style: TextButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Demo: map shows the GPS position '
                    'recorded at arrival. Continuous '
                    'location tracking is not yet active.',
                    style: TextStyle(color: AppColors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
            // Functional boarding confirmation.
            // Waiting-screen Figma ka extra demo action;
            // confirmed state ke baad shared Journey UI open hogi.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: AppButton(
                title: _isBoarding ? 'Confirming...' : 'Confirm Rider Onboard',
                height: 54,
                borderRadius: 12,
                onPressed: _isBoarding ? null : _confirmRiderOnboard,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
