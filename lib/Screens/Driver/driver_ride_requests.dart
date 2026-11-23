import 'dart:async';

import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driver_pre_pickup.dart';

import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/services/driver_ride_requests_service.dart';
import 'package:fyp/services/ride_publish_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRideRequestsScreen extends StatefulWidget {
  final PublishedRide publishedRide;

  // Waiting screen wali SAME service
  final DriverRideRequestsService service;

  const DriverRideRequestsScreen({
    super.key,
    required this.publishedRide,
    required this.service,
  });

  @override
  State<DriverRideRequestsScreen> createState() =>
      _DriverRideRequestsScreenState();
}

class _DriverRideRequestsScreenState extends State<DriverRideRequestsScreen> {
  bool _showPrevious = false;
  Timer? _pollTimer;

  DriverRideRequestsService get _service => widget.service;

  @override
  void initState() {
    super.initState();
    if (_service is IisDriverRideRequestsService) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _refresh();
        _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
          if (mounted) _refresh(silent: true);
        });
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  // ==========================================
  // SHOW FEEDBACK
  // ==========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driver_ride_requests.dart:53',
        content: Text(message),
      ),
    );
  }

  // ==========================================
  // ACCEPT RIDER
  // ==========================================

  Future<void> _acceptRider(DriverRideRequest request) async {
    if (_service.isProcessing(request.id)) return;
    if (request.awaitingFareApproval) {
      _showMessage('The Rider must approve the fare first.');
      return;
    }

    try {
      // Request accept karo aur seat allocate karo.
      await _service.accept(request.id);

      if (!mounted) return;

      // Updated request service se lo.
      // Ismein assigned seats bhi hongi.
      final updated = _service.requests.firstWhere(
        (item) => item.id == request.id,
      );

      if (updated.status != DriverRequestStatus.accepted) {
        _showMessage('Request could not be accepted.');
        return;
      }

      _showMessage('${updated.riderName} accepted successfully.');

      // Figma ka next screen immediately open.
      _openAcceptedPickup(updated);
    } catch (error) {
      if (!mounted) return;

      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    }
  }
  // ==========================================
  // DECLINE RIDER
  // ==========================================

  Future<void> _declineRider(DriverRideRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Decline ride request?'),

        content: Text('Decline ${request.riderName}\'s request?'),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Decline'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) {
      return;
    }

    try {
      await _service.decline(request.id);

      if (!mounted) return;

      _showMessage('Ride request declined.');
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    }
  }

  // ==========================================
  // VIEW ROUTE MATCH DETAILS
  // ==========================================

  void _viewMatchDetails(DriverRideRequest request) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Route Match Details',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                Text('Rider: ${request.riderName}'),

                const SizedBox(height: 10),

                Text('Pickup: ${request.pickupName}'),

                const SizedBox(height: 8),

                Text('Drop-off: ${request.dropoffName}'),

                const SizedBox(height: 8),

                Text(
                  'Seats requested: '
                  '${request.requestedSeats}',
                ),

                const SizedBox(height: 8),

                Text('Match: ${request.routeMatchLabel}'),

                const SizedBox(height: 8),

                Text(request.contributionLabel),

                const SizedBox(height: 14),

                Text(
                  request.isServerRequest
                      ? (request.awaitingFareApproval
                            ? 'The Rider must open this request and approve the server fare before acceptance.'
                            : 'Final seat availability and the approved fare are checked when you accept.')
                      : 'Demo match details.',
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,

                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                    },
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  // ==========================================
  // ACCEPTED RIDER KI PICKUP SCREEN OPEN KARO
  // ==========================================

  void _openAcceptedPickup(DriverRideRequest request) {
    // Sirf confirmed accepted rider ko
    // pre-pickup journey mein le jao.
    if (request.status != DriverRequestStatus.accepted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverPrePickupScreen(
          publishedRide: widget.publishedRide,
          acceptedRequest: request,

          // Same service instance reuse karo.
          requestsService: _service,
        ),
      ),
    );
  }

  // ==========================================
  // REQUEST AGE LABEL
  // ==========================================

  String _requestAge(DateTime requestedAt) {
    final diff = DateTime.now().difference(requestedAt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    return '${diff.inDays}d ago';
  }

  // ==========================================
  // REQUEST CARD
  // ==========================================

  Widget _requestCard(DriverRideRequest request) {
    final isBusy = _service.isProcessing(request.id);

    final canAccept =
        request.isPending &&
        !isBusy &&
        !request.awaitingFareApproval &&
        _service.remainingSeats >= request.requestedSeats;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Rider identity
          Row(
            children: [
              CircleAvatar(
                radius: 22,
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      request.routeMatchLabel == 'IIS request'
                          ? 'Requested ${_requestAge(request.requestedAt)}'
                          : '★ ${request.riderRating.toStringAsFixed(1)} · ${request.completedRides} rides',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Text(
                'Requested',
                style: TextStyle(
                  color: AppColors.orange,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Align(
            alignment: Alignment.centerRight,

            child: Text(
              request.routeMatchLabel == 'IIS request'
                  ? ''
                  : _requestAge(request.requestedAt),
              style: const TextStyle(fontSize: 11, color: AppColors.grey),
            ),
          ),

          const Divider(height: 26),

          // Pickup
          Row(
            children: [
              const Icon(Icons.circle, color: Colors.green, size: 13),

              const SizedBox(width: 10),

              Expanded(child: Text(request.pickupName)),
            ],
          ),

          const Padding(
            padding: EdgeInsets.only(left: 6),
            child: SizedBox(
              height: 22,
              child: VerticalDivider(thickness: 2, color: AppColors.border),
            ),
          ),

          // Drop-off
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.orange, size: 18),

              const SizedBox(width: 8),

              Expanded(child: Text(request.dropoffName)),
            ],
          ),

          const SizedBox(height: 15),

          // Seats and route match
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(
                  '${request.requestedSeats} '
                  '${request.requestedSeats == 1 ? "seat" : "seats"}',
                ),
              ),

              Chip(
                avatar: const Icon(Icons.route, size: 16, color: Colors.green),
                label: Text(
                  request.isServerRequest
                      ? 'Ride request'
                      : request.routeMatchLabel,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            request.lockedFare != null
                ? 'Locked contribution'
                : request.approvedFare != null
                ? 'Rider-approved contribution'
                : 'Contribution',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),

          const SizedBox(height: 6),

          Text(
            request.contributionLabel,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 10),

          TextButton.icon(
            onPressed: () {
              _viewMatchDetails(request);
            },
            icon: const Icon(Icons.info_outline, size: 17),
            label: const Text('View match details'),
          ),

          if (request.awaitingFareApproval)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'The Rider needs to open this request and tap Review fare quote, then approve it.',
              ),
            ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isBusy ? null : () => _declineRider(request),
                  child: const Text('Decline'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: ElevatedButton(
                  onPressed: canAccept ? () => _acceptRider(request) : null,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                  ),

                  child: Text(
                    isBusy
                        ? 'Saving...'
                        : request.awaitingFareApproval
                        ? 'Awaiting fare'
                        : 'Accept',
                  ),
                ),
              ),
            ],
          ),

          if (!canAccept &&
              !isBusy &&
              request.requestedSeats > _service.remainingSeats) ...[
            const SizedBox(height: 8),

            const Text(
              'Not enough seats available.',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // PREVIOUS REQUESTS
  // ==========================================

  Widget _previousRequests() {
    final previous = _service.previousRequests;

    if (previous.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _showPrevious = !_showPrevious;
            });
          },

          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),

            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Previous requests '
                    '(${previous.length})',

                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                Icon(_showPrevious ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),

        if (_showPrevious) ...[
          for (final request in previous)
            Card(
              color: Colors.white,

              child: ListTile(
                leading: CircleAvatar(
                  radius: 17,
                  child: Text(
                    request.initials,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),

                title: Text(request.riderName),

                subtitle: Text(request.status.label),

                trailing: request.status == DriverRequestStatus.accepted
                    ? const Icon(Icons.chevron_right, color: AppColors.orange)
                    : null,

                // Accepted rider ki pickup screen
                // dobara open ki ja sakti hai.
                onTap: request.status == DriverRequestStatus.accepted
                    ? () => _openAcceptedPickup(request)
                    : null,
              ),
            ),

          TextButton(
            onPressed: () {
              setState(() {
                _showPrevious = false;
              });
            },
            child: const Text('Hide previous requests'),
          ),
        ],
      ],
    );
  }

  // ==========================================
  // ZERO PENDING REQUEST STATE
  // ==========================================

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),

      child: const Column(
        children: [
          Icon(Icons.people_outline, size: 55, color: AppColors.orange),

          SizedBox(height: 12),

          Text(
            'No ride requests yet.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 8),

          Text(
            'Your published ride is visible to '
            'eligible riders. New requests will '
            'appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REFRESH
  // ==========================================

  Future<void> _refresh({bool silent = false}) async {
    try {
      await _service.refresh();
    } catch (error) {
      if (!silent) _showMessage(error.toString());
    }
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _service,

      builder: (context, _) {
        final pending = _service.pendingRequests;

        final rideId = widget.publishedRide.rideId;

        final rideLabel = rideId.startsWith('DEMO-')
            ? 'Demo ride'
            : 'Ride #$rideId';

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
                  child: RefreshIndicator(
                    onRefresh: _refresh,

                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),

                      padding: const EdgeInsets.all(20),

                      children: [
                        const Text(
                          'Ride Requests',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '$rideLabel · '
                          '${_service.remainingSeats} seats available',

                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          '${pending.length} request'
                          '${pending.length == 1 ? '' : 's'} pending',

                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          'Review riders who want to '
                          'join your journey.',
                          style: TextStyle(color: AppColors.grey, fontSize: 12),
                        ),

                        const SizedBox(height: 20),

                        if (pending.isEmpty)
                          _emptyState()
                        else
                          for (final request in pending) _requestCard(request),

                        const SizedBox(height: 6),

                        _previousRequests(),
                      ],
                    ),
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
