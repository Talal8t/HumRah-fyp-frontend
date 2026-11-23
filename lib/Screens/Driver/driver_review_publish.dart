import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'driverroutestopover.dart';
import 'driver_ride_details.dart';

import 'package:flutter/material.dart';

import 'package:fyp/Screens/Driver/driver_ride_published.dart';

import 'package:fyp/models/ride_draft.dart';
import 'package:fyp/models/ride_details_configuration.dart';

import 'package:fyp/services/ride_publish_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

// Ride Details ko batayenge ke user
// route editor mein wapas jana chahta hai.
class DriverReviewPublishScreen extends StatefulWidget {
  final RideDraft draft;

  // Default mock service. Real API baad mein.
  final RidePublishService? publishService;

  const DriverReviewPublishScreen({
    super.key,
    required this.draft,
    this.publishService,
  });

  @override
  State<DriverReviewPublishScreen> createState() =>
      _DriverReviewPublishScreenState();
}

class _DriverReviewPublishScreenState extends State<DriverReviewPublishScreen> {
  late final RidePublishService _publishService;

  // Same draft retry par same request ID use hogi.
  late final String _requestId;

  bool _isPublishing = false;
  late RideDraft _draft = widget.draft;

  Future<void> _editDraft({required bool route}) async {
    final updated = route
        ? await editDriverRoute(context, _draft)
        : await Navigator.push<RideDraft>(
            context,
            MaterialPageRoute(
              builder: (editorContext) => DriverRideDetailsScreen(
                draft: _draft,
                onReview: (draft) => Navigator.pop(editorContext, draft),
              ),
            ),
          );
    if (!mounted || updated == null) return;
    setState(() => _draft = updated);
  }

  @override
  void initState() {
    super.initState();

    _publishService = widget.publishService ?? IisRidePublishService();

    _requestId = 'ride-${DateTime.now().microsecondsSinceEpoch}';
  }

  // ============================================
  // COMPLETE DRAFT VALIDATION
  // ============================================

  String? get _validationError {
    final draft = _draft;

    if (draft.pickupText.trim().isEmpty ||
        draft.destinationText.trim().isEmpty) {
      return 'Pickup or destination is missing.';
    }

    if (draft.selectedRoute.points.length < 2) {
      return 'A valid road route is required.';
    }

    final vehicle = draft.vehicleConfiguration;

    if (vehicle == null) {
      return 'Complete Vehicle & Seats first.';
    }

    if (vehicle.offeredSeats.isEmpty) {
      return 'Select at least one passenger seat.';
    }

    final details = draft.rideDetails;

    if (details == null || !details.isValid) {
      return 'Complete valid ride details first.';
    }

    return null;
  }

  // ============================================
  // REUSABLE SECTION CARD
  // ============================================

  Widget _card({
    required String title,
    required Widget content,
    VoidCallback? onEdit,
  }) {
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
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ),

