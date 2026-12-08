import 'riderrequeststatus.dart';

import 'package:fyp/widgets/journey_preference_options.dart';
import 'package:fyp/services/rider_trip_plan_service.dart';
import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/journey_state.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:latlong2/latlong.dart';

import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/rider_fare_breakdown_widget.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/matching_service.dart';

class RiderMatchingRidesScreen extends StatefulWidget {
  final int tripPlanId;
  final String? expectedSessionId;

  final String pickupText;
  final String destinationText;

  final int requiredSeats;

  // Null ho to tamam matches, ID ho to sirf selected ride.
  final int? selectedRideId;

  final LatLng? pickupPoint;
  final LatLng? destinationPoint;
  final List<RouteOption> previewRoutes;

  const RiderMatchingRidesScreen({
    super.key,
    required this.tripPlanId,
    this.expectedSessionId,
    required this.pickupText,
    required this.destinationText,
    required this.requiredSeats,
    this.selectedRideId,
    this.pickupPoint,
    this.destinationPoint,
    this.previewRoutes = const [],
  });

  @override
  State<RiderMatchingRidesScreen> createState() =>
      _RiderMatchingRidesScreenState();
}

class _RiderMatchingRidesScreenState extends State<RiderMatchingRidesScreen> {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final matchingService = MatchingService(protectedApi: protectedApi);
  late final tripService = RiderTripPlanService(protectedApi: protectedApi);
  Map<int, String> preferenceNames = {};

  // ==========================================
  // MATCHING STATE
  // ==========================================

  List<Map<String, dynamic>> matches = [];

  bool isLoading = true;

  String? errorMessage;

  int candidatesConsidered = 0;

  bool candidateLimitReached = false;

  // ==========================================
  // REQUEST STATE
  // ==========================================

  bool isSendingRequest = false;

  bool requestUncertain = false;

  bool needsRefresh = false;

  bool isCheckingRequests = false;
  bool confirmingRequest = false;
  bool sessionInvalid = false;
  bool loadingMatches = false;
  String? loadedSessionId;

