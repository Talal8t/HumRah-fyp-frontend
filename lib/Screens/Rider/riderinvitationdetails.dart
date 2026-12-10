import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_request_service.dart';
import 'package:fyp/services/booking_service.dart';
import 'package:fyp/services/rider_trip_plan_service.dart';
import 'package:fyp/services/rider_activity_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/models/journey_state.dart';
import 'package:fyp/widgets/journey_preference_options.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/rider_fare_breakdown_widget.dart';
import 'package:fyp/theme/app_colors.dart';

import 'riderjourney.dart';

class RiderInvitationDetailsScreen extends StatefulWidget {
  final int requestId;
  final String? expectedSessionId;
  final int? expectedTripPlanId;
  final bool embedded;
  final ValueChanged<bool>? onActionBusyChanged;

  const RiderInvitationDetailsScreen({
    super.key,
    required this.requestId,
    this.expectedSessionId,
    this.expectedTripPlanId,
    this.embedded = false,
    this.onActionBusyChanged,
  });

  @override
  State<RiderInvitationDetailsScreen> createState() =>
      _RiderInvitationDetailsScreenState();
}

class _RiderInvitationDetailsScreenState
    extends State<RiderInvitationDetailsScreen>
    with
        WidgetsBindingObserver,
        AutomaticKeepAliveClientMixin<RiderInvitationDetailsScreen> {
  @override
  bool get wantKeepAlive => widget.embedded;
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final requestService = RideRequestService(protectedApi: protectedApi);
  late final bookingService = BookingService(protectedApi: protectedApi);
  late final tripService = RiderTripPlanService(protectedApi: protectedApi);
  late final activity = RiderActivityService(protectedApi: protectedApi);

  // =====================================
  // INVITATION STATE
  // =====================================

  Map<String, dynamic>? request;
  Map<String, dynamic>? preview;
  Map<String, dynamic>? booking;

  Map<String, Map<String, dynamic>> definitions = {};

  bool isLoading = false;
  bool isBusy = false;
  bool consent = false;

  String? errorMessage;
  String? actionMessage;

  // =====================================
  // AUTOMATIC UPDATE STATE
  // =====================================

  Timer? timer;
  VoidCallback? unsubscribeRealtime;

  bool realtimePending = false;
  bool foreground = true;
  bool sessionInvalid = false;

  String? loadedSessionId;

  DateTime? lastRefresh;

  int generation = 0;

  // Acceptance ke baad automatic journey navigation ke liye.
  bool acceptanceAttempted = false;

  // Successful acceptance ke baad dobara POST nahi karni.
  bool acceptanceAcknowledged = false;

  // Journey screen automatically sirf aik martaba open hogi.
  bool journeyOpened = false;

  String get status => request?['requestStatus']?.toString() ?? '';

  bool get visible =>
      mounted &&
      foreground &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  // =====================================
  // INITIALIZATION
  // =====================================

  @override
  void initState() {
    super.initState();
    loadedSessionId = widget.expectedSessionId;

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !foreground) return;

      startUpdates();
      loadInvitation();
    });
  }

  // =====================================
  // AUTOMATIC UPDATES
  // =====================================

  void startUpdates() {
    if (!mounted || !foreground || sessionInvalid) return;

    timer?.cancel();

    // Existing shared SignalR connection reuse karo.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((_) {
      if (visible) {
        realtimePending = true;
      }
    }, resources: {'RideRequests', 'Lifecycle'});

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!visible || isBusy || isLoading) return;

      final last = lastRefresh;
      final elapsed = last == null
          ? 5000
          : DateTime.now().difference(last).inMilliseconds;

      // SignalR events par unnecessary multiple API calls nahi karni.
      if (elapsed >= 5000 || (realtimePending && elapsed >= 2000)) {
        realtimePending = false;

        loadInvitation(automatic: true);
      }
    });
  }

  void stopUpdates() {
    timer?.cancel();
    timer = null;

    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;

    realtimePending = false;
  }

  // =====================================
  // APPLICATION LIFECYCLE
  // =====================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    final resumed = state == AppLifecycleState.resumed;

    if (foreground == resumed) return;

    foreground = resumed;
    generation++;

    if (!foreground) {
      stopUpdates();

      // Background se return par fresh consent zaroori hai.
      setState(() {
        consent = false;
        preview = null;
        booking = null;
      });
    } else if (!sessionInvalid) {
      lastRefresh = null;

      startUpdates();
      loadInvitation();
    }
  }

  @override
  void dispose() {
    generation++;

    stopUpdates();

    WidgetsBinding.instance.removeObserver(this);

    api.close();
    super.dispose();
  }

  // =====================================
  // SESSION VALIDATION
  // =====================================

  Future<void> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      sessionInvalid = true;

      throw StateError('Session unavailable.');
    }

    loadedSessionId = id;
  }

  bool validResponse(int currentGeneration) {
    return visible && generation == currentGeneration;
  }

  void clearSessionData() {
    if (!mounted) return;

    generation++;
    stopUpdates();

    setState(() {
      sessionInvalid = true;
      request = null;
      preview = null;
      booking = null;
      definitions = {};
      consent = false;
      actionMessage = null;

      errorMessage = 'Session unavailable. Please reopen your invitation.';
    });
  }

  // =====================================
  // INVITATION VALIDATION
  // =====================================

  // Sirf received pending invitation ko accept kar sakte hain.
  bool get pendingInvitation =>
      request?['requestId'] == widget.requestId &&
      request?['requestType'] == 'DriverInvitation' &&
      request?['direction'] == 'Incoming' &&
      request?['requestStatus'] == 'Pending' &&
      request?['canAccept'] == true;

  // Accepted invitation ke saath actual valid booking honi chahiye.
  bool get hasJourney =>
      !sessionInvalid &&
      errorMessage == null &&
      status == 'Accepted' &&
      JourneyState.riderCanOpen(booking) &&
      booking?['requestId'] == widget.requestId &&
      booking?['rideShareId'] == request?['rideShareId'] &&
      booking?['tripPlanId'] == request?['tripPlanId'] &&
      booking?['riderUserId'] == request?['riderUserId'];

  // Decline ki permission server ke actual request flags se lo.
  bool get canDeclineInvitation =>
      foreground &&
      !sessionInvalid &&
      !isLoading &&
      !isBusy &&
      !acceptanceAcknowledged &&
      errorMessage == null &&
      request?['requestId'] == widget.requestId &&
      request?['requestType'] == 'DriverInvitation' &&
      request?['direction'] == 'Incoming' &&
      status == 'Pending' &&
      request?['canReject'] == true;

  bool get canAcceptInvitation =>
      foreground &&
      !sessionInvalid &&
      !isLoading &&
      !isBusy &&
      !acceptanceAcknowledged &&
      errorMessage == null &&
      consent &&
      validPreview;

  // =====================================
  // CHECK WHETHER REVIEWED TERMS CHANGED
  // =====================================

  bool sameTerms(
    Map<String, dynamic> latestRequest,
    Map<String, dynamic>? latestPreview,
    Map<String, Map<String, dynamic>> latestDefinitions,
  ) {
    if (request == null || preview == null || latestPreview == null) {
      return false;
    }

    // Rider ne jo journey information review ki thi,
    // woh change ho to consent reset karni hai.
    const requestFields = [
      'requestId',
      'rideShareId',
      'tripPlanId',
      'riderUserId',
      'pickupLocation',
      'dropoffLocation',
      'requestedSeats',
      'luggageBags',
      'requestStatus',
      'canAccept',
      'preferenceAgreement',
    ];

    for (final field in requestFields) {
      if (jsonEncode(request![field]) != jsonEncode(latestRequest[field])) {
        return false;
      }
    }

    const previewFields = [
      'rideRowVersion',
      'rideShareId',
      'tripPlanId',
      'estimatedPickupAt',
      'estimatedDropOffAt',
      'preferenceAgreement',
    ];

    for (final field in previewFields) {
      if (jsonEncode(preview![field]) != jsonEncode(latestPreview[field])) {
        return false;
      }
    }

    final oldFare = preview!['fare'];
    final newFare = latestPreview['fare'];

    if (oldFare is! Map || newFare is! Map) {
      return false;
    }

    // Rider ko dikhayi gayi tamam financial terms compare karo.
    const fareFields = [
      'estimatedAmount',
      'maximumAmount',
      'currency',
      'sharedDistanceKm',
      'sharedJourneyAmount',
      'eligibleDetourAmount',
      'platformFeeAmount',
    ];

    for (final field in fareFields) {
      if (oldFare[field] != newFare[field]) {
        return false;
      }
    }

    // Preference definitions change hon to fresh consent lo.
    return jsonEncode(definitions) == jsonEncode(latestDefinitions);
  }

  // =====================================
  // LOAD INVITATION
  // =====================================

  Future<void> loadInvitation({bool automatic = false}) async {
    if (!visible || isLoading || isBusy) return;

    final currentGeneration = generation;

    lastRefresh = DateTime.now();

    setState(() {
      isLoading = true;

      // Manual refresh par purani consent reset karo.
      // Automatic refresh par unchanged consent preserve hogi.
      if (!automatic) {
        consent = false;
      }
    });

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      final userId = await activity.getUserId();

      final data = await requestService.getRequestById(widget.requestId);

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Verify ke invitation actual current rider ki hai.
      if (data['requestId'] != widget.requestId ||
          data['riderUserId'] != userId ||
          data['requestType'] != 'DriverInvitation' ||
          data['direction'] != 'Incoming' ||
          (widget.expectedTripPlanId != null &&
              data['tripPlanId'] != widget.expectedTripPlanId) ||
          !JourneyState.validId(data['rideShareId']) ||
          !JourneyState.validId(data['tripPlanId'])) {
        throw StateError('Invalid rider invitation.');
      }

      Map<String, dynamic>? latestPreview;
      Map<String, dynamic>? foundBooking;

      final catalog = <String, Map<String, dynamic>>{};

      // Pending invitation ke liye latest preview retrieve karo.
      if (JourneyState.reviewableInvitation(data)) {
        final latest = await requestService.getRequestPreview(widget.requestId);

        final agreement = latest['preferenceAgreement'];

        // Khali agreement valid hai.
        // Sirf actual preference labels load karo.
        if (agreement is Map && agreement.isNotEmpty) {
          final items = JourneyPreferences.validateCatalog(
            await tripService.getRiderPreferences(),
          );

          for (final item in items) {
            catalog[item['preferenceId'].toString()] = item;
          }
        }

        latestPreview = latest;
      }

      // Accepted invitation ke baad actual booking retrieve karo.
      if (data['requestStatus'] == 'Accepted') {
        final rows = await activity.getMyBookings(userId);

        for (final row in rows) {
          if (row['requestId'] == widget.requestId &&
              row['rideShareId'] == data['rideShareId'] &&
              row['tripPlanId'] == data['tripPlanId'] &&
              row['riderUserId'] == userId &&
              JourneyState.validId(row['bookingId'])) {
            foundBooking = row;
            break;
          }
        }
      }

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Background refresh par sirf unchanged terms ki consent preserve karo.
      final keepConsent =
          automatic && consent && sameTerms(data, latestPreview, catalog);

      setState(() {
        request = data;
        preview = latestPreview;
        booking = foundBooking;
        definitions = catalog;

        consent = keepConsent;

        errorMessage = null;

        if (status != 'Pending') {
          actionMessage = null;
          consent = false;
        }
      });

      // Actual backend preview ki validation preserve ki hai.
      if (pendingInvitation && !validPreview) {
        throw StateError('Invalid or changed invitation preview.');
      }
    } catch (e) {
      if (!mounted) return;

      if (sessionInvalid) {
        clearSessionData();
      } else if (validResponse(currentGeneration)) {
        setState(() {
          preview = null;
          booking = null;
          consent = false;

          errorMessage = e is StateError
              ? e.message.toString()
              : 'Unable to load the latest invitation.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }

    // Actual booking confirm hone ke baad hi automatically journey kholo.
    if (!widget.embedded &&
        validResponse(currentGeneration) &&
        acceptanceAttempted &&
        !journeyOpened &&
        hasJourney &&
        JourneyState.activeBookings.contains(booking?['bookingStatus'])) {
      await openJourney();
    }
  }

  // =====================================
  // VALIDATE ACCEPTANCE PREVIEW
  // =====================================

  // Backend ka actual RowVersion, agreement aur fare validate karo.
  bool get validPreview {
    final version = preview?['rideRowVersion'];
    final agreement = preview?['preferenceAgreement'];
    final fare = preview?['fare'];

    if (!pendingInvitation ||
        version is! String ||
        agreement is! Map ||
        fare is! Map ||
        preview?['rideShareId'] != request?['rideShareId'] ||
        preview?['tripPlanId'] != request?['tripPlanId']) {
      return false;
    }

    try {
      if (base64Decode(version).length != 8) return false;
    } catch (_) {
      return false;
    }

    final saved = request?['preferenceAgreement'];

    if (saved is! Map || saved.length != agreement.length) {
      return false;
    }

    for (final entry in agreement.entries) {
      if (entry.key is! String ||
          entry.value is! bool ||
          !definitions.containsKey(entry.key) ||
          saved[entry.key] != entry.value) {
        return false;
      }
    }

    // Fare widget aur acceptance dono same currency use karein.
    if (fare['currency'] != 'PKR') return false;

    // Missing ya invalid breakdown par consent allow nahi karni.
    const breakdownFields = [
      'sharedDistanceKm',
      'sharedJourneyAmount',
      'eligibleDetourAmount',
      'platformFeeAmount',
    ];

    for (final field in breakdownFields) {
      final value = fare[field];
      if (value is! num || !value.isFinite || value < 0) {
        return false;
      }
    }

    final estimate = fare['estimatedAmount'];
    final maximum = fare['maximumAmount'];

    return estimate is num &&
        maximum is num &&
        estimate.isFinite &&
        maximum.isFinite &&
        estimate >= 0 &&
        maximum >= estimate &&
        maximum == double.parse(maximum.toStringAsFixed(2));
  }

  // =====================================
  // ACCEPT INVITATION
  // =====================================

  // Rider latest quote ki maximum contribution khud accept karega.
  Future<void> acceptInvitation() async {
    if (!visible || !canAcceptInvitation) return;

    final version = preview!['rideRowVersion'] as String;

    final agreement = Map<String, dynamic>.from(
      preview!['preferenceAgreement'] as Map,
    );

    final maximum = (preview!['fare'] as Map)['maximumAmount'] as num;

    final currentGeneration = generation;
    final notifyBusy = widget.onActionBusyChanged;

    setState(() {
      isBusy = true;
      consent = false;
      actionMessage = null;
    });
    notifyBusy?.call(true);

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Existing BookingService aur acceptance payload unchanged hain.
      acceptanceAttempted = true;

      await bookingService.acceptRequest(
        widget.requestId,
        version,
        agreement,
        maximumAcceptedAmount: maximum,
      );

      await verifySession();

      if (!mounted) return;

      setState(() {
        acceptanceAcknowledged = true;

        actionMessage = 'Invitation accepted. Checking your booking.';
      });
    } catch (e) {
      if (!mounted) return;

      if (sessionInvalid) {
        clearSessionData();
      } else {
        setState(() {
          actionMessage = e is StateError
              ? e.message.toString()
              : 'Acceptance could not be confirmed. '
                    'Checking latest request status.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
      // Unknown result par POST automatically repeat nahi karni.
      // Pehle GET se latest status aur actual booking check karo.
      try {
        if (visible) await loadInvitation();
      } finally {
        // Child dispose ho jaye tab bhi parent ko unlock karo.
        notifyBusy?.call(false);
      }
    }
  }

  // Reject API call se pehle fresh request aur session verify karo.
  Future<void> declineInvitation() async {
    if (!visible || !canDeclineInvitation) return;
    final previous = request!;
    final currentGeneration = generation;
    final notifyBusy = widget.onActionBusyChanged;
    setState(() {
      isBusy = true;
      consent = false;
      actionMessage = null;
    });
    notifyBusy?.call(true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Decline invitation?'),
          content: const Text(
            'Your trip plan remains saved. You can keep searching if it is still active.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Keep invitation'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Decline'),
            ),
          ],
        ),
      );
      if (confirmed != true || !validResponse(currentGeneration)) return;
      await verifySession();
      if (!validResponse(currentGeneration)) return;
      final latest = await requestService.getRequestById(widget.requestId);
      await verifySession();
      if (!validResponse(currentGeneration)) return;
      if (latest['requestId'] != widget.requestId ||
          latest['riderUserId'] != previous['riderUserId'] ||
          latest['rideShareId'] != previous['rideShareId'] ||
          latest['tripPlanId'] != previous['tripPlanId'] ||
          latest['requestType'] != 'DriverInvitation' ||
          latest['direction'] != 'Incoming' ||
          latest['requestStatus'] != 'Pending' ||
          latest['canReject'] != true) {
        if (mounted) {
          setState(
            () => actionMessage = 'Invitation changed. Checking latest status.',
          );
        }
        return;
      }
      await requestService.rejectRequest(widget.requestId);
      await verifySession();
      if (mounted) {
        setState(
          () => actionMessage = 'Invitation declined. Checking your trip.',
        );
      }
    } catch (_) {
      if (mounted) {
        if (sessionInvalid) {
          clearSessionData();
        } else {
          setState(
            () => actionMessage =
                'Decline could not be confirmed. Checking latest status.',
          );
        }
      }
    } finally {
      try {
        if (mounted) {
          setState(() => isBusy = false);
          // Unknown PATCH result par automatic repeat nahi karni.
          if (visible) await loadInvitation();
        }
      } finally {
        notifyBusy?.call(false);
      }
    }
  }

  // =====================================
  // OPEN RIDER JOURNEY
  // =====================================

  Future<void> openJourney() async {
    if (!visible || !hasJourney || isLoading || isBusy) {
      return;
    }

    final selectedBooking = booking!;

    final currentGeneration = generation;

    setState(() {
      isBusy = true;
    });

    try {
      await verifySession();

      if (!mounted || !validResponse(currentGeneration) || !hasJourney) {
        return;
      }

      // Automatic navigation repeat hone se bachao.
      journeyOpened = true;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RiderJourneyScreen(
            rideId: selectedBooking['rideShareId'] as int,
            bookingId: selectedBooking['bookingId'] as int,
          ),
        ),
      );
    } catch (_) {
      if (sessionInvalid) {
        clearSessionData();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open your journey.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });

        // Journey screen se wapas aane par fresh status lo.
        if (visible) {
          await loadInvitation();
        }
      }
    }
  }

  // =====================================
  // STATUS INFORMATION
  // =====================================

  String get statusText {
    if (errorMessage != null) {
      return 'Checking latest status';
    }

    if (status == 'Accepted') {
      if (booking?['bookingStatus'] == 'Completed') {
        return 'Journey completed';
      }

      if (booking?['bookingStatus'] == 'Cancelled') {
        return 'Booking cancelled';
      }

      if (booking?['bookingStatus'] == 'NoShow') {
        return 'Marked as no show';
      }

      return hasJourney ? 'Booking confirmed' : 'Accepted — checking booking';
    }

    if (status == 'Pending') return 'Pending';
    if (status == 'Rejected') return 'Declined';
    if (status == 'Expired') return 'Expired';
    if (status == 'Cancelled') return 'Cancelled';

    return status.isEmpty ? 'Checking invitation' : status;
  }

  String get unavailableMessage {
    if (status == 'Expired') {
      return 'This invitation has expired.';
    }

    if (status == 'Rejected') {
      return 'This invitation was declined.';
    }

    if (status == 'Cancelled') {
      return 'This invitation has been cancelled.';
    }

    return 'This invitation is no longer available for acceptance.';
  }

  // =====================================
  // FORMAT AMOUNT AND DATE
  // =====================================

  String amount(dynamic value) => value is num && value.isFinite
      ? 'Rs. ${value.toStringAsFixed(2)}'
      : 'Unavailable';

  String dateText(dynamic value) {
    return JourneyState.displayBackendDateTime(value);
  }

  // =====================================
  // REUSABLE DETAIL ROW
  // =====================================

  Widget detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.grey)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // REUSABLE CARD
  // =====================================

  Widget card(String title, List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...children,
      ],
    ),
  );

  // =====================================
  // ACCEPTED INVITATION CARD
  // =====================================

  Widget buildAcceptedCard() {
    return card(hasJourney ? 'Your booking' : 'Invitation accepted', [
      if (hasJourney) ...[
        const Center(
          child: Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: 48,
          ),
        ),

        const SizedBox(height: 12),

        detail('Booking status', statusText),

        const SizedBox(height: 12),

        if (!widget.embedded)
          AppButton(
            title: booking?['bookingStatus'] == 'Completed'
                ? 'View Journey Summary'
                : 'View Journey',
            height: 48,
            borderRadius: 12,
            onPressed: isBusy || isLoading ? null : openJourney,
          ),
      ] else ...[
        Text(
          booking == null
              ? 'Checking your confirmed booking automatically.'
              : 'Booking status: ${booking!['bookingStatus']}',
        ),
      ],

      const SizedBox(height: 10),

      // Existing My Trips return contract preserve karo.
      if (!widget.embedded)
        AppButton(
          title: 'View Bookings',
          height: 48,
          variant: AppButtonVariant.outlined,
          onPressed: isBusy ? null : () => Navigator.pop(context, true),
        ),
    ]);
  }

  // =====================================
  // MAIN CONTENT
  // =====================================

  Widget buildContent() {
    // Sirf initial load par full loader.
    // Background refresh mein existing cards visible rahenge.
    if (isLoading && request == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }

    final fare = preview?['fare'];
    final agreement = preview?['preferenceAgreement'];
    final seats = request?['requestedSeats'];

    final children = <Widget>[
      if (actionMessage != null) ...[
        Text(actionMessage!, style: const TextStyle(color: AppColors.orange)),
        const SizedBox(height: 12),
      ],

      if (request != null)
        card('Ride Invitation', [
          detail('Status', statusText),

          detail(
            'Pickup',
            request!['pickupLocation']?.toString() ?? 'Unavailable',
          ),

          detail(
            'Destination',
            request!['dropoffLocation']?.toString() ?? 'Unavailable',
          ),

          detail(
            'Requested seats',
            request!['requestedSeats']?.toString() ?? 'Unavailable',
          ),
        ]),

      if (errorMessage != null) ...[
        Text(errorMessage!, style: const TextStyle(color: Colors.red)),

        if (!sessionInvalid)
          TextButton(
            onPressed: isBusy || isLoading ? null : loadInvitation,
            child: const Text('Retry connection'),
          ),
      ] else if (validPreview && fare is Map && agreement is Map) ...[
        card('Journey details', [
          detail('Estimated pickup', dateText(preview?['estimatedPickupAt'])),

          detail(
            'Estimated drop-off',
            dateText(preview?['estimatedDropOffAt']),
          ),
        ]),

        card('Journey preference agreement', [
          if (agreement.isEmpty) const Text('No specific preferences agreed.'),

          for (final entry in agreement.entries)
            detail(
              JourneyPreferences.title(definitions[entry.key]!),

              JourneyPreferences.valueText(
                definitions[entry.key]!,
                entry.value as bool,
              ),
            ),
        ]),

        // Backend ki complete financial breakdown display karo.
        RiderFareBreakdownWidget(
          fare: fare,
          requestedSeats: seats is int && seats > 0 ? seats : null,
        ),

        const SizedBox(height: 16),

        card('Your consent', [
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.orange,

            value: consent,

            onChanged: isBusy || isLoading || acceptanceAcknowledged
                ? null
                : (value) => setState(() {
                    consent = value == true;
                  }),

            title: Text(
              'I agree to the journey preferences '
              'and accept a maximum contribution of '
              '${amount(fare['maximumAmount'])}.',
            ),
          ),
        ]),

        AppButton(
          title: acceptanceAcknowledged
              ? 'Checking Booking...'
              : widget.embedded
              ? 'Confirm Ride'
              : 'Accept Invitation',

          height: 48,
          borderRadius: 12,

          onPressed: canAcceptInvitation ? acceptInvitation : null,
        ),
      ] else if (status == 'Accepted') ...[
        buildAcceptedCard(),
      ] else if (request != null)
        Text(unavailableMessage),

      // Reject karne ke liye fare consent zaroori nahi hai.
      if (request != null &&
          status == 'Pending' &&
          request?['canReject'] == true) ...[
        const SizedBox(height: 8),
        AppButton(
          title: 'Decline',
          variant: AppButtonVariant.outlined,
          height: 48,
          onPressed: canDeclineInvitation ? declineInvitation : null,
        ),
      ],
      if (isBusy)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          ),
        ),
    ];
    // Parent ListView mein nested scrolling ya Scaffold ki zaroorat nahi.
    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return ListView(padding: const EdgeInsets.all(20), children: children);
  }

  // =====================================
  // MAIN SCREEN
  // =====================================

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.embedded) return buildContent();
    return PopScope(
      canPop: !isBusy,
      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,
          title: const Text('Invitation Details'),
          automaticallyImplyLeading: !isBusy,

          // Normal manual refresh ki zaroorat nahi.
          // Connection error par retry button available hai.
        ),

        body: SafeArea(child: buildContent()),
      ),
    );
  }
}