              if (onEdit != null)
                TextButton(onPressed: onEdit, child: const Text('Edit')),
            ],
          ),

          const SizedBox(height: 12),

          content,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          SizedBox(
            width: 108,

            child: Text(
              label,
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.black,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // EDIT ROUTE OR DEPARTURE
  // ============================================

  void _showEditOptions() {
    if (_isPublishing) return;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Text(
                  'Edit route or departure',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Choose which details to correct. '
                  'Other settings stay in your draft.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),

                const SizedBox(height: 16),

                ListTile(
                  leading: const Icon(Icons.route),
                  title: const Text('Edit Route & Stopovers'),

                  onTap: () {
                    Navigator.pop(sheetContext);

                    _editDraft(route: true);
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Edit Departure'),

                  onTap: () {
                    Navigator.pop(sheetContext);

                    _editDraft(route: false);
                  },
                ),

                TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================
  // RIDE SUMMARY
  // ============================================

  Widget _routeSummary() {
    final draft = _draft;

    return _card(
      title: 'Journey Summary',
      onEdit: _showEditOptions,

      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _detailRow('From', draft.pickupText),
          _detailRow('To', draft.destinationText),

          _detailRow(
            'Stopovers',
            draft.stopovers.isEmpty
                ? 'None'
                : draft.stopovers.map((s) => s.name).join(' → '),
          ),

          _detailRow(
            'Road distance',
            '${draft.selectedRoute.distanceKm.toStringAsFixed(1)} km',
          ),

          _detailRow(
            'Est. duration',
            '${draft.selectedRoute.durationMinutes.toStringAsFixed(0)} min',
          ),
        ],
      ),
    );
  }

  // ============================================
  // VEHICLE AND SEATS
  // ============================================

  Widget _vehicleSummary() {
    final config = _draft.vehicleConfiguration;

    if (config == null) {
      return const SizedBox.shrink();
    }

    // Seats ko vehicle layout ke order mein show.
    final seats = config.vehicle.availableSeats
        .where(config.offeredSeats.contains)
        .map((s) => s.label)
        .join(', ');

    return _card(
      title: 'Vehicle & Seats',

      content: Column(
        children: [
          _detailRow('Vehicle', config.vehicle.name),

          _detailRow('Registration', config.vehicle.registrationNumber),

          _detailRow('Seats offered', '${config.seatsCount}'),

          _detailRow('Seats', seats),

          _detailRow('Luggage', config.luggage.label),
        ],
      ),
    );
  }

  // ============================================
  // DEPARTURE TIME FORMATTING
  // ============================================

  String _departureLabel(RideDetailsConfiguration details) {
    if (details.departureMode == DepartureMode.leaveNow) {
      return 'Leave Now · After publishing';
    }

    final departure = details.scheduledDeparture;

    if (departure == null) {
      return 'Not selected';
    }

    final date = MaterialLocalizations.of(context).formatMediumDate(departure);

    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(departure));

    return '$date · $time';
  }

  String _visibilityLabel(RideDetailsConfiguration details) {
    return details.visibility == RideVisibility.public
        ? 'Public'
        : 'Selected carpool group';
  }

  String _conversationLabel(ConversationPreference value) {
    switch (value) {
      case ConversationPreference.noPreference:
        return 'No preference';
      case ConversationPreference.quietRide:
        return 'Quiet ride';
      case ConversationPreference.happyToChat:
        return 'Happy to chat';
    }
  }

  // ============================================
  // DEPARTURE, COST AND PREFERENCES
  // ============================================

  Widget _rideDetailsSummary() {
    final details = _draft.rideDetails;

    if (details == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        _card(
          title: 'Departure & Cost',
          onEdit: _showEditOptions,

          content: Column(
            children: [
              _detailRow('Departure', _departureLabel(details)),

              _detailRow(
                'Journey cost',
                'PKR ${details.journeyCostPkr.toStringAsFixed(0)}',
              ),

              const Align(
                alignment: Alignment.centerLeft,

                child: Text(
                  'Estimated total cost of your '
                  'complete journey, not per seat.',
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _card(
          title: 'Sharing Preferences',

          content: Column(
            children: [
              _detailRow('Visibility', _visibilityLabel(details)),

              _detailRow(
                'Conversation',
                _conversationLabel(details.conversation),
              ),

              _detailRow(
                'Smoking',
                details.noSmoking ? 'Not allowed' : 'No restriction specified',
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _card(
          title: 'Note for Riders',

          content: Text(
            details.riderNote.trim().isEmpty
                ? 'No additional rider instructions.'
                : details.riderNote,

            style: const TextStyle(fontSize: 13, color: AppColors.black),
          ),
        ),
      ],
    );
  }

  // ============================================
  // PUBLISH RIDE — SAFE ASYNC FLOW
  // ============================================

  Future<void> _publishRide() async {
    // Double tap se 2 requests nahi jayengi.
    if (_isPublishing) return;

    final error = _validationError;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'driver_review_publish.dart:464',
          content: Text(error),
        ),
      );

      return;
    }

    setState(() {
      _isPublishing = true;
    });

    PublishedRide? published;
    String? failureMessage;

    try {
      // Backend API baad mein yahin inject hogi.
      published = await _publishService.publishRide(
        draft: _draft,
        requestId: _requestId,
      );
    } catch (error) {
      failureMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) {
        setState(() {
          _isPublishing = false;
        });
      }
    }

    if (!mounted) return;

    if (published != null) {
      // Real confirmation milne ke baad hi
      // published/waiting screen open karo.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DriverRidePublishedScreen(publishedRide: published!),
        ),
      );

      return;
    }

    // Failed request par draft lose nahi hoga.
    final retry = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Could not publish the ride'),

          content: Text(
            '${failureMessage ?? "Unknown error"}\n\n'
            'Your ride draft is preserved. '
            'Check your connection and retry.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('Return to Review'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Retry Publishing'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (retry == true) {
      // Same request ID reuse ho rahi hai.
      await _publishRide();
    }
  }

  // ============================================
  // PUBLISHING OVERLAY
  // ============================================

  Widget _publishingOverlay() {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black54,

        child: Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(25),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),

            child: const Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                CircularProgressIndicator(color: AppColors.orange),

                SizedBox(height: 20),

                Text(
                  'Publishing your ride…',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 10),

                Text(
                  'Your ride is being submitted. '
                  'Avoid sending it twice.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================
  // MAIN UI
  // ============================================

  @override
  Widget build(BuildContext context) {
    final error = _validationError;

    return PopScope(
      // Publish request chal rahi ho to
      // accidental back navigation block karo.
      canPop: !_isPublishing,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),

                    child: HumRahTopBar(
                      showBackButton: true,
                      safetyIconOnly: true,

                      onMenuTap: () {
                        if (!_isPublishing) {
                          Navigator.pop(context);
                        }
                      },

                      onSafetyTap: () {},
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          const Text(
                            'Review your ride',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.black,
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            'Check the details before publishing.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.grey,
                            ),
                          ),

                          const SizedBox(height: 18),

                          if (error != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),

                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),

                              child: Text(
                                error,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),
                          ],

                          _routeSummary(),

                          const SizedBox(height: 14),

                          _vehicleSummary(),

                          if (_draft.vehicleConfiguration != null)
                            const SizedBox(height: 14),

                          _rideDetailsSummary(),

                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),

                  // FIXED PUBLISH BUTTON
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),

                    child: AppButton(
                      title: _isPublishing ? 'Publishing...' : 'Publish Ride',
                      height: 54,
                      borderRadius: 12,
                      onPressed: error == null && !_isPublishing
                          ? _publishRide
                          : null,
                    ),
                  ),
                ],
              ),

              if (_isPublishing) _publishingOverlay(),
            ],
          ),
        ),
      ),
    );
  }
}