  // Purane account ki matching aur fare consent dobara use nahi karni.
  Future<void> verifyReviewSession() async {
    if (sessionInvalid) throw SessionChangedException();
    final id = await session.getSessionId();
    if (!mounted) throw SessionChangedException();
    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      invalidateReviewSession();
      throw SessionChangedException();
    }
    loadedSessionId = id;
  }

  void invalidateReviewSession() {
    if (!mounted) return;
    setState(() {
      sessionInvalid = true;
      matches = [];
      preferenceNames = {};
      requestedRideIds.clear();
      requestUncertain = false;
      needsRefresh = false;
      errorMessage = 'Session changed. Please return to your trip.';
    });
  }

  // Jin rides par request confirm ho chuki hai
  final Set<int> requestedRideIds = {};

  @override
  void initState() {
    super.initState();
    loadedSessionId = widget.expectedSessionId;

    loadMatchingRides();
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // LOAD MATCHING RIDES
  // ==========================================

  Future<void> loadMatchingRides() async {
    if (!mounted ||
        sessionInvalid ||
        loadingMatches ||
        confirmingRequest ||
        isSendingRequest ||
        isCheckingRequests) {
      return;
    }
    loadingMatches = true;

    setState(() {
      isLoading = true;
      errorMessage = null;
      matches = [];
    });

    try {
      await verifyReviewSession();
      if (!mounted) return;

      // Actual catalog se agreement labels lo, guessed IDs nahi.
      final definitions = JourneyPreferences.validateCatalog(
        await tripService.getRiderPreferences(),
      );
      final names = <int, String>{};
      for (final definition in definitions) {
        names[definition['preferenceId'] as int] = JourneyPreferences.title(
          definition,
        );
      }
      await verifyReviewSession();
      if (!mounted) return;
      final result = await matchingService.findMatchingRides(widget.tripPlanId);
      await verifyReviewSession();

      final receivedMatches = List<Map<String, dynamic>>.from(
        result['matches'],
      );

      if (!mounted) return;

      setState(() {
        // Selected ride ko fresh matching results se filter karo.
        matches = widget.selectedRideId == null
            ? receivedMatches
            : receivedMatches.where((match) {
                return match['rideShareId'] == widget.selectedRideId;
              }).toList();

        preferenceNames = names;

        candidatesConsidered = result['candidatesConsidered'] as int;

        candidateLimitReached = result['candidateLimitReached'] == true;

        needsRefresh = false;
      });
    } on SessionChangedException {
      invalidateReviewSession();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e is StateError
            ? e.message.toString()
            : 'Unable to load matching rides.';
      });
    } finally {
      loadingMatches = false;
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // FORMAT NUMBER
  // ==========================================

  String formatNumber(dynamic value, {int decimals = 1}) {
    if (value is num && value.isFinite) {
      return value.toStringAsFixed(decimals);
    }

    return 'Unavailable';
  }

  // ==========================================
  // FORMAT AMOUNT
  // ==========================================

  String formatAmount(dynamic amount, dynamic currency) {
    if (amount is! num || !amount.isFinite) {
      return 'Unavailable';
    }

    return '${currency ?? 'PKR'} '
        '${amount.toStringAsFixed(2)}';
  }

  // ==========================================
  // FORMAT DATE AND TIME
  // ==========================================

  String formatDateTime(dynamic value) {
    return JourneyState.displayBackendDateTime(value);
  }

  // ==========================================
  // VALIDATE ROW VERSION
  // ==========================================

  bool validRowVersion(dynamic version) {
    if (version is! String || version.isEmpty) {
      return false;
    }

    try {
      return base64Decode(version).length == 8;
    } catch (_) {
      return false;
    }
  }

  // ==========================================
  // VALIDATE MATCH BEFORE REQUEST
  // ==========================================

  bool canRequest(Map<String, dynamic> match) {
    if (sessionInvalid ||
        confirmingRequest ||
        errorMessage != null ||
        isSendingRequest ||
        requestUncertain ||
        needsRefresh ||
        isLoading ||
        isCheckingRequests) {
      return false;
    }

    // Purani list ke match par request send nahi karni.
    if (!matches.contains(match) || widget.requiredSeats <= 0) {
      return false;
    }

    final rideId = match['rideShareId'];

    if (rideId is! int || rideId <= 0 || requestedRideIds.contains(rideId)) {
      return false;
    }

    // Selected ride ke ilawa kisi aur ride ki request nahi bhejni.
    if (widget.selectedRideId != null && rideId != widget.selectedRideId) {
      return false;
    }

    if (match['tripPlanId'] != widget.tripPlanId) {
      return false;
    }

    if (!validRowVersion(match['rideRowVersion'])) {
      return false;
    }

    final fare = match['fare'];

    if (fare is! Map) {
      return false;
    }

    final estimated = fare['estimatedAmount'];

    final maximum = fare['maximumAmount'];

    if (estimated is! num ||
        maximum is! num ||
        !estimated.isFinite ||
        !maximum.isFinite ||
        estimated < 0 ||
        maximum < estimated ||
        fare['currency'] != 'PKR' ||
        maximum != double.parse(maximum.toStringAsFixed(2))) {
      return false;
    }

    // Fare ki breakdown valid ho tabhi consent aur request allow karo.
    for (final field in [
      'sharedDistanceKm',
      'sharedJourneyAmount',
      'eligibleDetourAmount',
      'platformFeeAmount',
    ]) {
      final value = fare[field];
      if (value is! num || !value.isFinite || value < 0) {
        return false;
      }
    }

    final agreement = match['preferenceAgreement'];

    if (agreement is! Map) {
      return false;
    }

    for (final entry in agreement.entries) {
      final id = int.tryParse(entry.key.toString());

      if (id == null || id <= 0 || entry.value is! bool) {
        return false;
      }

      // Unknown preference par rider ki consent assume nahi karni.
      if (!preferenceNames.containsKey(id)) {
        return false;
      }
    }

    return true;
  }

  // ==========================================
  // PREFERENCE AGREEMENT DISPLAY
  // ==========================================

  // Figma Finding a Ride state: actual route, search status aur cancel action.
  Widget buildFindingRideCard() {
    return sectionCard([
      const Text(
        'Finding a Ride',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      const Text(
        'Checking compatible routes and journey preferences.',
        style: TextStyle(color: AppColors.grey),
      ),
      if (widget.pickupPoint != null &&
          widget.destinationPoint != null &&
          widget.previewRoutes.isNotEmpty) ...[
        const SizedBox(height: 16),
        SizedBox(
          height: 280,
          child: RouteMap(
            pickupPoint: widget.pickupPoint!,
            destinationPoint: widget.destinationPoint!,
            stopovers: const [],
            routes: widget.previewRoutes,
            selectedRouteIndex: 0,
          ),
        ),
      ],
      const SizedBox(height: 20),
      const Center(child: CircularProgressIndicator(color: AppColors.orange)),
      const SizedBox(height: 20),
      AppButton(
        title: 'Cancel Search',
        variant: AppButtonVariant.outlined,
        onPressed: () => Navigator.pop(context),
      ),
      const SizedBox(height: 8),
      const Text(
        'Your saved trip remains available in My Trips.',
        style: TextStyle(fontSize: 12, color: AppColors.grey),
      ),
    ]);
  }

  Widget buildPreferenceAgreement(dynamic agreement) {
    if (agreement is! Map) {
      return const Text('Preference agreement unavailable.');
    }
    if (agreement.isEmpty) {
      return const Text('No specific journey preferences.');
    }

    return Column(
      children: [
        for (final entry in agreement.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,

            leading: const Icon(Icons.tune, color: AppColors.orange),

            title: Text(
              preferenceNames[int.tryParse(entry.key.toString())] ??
                  'Unrecognized preference #${entry.key}',
            ),

            trailing: Text(entry.value == true ? 'Yes' : 'No'),
          ),
      ],
    );
  }

  // ==========================================
  // REVIEW AND CONFIRM REQUEST
  // ==========================================

  Future<void> confirmRideRequest(Map<String, dynamic> match) async {
    if (!canRequest(match)) return;

    final fare = match['fare'] as Map;

    // Checkbox ki state sirf current confirmation dialog mein rahegi.
    bool consent = false;

    confirmingRequest = true;
    bool? confirmed;
    try {
      await verifyReviewSession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Confirm Ride Request'),

                content: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Text('Ride #${match['rideShareId']}'),

                      const SizedBox(height: 12),

                      Text(
                        'Required seats: '
                        '${widget.requiredSeats}',
                      ),

                      const Divider(),

                      RiderFareBreakdownWidget(
                        fare: fare,
                        requestedSeats: widget.requiredSeats,
                      ),

                      const Divider(),

                      const Text(
                        'Journey preferences',

                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      buildPreferenceAgreement(match['preferenceAgreement']),

                      const SizedBox(height: 12),

                      const Text(
                        'Your seat will only be reserved '
                        'after driver approval.',

                        style: TextStyle(fontSize: 12, color: AppColors.grey),
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.orange,
                        value: consent,
                        onChanged: (value) {
                          setDialogState(() => consent = value == true);
                        },
                        title: Text(
                          'I accept the journey preferences and maximum '
                          'contribution of '
                          '${formatAmount(fare['maximumAmount'], fare['currency'])}.',
                        ),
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                    ),

                    onPressed: consent
                        ? () => Navigator.pop(dialogContext, true)
                        : null,

                    child: const Text('Accept & Send'),
                  ),
                ],
              );
            },
          );
        },
      );

      // Dialog ke darmiyan session change ho sakti hai.
      await verifyReviewSession();
    } on SessionChangedException {
      invalidateReviewSession();
      return;
    } catch (_) {
      showMessage('Unable to verify session. Please try again.');
      return;
    } finally {
      confirmingRequest = false;
    }

    if (!mounted ||
        confirmed != true ||
        !consent ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    // Rider ki explicit approval ke baad request
    await sendRideRequest(match);
  }

  // ==========================================
  // SEND RIDE REQUEST
  // ==========================================

  Future<void> sendRideRequest(Map<String, dynamic> match) async {
    if (!canRequest(match)) return;

    final rideId = match['rideShareId'] as int;

    final fare = match['fare'] as Map;

    final agreement = Map<String, dynamic>.from(match['preferenceAgreement']);

    final data = <String, dynamic>{
      'rideShareId': rideId,

      'tripPlanId': widget.tripPlanId,

      'rideRowVersion': match['rideRowVersion'],

      'acceptedPreferenceAgreement': agreement,

      'maximumAcceptedAmount': fare['maximumAmount'],
    };

    setState(() {
      isSendingRequest = true;
    });

    try {
      await verifyReviewSession();
      if (!mounted) return;
      final result = await matchingService.sendRideRequest(data);
      await verifyReviewSession();

      if (!mounted) return;

      setState(() {
        requestedRideIds.add(rideId);
      });

      // Request create ho chuki hai. Ab server response screen kholo.
      final requestId = result['requestId'];
      if (requestId is! int || requestId <= 0) {
        setState(() => requestUncertain = true);
        showMessage('Request ID unavailable. Check your sent requests.');
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RiderRequestStatusScreen(
            requestId: requestId,
            fromMatching: true,
            expectedSessionId: loadedSessionId,
          ),
        ),
      );

      // Wapas aane par purane matches ko request ke liye use nahi karna.
      if (!mounted) return;
      await verifyReviewSession();
      if (mounted) setState(() => needsRefresh = true);
    } on SessionChangedException {
      invalidateReviewSession();
    } on StateError catch (e) {
      if (!mounted) return;

      // Purana match dobara use nahi karna
      setState(() {
        needsRefresh = true;
      });

      showMessage(e.message.toString());
    } catch (_) {
      if (!mounted) return;

      // Request server par save ho sakti hai
      setState(() {
        requestUncertain = true;
      });

      showMessage(
        'Request status could not be confirmed. '
        'Check your sent requests.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSendingRequest = false;
        });
      }
    }
  }

  // ==========================================
  // CHECK SENT REQUESTS
  // ==========================================

  Future<void> checkSentRequests() async {
    if (!mounted ||
        sessionInvalid ||
        confirmingRequest ||
        loadingMatches ||
        isCheckingRequests ||
        isSendingRequest) {
      return;
    }

    setState(() {
      isCheckingRequests = true;
    });

    try {
      await verifyReviewSession();
      if (!mounted) return;
      final requests = await matchingService.getOutgoingRequests();
      await verifyReviewSession();

      final tripRequests = requests
          .where(
            (request) =>
                request['tripPlanId'] == widget.tripPlanId &&
                request['requestType'] == 'RiderRequest',
          )
          .toList();

      if (!mounted) return;

      setState(() {
        for (final request in tripRequests) {
          final rideId = request['rideShareId'];

          final status = request['requestStatus'];

          if (rideId is int && (status == 'Pending' || status == 'Accepted')) {
            requestedRideIds.add(rideId);
          }
        }
      });

      await showDialog<void>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Sent Requests'),

            content: SizedBox(
              width: double.maxFinite,
              height: 280,

              child: ListView(
                children: [
                  if (tripRequests.isEmpty)
                    const Text('No requests found for this trip.'),

                  for (final request in tripRequests)
                    ListTile(
                      title: Text('Ride #${request['rideShareId']}'),

                      subtitle: Text(
                        'Request #${request['requestId']}\n'
                        '${request['requestStatus']}',
                      ),
                    ),
                ],
              ),
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },

                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } on SessionChangedException {
      invalidateReviewSession();
    } catch (_) {
      if (!mounted) return;

      showMessage('Unable to retrieve sent requests.');
    } finally {
      if (mounted) {
        setState(() {
          isCheckingRequests = false;
        });
      }
    }
  }

  // ==========================================
  // REUSABLE CARD
  // ==========================================

  Widget sectionCard(List<Widget> children) {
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

        children: children,
      ),
    );
  }

  // ==========================================
  // JOURNEY SUMMARY
  // ==========================================

  Widget buildJourneyCard() {
    return sectionCard([
      const Text(
        'Your Journey',

        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),

      ListTile(
        contentPadding: EdgeInsets.zero,

        leading: const Icon(Icons.circle, color: Colors.green, size: 14),

        title: Text(widget.pickupText),

        subtitle: const Text('Pickup'),
      ),

      const Divider(),

      ListTile(
        contentPadding: EdgeInsets.zero,

        leading: const Icon(
          Icons.location_on_outlined,
          color: AppColors.orange,
        ),

        title: Text(widget.destinationText),

        subtitle: const Text('Destination'),
      ),

      const Divider(),

      Row(
        children: [
          const Icon(Icons.event_seat_outlined, color: AppColors.orange),

          const SizedBox(width: 10),

          Text(
            '${widget.requiredSeats} required '
            'passenger seats',
          ),
        ],
      ),
    ]);
  }

  // ==========================================
  // DETAIL ROW
  // ==========================================

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        children: [
          Expanded(
            child: Text(
              title,

              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ),

          const SizedBox(width: 10),

          Flexible(
            child: Text(
              value,

              textAlign: TextAlign.right,

              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MATCHING RIDE CARD
  // ==========================================

  Widget buildMatchCard(Map<String, dynamic> match) {
    final rideId = match['rideShareId'];

    final fare = match['fare'];

    final requested = requestedRideIds.contains(rideId);

    final overlap = match['routeOverlapPercent'];

    final double progress = overlap is num && overlap.isFinite
        ? (overlap / 100).clamp(0.0, 1.0).toDouble()
        : 0;

    return sectionCard([
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 48,
            height: 48,

            decoration: BoxDecoration(
              color: const Color(0xFFFFE8DB),

              borderRadius: BorderRadius.circular(12),
            ),

            child: const Icon(Icons.route, color: AppColors.orange, size: 28),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Ride #$rideId',

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  '${match['rideMode'] ?? 'Journey'}',

                  style: const TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),

      const SizedBox(height: 10),

      const Text(
        'Driver Journey',

        style: TextStyle(fontWeight: FontWeight.bold),
      ),

      const SizedBox(height: 8),

      Text(
        '${match['driverOrigin']} → '
        '${match['driverDestination']}',
      ),

      const Divider(height: 18),

      // Backend ne visibility filter pehle hi apply kiya hai.
      // UI sirf authorized match ka audience label dikhati hai.
      if (match['visibility'] == 'GroupOnly')
        detailRow('Visibility', 'Group Only'),
      if (match['visibility'] == 'GroupFirst')
        detailRow('Visibility', 'Group First'),
      if (match['visibility'] == 'Public') detailRow('Visibility', 'Public'),

      // Backend calculated route overlap
      detailRow('Route overlap', '${formatNumber(overlap)}%'),

      if (overlap is num && overlap.isFinite)
        LinearProgressIndicator(
          value: progress,

          minHeight: 6,

          borderRadius: BorderRadius.circular(10),

          color: Colors.green,

          backgroundColor: AppColors.border,
        ),

      const SizedBox(height: 10),

      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: const Text('Route details', style: TextStyle(fontSize: 13)),
        children: [
          detailRow('Match score', formatNumber(match['matchScore'])),

          detailRow(
            'Shared distance',
            '${formatNumber(match['sharedDistanceKm'])} km',
          ),

          detailRow(
            'Driver route distance',
            '${formatNumber(match['driverRouteDistanceKm'])} km',
          ),

          detailRow(
            'Additional detour',
            '${formatNumber(match['totalDetourKm'])} km',
          ),
        ],
      ),
      detailRow('Pickup', '${match['riderOrigin'] ?? widget.pickupText}'),
      detailRow(
        'Drop-off',
        '${match['riderDestination'] ?? widget.destinationText}',
      ),
      detailRow(
        'Driver departure',
        formatDateTime(match['driverDepartureTime']),
      ),
      detailRow(
        'Shared distance',
        '${formatNumber(match['sharedDistanceKm'])} km',
      ),

      detailRow('Estimated pickup', formatDateTime(match['estimatedPickupAt'])),

      detailRow(
        'Estimated drop-off',
        formatDateTime(match['estimatedDropOffAt']),
      ),

      const SizedBox(height: 12),

      // Selected ride ki details mein full breakdown; list mein compact card.
      RiderFareBreakdownWidget(
        fare: fare is Map ? fare : null,
        requestedSeats: widget.requiredSeats,
        compact: widget.selectedRideId == null,
      ),

      const SizedBox(height: 16),

      if (requested)
        Container(
          width: double.infinity,

          padding: const EdgeInsets.all(12),

          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),

            borderRadius: BorderRadius.circular(10),
          ),

          child: const Text(
            'Pending or accepted request exists',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
          ),
        )
      else ...[
        if (!canRequest(match) &&
            !isSendingRequest &&
            !needsRefresh &&
            !requestUncertain)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),

            child: Text(
              'Request unavailable. Fare or '
              'preference details require verification.',

              style: TextStyle(fontSize: 12, color: AppColors.grey),
            ),
          ),

        AppButton(
          title: 'Review & Request',

          height: 48,

          borderRadius: 12,

          onPressed: canRequest(match)
              ? () {
                  confirmRideRequest(match);
                }
              : null,
        ),
      ],
    ]);
  }

  // ==========================================
  // EMPTY MATCHING STATE
  // ==========================================

  Widget buildEmptyState() {
    // Selected ride unavailable ho to koi doosri ride
    // automatically show nahi karni.
    if (widget.selectedRideId != null) {
      return sectionCard([
        const Text(
          'Selected ride is no longer available.',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          'Return to your trip to view the latest matching rides.',
          style: TextStyle(color: AppColors.grey),
        ),
        const SizedBox(height: 16),
        AppButton(
          title: 'Return to Trip',
          height: 48,
          onPressed: () => Navigator.pop(context),
        ),
      ]);
    }

    return sectionCard([
      const Center(
        child: Icon(Icons.search_off, size: 64, color: AppColors.grey),
      ),

      const SizedBox(height: 16),

      const Center(
        child: Text(
          'No Matching Rides Found',

          textAlign: TextAlign.center,

          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),

      const SizedBox(height: 10),

      const Text(
        'No compatible driver rides are currently '
        'available for this trip plan.',

        textAlign: TextAlign.center,

        style: TextStyle(color: AppColors.grey),
      ),

      const SizedBox(height: 20),

      AppButton(
        title: 'Search Again',

        height: 48,

        onPressed: loadMatchingRides,
      ),
    ]);
  }

  // ==========================================
  // REQUEST STATUS CARD
  // ==========================================

  Widget buildRequestStatusCard() {
    return sectionCard([
      Text(
        requestUncertain ? 'Check Request Status' : 'Refresh Required',

        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: AppColors.orange,
        ),
      ),

      const SizedBox(height: 10),

      Text(
        requestUncertain
            ? 'Your request may have been saved. '
                  'Check sent requests before trying again.'
            : 'Ride availability or fare may have changed. '
                  'Refresh matching results.',
      ),

      const SizedBox(height: 12),

      AppButton(
        title: requestUncertain ? 'Check Sent Requests' : 'Refresh Matches',

        height: 48,

        onPressed: requestUncertain ? checkSentRequests : loadMatchingRides,
      ),
    ]);
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final busy = isSendingRequest || isCheckingRequests;

    return PopScope(
      canPop: !busy,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,

          automaticallyImplyLeading: !busy,

          title: const Text('Matching Rides'),

          actions: [
            IconButton(
              tooltip: 'Sent requests',

              onPressed: busy || sessionInvalid || isLoading
                  ? null
                  : checkSentRequests,

              icon: const Icon(Icons.send_outlined),
            ),

            IconButton(
              tooltip: 'Refresh matches',

              onPressed: busy || isLoading || sessionInvalid
                  ? null
                  : loadMatchingRides,

              icon: const Icon(Icons.refresh),
            ),
          ],
        ),

        body: SafeArea(
          child: AbsorbPointer(
            absorbing: busy,

            child: ListView(
              padding: const EdgeInsets.all(20),

              children: [
                if (!sessionInvalid) buildJourneyCard(),

                const SizedBox(height: 20),

                if (busy) ...[
                  const LinearProgressIndicator(color: AppColors.orange),

                  const SizedBox(height: 12),

                  Text(
                    isSendingRequest
                        ? 'Sending ride request...'
                        : 'Checking sent requests...',
                  ),

                  const SizedBox(height: 16),
                ],

                if (requestUncertain || needsRefresh) ...[
                  buildRequestStatusCard(),

                  const SizedBox(height: 16),
                ],

                if (isLoading)
                  buildFindingRideCard()
                else if (errorMessage != null)
                  sectionCard([
                    Text(errorMessage!),

                    TextButton(
                      onPressed: sessionInvalid
                          ? () => Navigator.pop(context)
                          : loadMatchingRides,
                      child: Text(sessionInvalid ? 'Go Back' : 'Retry'),
                    ),
                  ])
                else if (matches.isEmpty)
                  buildEmptyState()
                else ...[
                  Text(
                    '${matches.length} Matching Rides',

                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    '$candidatesConsidered rides evaluated',

                    style: const TextStyle(color: AppColors.grey, fontSize: 12),
                  ),

                  if (candidateLimitReached)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),

                      child: Text(
                        'Search limit reached. '
                        'More rides may be available.',

                        style: TextStyle(color: AppColors.grey, fontSize: 12),
                      ),
                    ),

                  const SizedBox(height: 16),

                  for (final match in matches) ...[
                    buildMatchCard(match),

                    const SizedBox(height: 16),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
