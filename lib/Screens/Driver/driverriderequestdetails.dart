import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:fyp/services/booking_service.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_request_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/widgets/journey_preference_options.dart';

import 'package:fyp/theme/app_colors.dart';

class DriverRequestDetailsScreen extends StatefulWidget {
  final int requestId;

  const DriverRequestDetailsScreen({super.key, required this.requestId});

  @override
  State<DriverRequestDetailsScreen> createState() =>
      _DriverRequestDetailsScreenState();
}

class _DriverRequestDetailsScreenState
    extends State<DriverRequestDetailsScreen> {
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final requestService = RideRequestService(protectedApi: protectedApi);
  late final bookingService = BookingService(protectedApi: protectedApi);
  late final profileService = ProfileService(protectedApi: protectedApi);

  // Actual database IDs ke against preference definitions.
  Map<int, Map<String, dynamic>> preferenceDefinitions = {};
  // Saved request aur latest preview alag hain
  Map<String, dynamic>? request;
  Map<String, dynamic>? preview;

  bool isLoading = true;
  bool isBusy = false;
  bool loadingRequest = false;
  String? loadedSessionId;
  bool sessionInvalid = false;

  // Purane account ki request aur preview dobara use na karo.
  void invalidateSession() {
    if (!mounted) return;
    setState(() {
      sessionInvalid = true;
      request = null;
      preview = null;
      preferenceDefinitions = {};
      previewError = null;
      errorMessage = 'Session changed. Reopen this screen.';
    });
  }

  Future<void> verifyRequestSession() async {
    if (!mounted || sessionInvalid) throw SessionChangedException();
    final id = await session.getSessionId();
    if (!mounted) throw SessionChangedException();
    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      invalidateSession();
      throw SessionChangedException();
    }
    loadedSessionId = id;
  }

  String? errorMessage;
  String? previewError;
  bool get canAccept {
    if (sessionInvalid ||
        isLoading ||
        isBusy ||
        previewError != null ||
        request?['canAccept'] != true ||
        request?['requestType'] != 'RiderRequest' ||
        request?['direction'] != 'Incoming') {
      return false;
    }

    final rowVersion = preview?['rideRowVersion'];

    final agreement = preview?['preferenceAgreement'];

    final fare = preview?['fare'];

    // Valid preview required hai
    if (rowVersion is! String ||
        agreement is! Map<String, dynamic> ||
        fare is! Map ||
        fare['estimatedAmount'] is! num ||
        !(fare['estimatedAmount'] as num).isFinite ||
        (fare['estimatedAmount'] as num) < 0 ||
        !validAgreement(agreement)) {
      return false;
    }

    // Valid SQL Server RowVersion 8 bytes hoti hai
    try {
      return base64Decode(rowVersion).length == 8;
    } catch (_) {
      return false;
    }
  }

  // Empty agreement valid hai, lekin unknown ID ya invalid value nahi.
  bool validAgreement(Map agreement) {
    for (final item in agreement.entries) {
      final id = int.tryParse(item.key.toString());
      if (id == null ||
          id <= 0 ||
          item.value is! bool ||
          !preferenceDefinitions.containsKey(id)) {
        return false;
      }
    }
    return true;
  }

  String preferenceLabel(dynamic key) {
    final definition = preferenceDefinitions[int.tryParse(key.toString())];
    return definition == null
        ? 'Unknown preference #$key'
        : JourneyPreferences.title(definition);
  }

  String preferenceValue(dynamic key, dynamic value) {
    final definition = preferenceDefinitions[int.tryParse(key.toString())];
    if (definition == null || value is! bool) return 'Unavailable';
    return JourneyPreferences.valueText(definition, value);
  }

  // =====================================
  // ACCEPT PASSENGER REQUEST
  // =====================================

  Future<void> acceptRequest() async {
    if (!canAccept) return;

    // Latest preview ka data preserve karo
    final rowVersion = preview!['rideRowVersion'] as String;

    final agreement = Map<String, dynamic>.from(
      preview!['preferenceAgreement'] as Map,
    );

    final fare = preview!['fare'] as Map;

    setState(() {
      isBusy = true;
    });

    try {
      // Driver se confirmation lo
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Accept request?'),

            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Required seats: ${request!['requestedSeats']}'),
                  const SizedBox(height: 12),
                  Text(
                    'Estimated passenger contribution: '
                    '${formatAmount(fare['estimatedAmount'])}',
                  ),
                  const Divider(),
                  const Text(
                    'Agreed journey preferences',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (agreement.isEmpty)
                    const Text('No specific journey preferences.'),
                  for (final item in agreement.entries)
                    detailRow(
                      preferenceLabel(item.key),
                      preferenceValue(item.key, item.value),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'The requested seats will be reserved '
                    'after successful acceptance.',
                  ),
                ],
              ),
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },

                child: const Text('Cancel'),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                ),

                child: const Text('Accept'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;

      try {
        // Confirmation ke baad original session check karo.
        await verifyRequestSession();
        if (!mounted) return;
        // Actual booking create karo
        final booking = await bookingService.acceptRequest(
          widget.requestId,
          rowVersion,
          agreement,
        );

        await verifyRequestSession();
        if (!mounted) return;

        showMessage('Request accepted. Booking #${booking['bookingId']}');
      } on SessionChangedException {
        invalidateSession();
        return;
      } catch (e) {
        if (!mounted) return;

        showMessage(
          e is StateError
              ? e.message.toString()
              : 'Acceptance could not be confirmed. '
                    'Checking latest request status.',
        );
      }

      // Backend se latest request status retrieve karo
      await loadRequest();
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadRequest();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // =====================================
  // LOAD REQUEST AND PREVIEW
  // =====================================

  Future<void> loadRequest() async {
    if (!mounted || sessionInvalid || loadingRequest) return;
    loadingRequest = true;

    setState(() {
      isLoading = true;
      errorMessage = null;
      previewError = null;
      request = null;
      preview = null;
      preferenceDefinitions = {};
    });

    try {
      await verifyRequestSession();
      // Saved request retrieve karo
      final result = await requestService.getRequestById(widget.requestId);
      await verifyRequestSession();

      if (!mounted) return;

      setState(() {
        request = result;
      });

      // Sirf eligible pending request ka preview lo
      if (result['canAccept'] == true) {
        try {
          final latestPreview = await requestService.getRequestPreview(
            widget.requestId,
          );

          await verifyRequestSession();
          // Sirf non-empty agreement ke liye definitions load karo.
          final agreement = latestPreview['preferenceAgreement'];
          if (agreement is! Map<String, dynamic>) {
            throw StateError('Preference agreement unavailable.');
          }
          final definitions = <int, Map<String, dynamic>>{};
          if (agreement.isNotEmpty) {
            final catalog = JourneyPreferences.validateCatalog(
              await profileService.getDriverJourneyPreferences(),
            );
            await verifyRequestSession();
            for (final preference in catalog) {
              definitions[preference['preferenceId'] as int] = preference;
            }
            for (final item in agreement.entries) {
              final id = int.tryParse(item.key);
              if (!definitions.containsKey(id) || item.value is! bool) {
                throw StateError('Some agreed preferences cannot be verified.');
              }
            }
          }
          if (!mounted) return;

          setState(() {
            preferenceDefinitions = definitions;
            preview = latestPreview;
          });
        } on SessionChangedException {
          rethrow;
        } catch (e) {
          if (!mounted) return;

          setState(() {
            previewError = e is StateError
                ? e.message.toString()
                : 'Unable to load latest preview.';
          });
        }
      }
    } on SessionChangedException {
      invalidateSession();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e is StateError
            ? e.message.toString()
            : 'Unable to load request details.';
      });
    } finally {
      loadingRequest = false;
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // =====================================
  // REJECT PERMISSION
  // =====================================

  bool get canReject {
    return !sessionInvalid &&
        !isLoading &&
        !isBusy &&
        request?['canReject'] == true;
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================
  // REJECT REQUEST
  // =====================================

  Future<void> rejectRequest() async {
    if (!canReject) return;

    // Duplicate clicks prevent karo
    setState(() {
      isBusy = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Reject request?'),

            content: const Text(
              'Are you sure you want to reject '
              'this passenger request?',
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },

                child: const Text('No'),
              ),

              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },

                child: const Text(
                  'Reject',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;

      try {
        await verifyRequestSession();
        if (!mounted) return;
        await requestService.rejectRequest(widget.requestId);
        await verifyRequestSession();

        showMessage('Request rejected successfully.');
      } on SessionChangedException {
        invalidateSession();
        return;
      } catch (e) {
        showMessage(
          e is StateError
              ? e.message.toString()
              : 'Rejection could not be confirmed.',
        );
      }

      // Latest backend status dobara retrieve karo
      await loadRequest();
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  // =====================================
  // FORMAT AMOUNT
  // =====================================

  String formatAmount(dynamic value) {
    if (value is num) {
      return 'Rs. ${value.toStringAsFixed(2)}';
    }

    return 'Unavailable';
  }

  Widget buildAgreementCard() {
    final agreement = preview?['preferenceAgreement'];

    if (agreement is! Map || !validAgreement(agreement)) {
      return sectionCard('Agreed journey preferences', [
        const Text('Preference agreement unavailable.'),
      ]);
    }

    return sectionCard('Agreed journey preferences', [
      if (agreement.isEmpty) const Text('No specific journey preferences.'),
      for (final item in agreement.entries)
        detailRow(
          preferenceLabel(item.key),
          preferenceValue(item.key, item.value),
        ),
    ]);
  }
  // =====================================
  // REUSABLE DETAIL ROW
  // =====================================

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Text(
              label,

              style: const TextStyle(color: AppColors.grey, fontSize: 13),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              value,

              textAlign: TextAlign.end,

              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // COMMON CARD
  // =====================================

  Widget sectionCard(String title, List<Widget> children) {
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
          Text(
            title,

            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          ...children,
        ],
      ),
    );
  }

  // =====================================
  // SAVED REQUEST INFORMATION
  // =====================================

  Widget buildRequestCard() {
    final data = request!;

    return sectionCard('Passenger information', [
      detailRow('Rider ID', '#${data['riderUserId']}'),

      detailRow('Request status', data['requestStatus'].toString()),

      const Divider(),

      detailRow('Pickup', data['pickupLocation'].toString()),

      detailRow('Destination', data['dropoffLocation'].toString()),

      const Divider(),

      detailRow('Required seats', data['requestedSeats'].toString()),

      detailRow('Luggage', '${data['luggageBags']} bag(s)'),
    ]);
  }

  // =====================================
  // SAVED FARE INFORMATION
  // =====================================

  Widget buildSavedFareCard() {
    final data = request!;

    return sectionCard('Saved fare information', [
      detailRow(
        'Estimated contribution',
        formatAmount(data['estimatedAmount']),
      ),

      detailRow(
        'Rider accepted maximum',
        formatAmount(data['maximumAcceptedAmount']),
      ),

      if (data['lockedAmount'] != null)
        detailRow('Locked contribution', formatAmount(data['lockedAmount'])),

      if (data['finalAmount'] != null)
        detailRow('Final contribution', formatAmount(data['finalAmount'])),
    ]);
  }

  // =====================================
  // LATEST ACCEPTANCE PREVIEW
  // =====================================

  Widget buildPreviewCard() {
    if (previewError != null) {
      return sectionCard('Latest preview', [
        Text(previewError!, style: const TextStyle(color: Colors.redAccent)),

        TextButton(
          onPressed: isBusy || sessionInvalid ? null : loadRequest,
          child: const Text('Refresh preview'),
        ),
      ]);
    }

    final fare = preview?['fare'];

    if (fare is! Map) {
      return sectionCard('Latest preview', [
        const Text('Fare preview unavailable.'),
      ]);
    }

    return sectionCard('Latest fare preview', [
      const Text(
        'Estimated passenger contribution',

        style: TextStyle(color: AppColors.grey),
      ),

      const SizedBox(height: 8),

      Text(
        formatAmount(fare['estimatedAmount']),

        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.orange,
        ),
      ),

      const Divider(),

      detailRow(
        'Latest maximum contribution',
        formatAmount(fare['maximumAmount']),
      ),

      const Text(
        'The server checks compatibility and fare '
        'again when the request is accepted.',

        style: TextStyle(fontSize: 12, color: AppColors.grey),
      ),
    ]);
  }

  // =====================================
  // MAIN CONTENT
  // =====================================

  Widget buildContent() {
    // Loading state
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }

    // Error state
    if (errorMessage != null || request == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage ?? 'Request unavailable.'),

            TextButton(
              onPressed: isBusy || sessionInvalid ? null : loadRequest,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        Text(
          'Request #${widget.requestId}',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 20),

        // Passenger information
        buildRequestCard(),

        const SizedBox(height: 16),

        // Previously saved fare
        buildSavedFareCard(),

        // Sirf eligible pending request ke liye
        if (request?['canAccept'] == true) ...[
          const SizedBox(height: 16),

          // Latest fare preview
          buildPreviewCard(),

          if (preview != null) ...[
            const SizedBox(height: 16),

            // Route matching aur detour information
            buildRoutePreviewCard(),

            const SizedBox(height: 16),

            // Agreed journey preferences
            buildAgreementCard(),
          ],

          const SizedBox(height: 24),

          // Accept request button
          AppButton(
            title: 'Accept Request',
            height: 54,
            borderRadius: 12,
            onPressed: canAccept ? acceptRequest : null,
          ),

          // Invalid preview ho to refresh karne ka option
          if (!canAccept && !isBusy)
            TextButton(
              onPressed: sessionInvalid ? null : loadRequest,
              child: const Text('Refresh acceptance preview'),
            ),
        ],

        // Reject request button
        if (canReject) ...[
          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: rejectRequest,

            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,

              side: const BorderSide(color: Colors.redAccent),

              padding: const EdgeInsets.all(14),
            ),

            child: const Text('Reject Request'),
          ),
        ],

        // Acceptance ya rejection processing
        if (isBusy) ...[
          const SizedBox(height: 16),

          const Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          ),
        ],
      ],
    );
  }

  Widget buildRoutePreviewCard() {
    final data = preview;

    if (data == null) {
      return const SizedBox.shrink();
    }

    return sectionCard('Journey compatibility', [
      detailRow(
        'Original route',
        formatDistance(data['driverRouteDistanceKm']),
      ),

      detailRow(
        'Proposed route',
        formatDistance(data['proposedRouteDistanceKm']),
      ),

      detailRow(
        'Passenger shared distance',
        formatDistance(data['sharedDistanceKm']),
      ),

      detailRow('Additional detour', formatDistance(data['totalDetourKm'])),

      const Divider(),

      detailRow('Route overlap', formatPercentage(data['routeOverlapPercent'])),

      detailRow(
        'Original route retained',
        formatPercentage(data['driverRouteRetentionPercent']),
      ),

      const Divider(),

      detailRow('Estimated pickup', formatTime(data['estimatedPickupAt'])),

      detailRow('Estimated drop-off', formatTime(data['estimatedDropOffAt'])),
    ]);
  }

  // Distance ko readable format mein show karo
  String formatDistance(dynamic value) {
    if (value is num) {
      return '${value.toStringAsFixed(2)} km';
    }

    return 'Unavailable';
  }

  // Percentage display karna
  String formatPercentage(dynamic value) {
    if (value is num) {
      return '${value.toStringAsFixed(1)}%';
    }

    return 'Unavailable';
  }

  // UTC time ko local time mein convert karo
  String formatTime(dynamic value) {
    if (value is! String) {
      return 'Unavailable';
    }

    final date = DateTime.tryParse(value);

    if (date == null) {
      return 'Unavailable';
    }

    final local = date.toLocal();

    return TimeOfDay.fromDateTime(local).format(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isBusy,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,

          title: const Text('Request Details'),

          automaticallyImplyLeading: !isBusy,
        ),

        body: SafeArea(child: buildContent()),
      ),
    );
  }
}
