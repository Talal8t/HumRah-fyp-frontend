import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:fyp/models/journey_state.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_request_service.dart';
import 'package:fyp/services/rider_activity_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

import 'riderjourney.dart';
import 'riderfindingride.dart';

class RiderRequestStatusScreen extends StatefulWidget {
  final int requestId;
  final bool fromMatching;
  final String? expectedSessionId;

  const RiderRequestStatusScreen({
    super.key,
    required this.requestId,
    this.fromMatching = false,
    this.expectedSessionId,
  });

  @override
  State<RiderRequestStatusScreen> createState() =>
      _RiderRequestStatusScreenState();
}

class _RiderRequestStatusScreenState extends State<RiderRequestStatusScreen>
    with WidgetsBindingObserver {
  // =====================================
  // COLORS
  // =====================================

  static const page = Color(0xFFF6F4F0);
  static const accent = Color(0xFFE86A2A);
  static const border = Color(0xFFDED8D0);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const soft = Color(0xFFFCEDE3);
  static const green = Color(0xFF278347);

  // =====================================
  // SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final requests = RideRequestService(protectedApi: protectedApi);

  late final activity = RiderActivityService(protectedApi: protectedApi);

  // =====================================
  // STATE MANAGEMENT
  // =====================================

  Map<String, dynamic>? request;
  Map<String, dynamic>? plan;
  Map<String, dynamic>? booking;

  Timer? timer;
  VoidCallback? unsubscribeRealtime;

  bool realtimePending = false;
  bool foreground = true;
  bool loading = false;
  bool acting = false;

  String? error;

  int ticks = 0;

  String? loadedSessionId;

  bool sessionInvalid = false;

  int generation = 0;

  bool observedPending = false;

  bool journeyOpened = false;

  // Backend se received actual request status.
  String get status => request?['requestStatus']?.toString() ?? '';

  // Screen visible aur current session valid honi chahiye.
  bool get visible =>
      mounted &&
      foreground &&
      !sessionInvalid &&
      (ModalRoute.of(context)?.isCurrent ?? false);

  // Accepted request ke saath valid booking bhi honi chahiye.
  bool get hasJourney =>
      !sessionInvalid &&
      error == null &&
      status == 'Accepted' &&
      JourneyState.riderCanOpen(booking) &&
      booking?['rideShareId'] == request?['rideShareId'] &&
      booking?['tripPlanId'] == request?['tripPlanId'] &&
      booking?['requestId'] == widget.requestId &&
      booking?['riderUserId'] == request?['riderUserId'];

  // Journey automatically sirf aik martaba open hogi.
  bool get canAutomaticallyOpenJourney =>
      visible &&
      hasJourney &&
      !loading &&
      !acting &&
      !journeyOpened &&
      (observedPending || widget.fromMatching) &&
      JourneyState.activeBookings.contains(booking?['bookingStatus']);

  // Progress bar trip window represent karti hai.
  // Request expiry ka final decision backend karega.
  double? get progress => request?['requestedAt'] == null
      ? null
      : JourneyState.remainingProgress(plan, startAt: request?['requestedAt']);

  // =====================================
  // INITIALIZATION
  // =====================================

  @override
  void initState() {
    super.initState();
    loadedSessionId = widget.expectedSessionId;

    WidgetsBinding.instance.addObserver(this);

    foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      startTimer();
      refresh();
    });
  }

  // =====================================
  // AUTOMATIC UPDATES
  // =====================================

  void startTimer() {
    timer?.cancel();

    if (!foreground || sessionInvalid) return;

    // Existing shared SignalR connection reuse karo.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((_) {
      if (visible) {
        realtimePending = true;
      }
    }, resources: {'RideRequests', 'Lifecycle'});

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!visible || acting) return;

      ticks++;

      // Progress bar har second update karna.
      if (status == 'Pending') {
        setState(() {});
      }

      // SignalR event ya 5-second fallback polling.
      if (!loading && (realtimePending || ticks % 5 == 0)) {
        realtimePending = false;

        refresh();
      }
    });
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

    if (foreground && !sessionInvalid) {
      realtimePending = true;

      startTimer();

      refresh();
    } else {
      timer?.cancel();

      unsubscribeRealtime?.call();

      unsubscribeRealtime = null;

      if (!sessionInvalid) {
        setState(() {
          error = 'Checking latest response.';
        });
      }
    }
  }

  @override
  void dispose() {
    generation++;

    timer?.cancel();

    unsubscribeRealtime?.call();

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }

  // =====================================
  // SESSION VALIDATION
  // =====================================

  Future<void> verifySession() async {
    final currentSessionId = await session.getSessionId();

    // Doosre account ke liye previous data reuse nahi karna.
    if (currentSessionId == null ||
        (loadedSessionId != null && loadedSessionId != currentSessionId)) {
      sessionInvalid = true;

      throw StateError('Session unavailable.');
    }

    loadedSessionId = currentSessionId;
  }

  bool validResponse(int currentGeneration) {
    return visible && !acting && generation == currentGeneration;
  }

  void clearSessionData() {
    if (!mounted) return;

    generation++;

    timer?.cancel();

    unsubscribeRealtime?.call();

    unsubscribeRealtime = null;

    setState(() {
      sessionInvalid = true;

      request = null;
      plan = null;
      booking = null;

      error = 'Session unavailable. Please reopen your request.';
    });
  }

  // =====================================
  // REFRESH REQUEST STATUS
  // =====================================

  Future<void> refresh() async {
    if (!visible || loading || acting) return;

    final currentGeneration = generation;

    setState(() {
      loading = true;
    });

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Current logged-in rider ki ID retrieve karo.
      final userId = await activity.getUserId();

      final data = await requests.getRequestById(widget.requestId);

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Request isi logged-in rider ki honi chahiye.
      if (data['requestId'] != widget.requestId ||
          data['riderUserId'] != userId ||
          data['direction'] != 'Outgoing' ||
          data['requestType'] != 'RiderRequest' ||
          !JourneyState.validId(data['rideShareId']) ||
          !JourneyState.validId(data['tripPlanId'])) {
        throw StateError('Invalid outgoing request.');
      }

      Map<String, dynamic>? found;

      // Accepted request ke baad actual booking retrieve karo.
      if (data['requestStatus'] == 'Accepted') {
        final rows = await activity.getMyBookings(userId);

        await verifySession();

        if (!validResponse(currentGeneration)) return;

        for (final row in rows) {
          if (row['requestId'] == widget.requestId &&
              row['rideShareId'] == data['rideShareId'] &&
              row['tripPlanId'] == data['tripPlanId'] &&
              row['riderUserId'] == userId &&
              JourneyState.validId(row['bookingId'])) {
            found = row;

            break;
          }
        }
      }

      Map<String, dynamic>? latestPlan;

      // Trip plan ka expiry time retrieve karna.
      try {
        final tripId = data['tripPlanId'];

        final response = await protectedApi.get(
          '/api/rider/trip-plans/$tripId',
        );

        await verifySession();

        if (!validResponse(currentGeneration)) return;

        if (response.statusCode != 200) {
          throw StateError('Trip unavailable.');
        }

        final trip = jsonDecode(response.body);

        if (trip is! Map<String, dynamic> ||
            trip['tripPlanId'] != tripId ||
            trip['userId'] != userId) {
          throw StateError('Invalid trip.');
        }

        latestPlan = trip;
      } catch (_) {
        if (sessionInvalid) rethrow;

        // Invalid expiry information show nahi karni.
        latestPlan = null;
      }

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Request aur booking aik saath update karo.
      setState(() {
        request = data;

        booking = found;

        plan = latestPlan;

        error = null;

        if (status == 'Pending') {
          observedPending = true;
        }
      });
    } catch (_) {
      if (sessionInvalid) {
        clearSessionData();
      } else if (validResponse(currentGeneration)) {
        setState(() {
          // Failed response par purani booking use nahi karni.
          booking = null;

          plan = null;

          error =
              'Unable to check latest response. '
              'Checking again automatically.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }

    // Valid active booking confirm hone ke baad journey kholo.
    if (validResponse(currentGeneration) && canAutomaticallyOpenJourney) {
      await openJourney();
    }
  }

  // =====================================
  // WITHDRAW REQUEST
  // =====================================

  Future<void> withdraw() async {
    if (!visible ||
        loading ||
        acting ||
        error != null ||
        status != 'Pending' ||
        request?['canCancel'] != true) {
      return;
    }

    setState(() {
      acting = true;
    });

    try {
      final confirm = await showDialog<bool>(
        context: context,

        builder: (c) => AlertDialog(
          title: const Text('Withdraw request?'),

          content: const Text(
            'Your pending request will be withdrawn. '
            'Your trip plan will remain saved.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(c, false);
              },

              child: const Text('Keep waiting'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(c, true);
              },

              child: const Text('Withdraw'),
            ),
          ],
        ),
      );

      if (confirm != true || !visible) return;

      await verifySession();

      if (!visible) return;

      // Dialog open hone ke dauran request accept ho sakti hai.
      // Withdrawal se pehle latest backend status check karo.
      final latest = await requests.getRequestById(widget.requestId);

      await verifySession();

      if (!visible) return;

      if (latest['requestId'] != widget.requestId ||
          latest['riderUserId'] != request?['riderUserId'] ||
          latest['rideShareId'] != request?['rideShareId'] ||
          latest['tripPlanId'] != request?['tripPlanId'] ||
          !JourneyState.outgoingRequest(latest) ||
          latest['requestStatus'] != 'Pending' ||
          latest['canCancel'] != true) {
        return;
      }

      await activity.cancelRequest(widget.requestId);

      await verifySession();
    } catch (_) {
      if (sessionInvalid) {
        clearSessionData();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Withdrawal could not be confirmed. '
              'Checking latest response.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          acting = false;
        });

        await refresh();
      }
    }
  }

  // =====================================
  // OPEN RIDER JOURNEY
  // =====================================

  Future<void> openJourney() async {
    if (!visible || !hasJourney || loading || acting || error != null) {
      return;
    }

    final selectedBooking = booking!;

    setState(() {
      acting = true;
    });

    try {
      await verifySession();

      if (!mounted || !visible || !hasJourney) return;

      // Journey dobara automatically open nahi karni.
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
          acting = false;
        });

        await refresh();
      }
    }
  }

  // =====================================
  // VIEW OTHER RIDES
  // =====================================

  bool get canSearch =>
      !sessionInvalid &&
      JourneyState.canSearch(plan) &&
      ['Rejected', 'Expired', 'Cancelled'].contains(status);

  Future<void> otherRides() async {
    if (!visible || !canSearch || loading || acting || error != null) {
      return;
    }

    setState(() {
      acting = true;
    });

    try {
      await verifySession();

      if (!mounted || !visible || !canSearch || error != null) return;

      // Matching screen se aaye thay toh wapas wahin jao.
      if (widget.fromMatching) {
        Navigator.pop(context);

        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RiderFindingRideScreen(
            initialPlan: plan!,
            expectedSessionId: loadedSessionId,
          ),
        ),
      );
    } catch (_) {
      if (sessionInvalid) {
        clearSessionData();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to reopen your trip.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          acting = false;
        });

        await refresh();
      }
    }
  }

  // =====================================
  // DYNAMIC SCREEN HEADING
  // =====================================

  String get heading {
    if (sessionInvalid) {
      return 'Session unavailable';
    }

    if (error != null) {
      return 'Checking latest response';
    }

    if (status == 'Pending') {
      return 'Waiting for response';
    }

    if (status == 'Rejected') {
      return "Your request wasn't accepted";
    }

    if (status == 'Expired') {
      return 'Your request expired';
    }

    if (status == 'Cancelled') {
      return 'Request withdrawn';
    }

    if (status == 'Accepted') {
      if (hasJourney) {
        return booking?['bookingStatus'] == 'Completed'
            ? 'Your ride is completed'
            : 'Your ride is confirmed!';
      }

      if (booking?['bookingStatus'] == 'Cancelled') {
        return 'Booking cancelled';
      }

      if (booking?['bookingStatus'] == 'NoShow') {
        return 'Passenger marked as no show';
      }

      if (booking != null) {
        return 'Booking status: ${booking!['bookingStatus']}';
      }

      return 'Request accepted';
    }

    return status.isEmpty ? 'Checking request' : 'Request status: $status';
  }

  // =====================================
  // DYNAMIC SUBTITLE
  // =====================================

  String get subtitle {
    if (sessionInvalid) {
      return 'Return to your trips and reopen this request.';
    }

    if (error != null) {
      return 'The latest request status is being checked.';
    }

    if (status == 'Pending') {
      return 'Your request has been sent to the driver.';
    }

    if (status == 'Accepted') {
      if (hasJourney) {
        return 'Your booking is available in My Trips.';
      }

      if (booking != null) {
        return 'This booking cannot be opened '
            'as an active journey.';
      }

      return 'Checking the latest booking details.';
    }

    if (status == 'Expired') {
      return 'This request is no longer available for acceptance.';
    }

    if (status == 'Rejected') {
      return 'You can look for another compatible ride '
          'if your trip is active.';
    }

    if (status == 'Cancelled') {
      return 'Your saved trip plan remains available in My Trips.';
    }

    return 'We will check the latest response.';
  }

  // =====================================
  // REUSABLE CARD
  // =====================================

  Widget card(List<Widget> children) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: children,
      ),
    );
  }

  // =====================================
  // LOCATION ROW
  // =====================================

  Widget line(IconData icon, Color color, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Icon(icon, color: color, size: 18),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(label, style: const TextStyle(color: muted, fontSize: 12)),

              const SizedBox(height: 4),

              Text(
                value,

                style: const TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================
  // DETAIL ROW
  // =====================================

  Widget detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        children: [
          Expanded(
            child: Text(
              label,

              style: const TextStyle(color: muted, fontSize: 13),
            ),
          ),

          Flexible(
            child: Text(
              value,

              textAlign: TextAlign.end,

              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // REQUEST PROGRESS STEP
  // =====================================

  Widget step(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),

      child: Row(
        children: [
          Icon(icon, color: color, size: 19),

          const SizedBox(width: 12),

          Expanded(
            child: Text(label, style: TextStyle(color: color, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  // =====================================
  // FORMAT CONTRIBUTION
  // =====================================

  String money(
    Map<String, dynamic>? data,
    String field, {
    String fallback = 'Unavailable',
  }) {
    final value = data?[field];

    // Missing ya invalid amount ko zero assume nahi karna.
    // Integer aur double dono ke liye num use kiya hai.
    if (data?['currency'] != 'PKR' ||
        value is! num ||
        !value.isFinite ||
        value < 0) {
      return fallback;
    }

    return 'Rs. ${value.toStringAsFixed(2)}';
  }

  // Booking confirm hone ke baad booking response use karo.
  String get amount => money(booking ?? request, 'estimatedAmount');

  // =====================================
  // REQUEST AND BOOKING FINANCIAL CARD
  // =====================================

  Widget buildFinancialCard() {
    // Pending request ke liye request data.
    // Confirmed booking ke liye booking data.
    final data = booking ?? request;

    final hasBooking = status == 'Accepted' && booking != null;

    // Closed request ya booking ko active payable amount
    // ke tor par represent nahi karna.
    final closed =
        ['Rejected', 'Expired', 'Cancelled'].contains(status) ||
        ['Cancelled', 'NoShow'].contains(booking?['bookingStatus']);

    // Final contribution sirf actual finalization ke baad.
    final finalized =
        hasBooking &&
        booking?['bookingStatus'] == 'Completed' &&
        booking?['calculationStatus'] == 'Finalized';

    final droppedOff = hasBooking && booking?['bookingStatus'] == 'Completed';

    // Current journey state ke mutabiq main heading.
    final title = closed
        ? 'Original estimate'
        : finalized
        ? 'Final contribution'
        : hasBooking
        ? 'Current contribution'
        : 'Estimated contribution';

    // Flutter khud amount calculate nahi karega.
    final mainAmount = closed
        ? amount
        : finalized
        ? money(booking, 'finalAmount', fallback: 'Pending')
        : hasBooking
        ? money(booking, 'currentAmount', fallback: 'Pending')
        : amount;

    return card([
      const Row(
        children: [
          Icon(Icons.account_balance_wallet_outlined, color: accent, size: 23),

          SizedBox(width: 10),

          Expanded(
            child: Text(
              'Your contribution',

              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 14),

      // =====================================
      // MAIN CONTRIBUTION
      // =====================================
      Container(
        width: double.infinity,

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: finalized && !closed ? const Color(0xFFE4F3E8) : soft,

          borderRadius: BorderRadius.circular(12),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(title, style: const TextStyle(color: muted, fontSize: 12)),

            const SizedBox(height: 5),

            Text(
              mainAmount,

              style: TextStyle(
                color: finalized && !closed ? green : accent,

                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),

            if (closed)
              const Text(
                'Historical quote, not an amount due.',

                style: TextStyle(color: muted, fontSize: 12),
              ),
          ],
        ),
      ),

      const SizedBox(height: 8),

      // =====================================
      // ORIGINAL ESTIMATE
      // =====================================
      if (hasBooking && !closed) detail('Original estimate', amount),

      // =====================================
      // MAXIMUM ACCEPTED AMOUNT
      // =====================================
      detail('Maximum accepted amount', money(data, 'maximumAcceptedAmount')),

      // =====================================
      // LOCKED CONTRIBUTION
      // =====================================
      if (hasBooking)
        detail('Locked contribution', money(booking, 'lockedAmount')),

      // Passenger drop-off ka matlab yeh nahi
      // ke final fare calculate ho chuki hai.
      if (droppedOff && !finalized && !closed)
        detail('Final contribution', 'Pending finalization'),

      // Request accepted hai lekin actual booking
      // abhi retrieve nahi hui.
      if (status == 'Accepted' && !hasBooking)
        const Padding(
          padding: EdgeInsets.only(top: 8),

          child: Text(
            'Checking confirmed booking and locked contribution.',

            style: TextStyle(color: muted, fontSize: 12),
          ),
        ),

      // =====================================
      // PRICE PROTECTION
      // =====================================
      if (!closed) ...[
        const Divider(height: 24, color: border),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Icon(Icons.verified_user_outlined, color: green, size: 20),

            const SizedBox(width: 9),

            Expanded(
              child: Text(
                hasBooking
                    ? 'Your payable contribution cannot '
                          'exceed the lower of your locked '
                          'fare and accepted maximum.'
                    : 'Your booking contribution cannot '
                          'exceed your accepted maximum.',

                style: const TextStyle(color: green, fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'Contributions are amounts payable, '
          'not confirmed payments.',

          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    ]);
  }

  // =====================================
  // MAIN BUILD
  // =====================================

  @override
  Widget build(BuildContext context) {
    final confirmed = hasJourney;

    final pending = status == 'Pending';

    final primaryColor = confirmed ? green : accent;

    final busy = acting || loading;

    return PopScope(
      canPop: !acting,

      child: Scaffold(
        backgroundColor: page,

        body: SafeArea(
          child: Column(
            children: [
              // =====================================
              // HEADER
              // =====================================

              Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),

                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(18),
                ),

                child: Row(
                  children: [
                    IconButton(
                      onPressed: acting
                          ? null
                          : () => Navigator.maybePop(context),

                      icon: const Icon(Icons.arrow_back, color: ink),
                    ),

                    const Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: 'Hum',

                          style: TextStyle(
                            color: ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),

                          children: [
                            TextSpan(
                              text: 'Rah',

                              style: TextStyle(color: accent),
                            ),
                          ],
                        ),

                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Manual refresh button ki zaroorat nahi.
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Sirf initial loading indicator.
              if (loading && request == null)
                const LinearProgressIndicator(color: accent, minHeight: 2),

              // =====================================
              // SCROLLABLE CONTENT
              // =====================================
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),

                  children: [
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),

                        child: Text(
                          error!,

                          textAlign: TextAlign.center,

                          style: const TextStyle(color: muted),
                        ),
                      ),

                    // =====================================
                    // REQUEST STATUS
                    // =====================================
                    Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,

                          decoration: BoxDecoration(
                            color: confirmed ? const Color(0xFFE4F3E8) : soft,

                            shape: BoxShape.circle,
                          ),

                          child: Icon(
                            confirmed
                                ? Icons.check_circle_outline
                                : pending || status.isEmpty
                                ? Icons.schedule
                                : status == 'Expired'
                                ? Icons.timer_off_outlined
                                : Icons.info_outline,

                            color: primaryColor,

                            size: 34,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          heading,

                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: ink,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          subtitle,

                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: muted,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),

                        // =====================================
                        // EXPIRY PROGRESS BAR
                        // =====================================
                        if (pending && error == null) ...[
                          const SizedBox(height: 18),

                          if (progress != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),

                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 7,
                                color: accent,
                                backgroundColor: border,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              progress == 0
                                  ? 'Checking final response'
                                  : 'Remaining travel window',

                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ] else
                            const Text(
                              'Checking driver response automatically',

                              style: TextStyle(color: muted, fontSize: 12),
                            ),
                        ],
                      ],
                    ),

                    // =====================================
                    // REQUEST DETAILS
                    // =====================================
                    if (request != null) ...[
                      const SizedBox(height: 24),

                      card([
                        const Text(
                          'Request Details',

                          style: TextStyle(
                            color: ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 14),

                        line(
                          Icons.radio_button_unchecked,
                          accent,
                          'Pickup',
                          request!['pickupLocation']?.toString() ??
                              'Unavailable',
                        ),

                        const SizedBox(height: 14),

                        line(
                          Icons.location_on_outlined,
                          ink,
                          'Drop-off',
                          request!['dropoffLocation']?.toString() ??
                              'Unavailable',
                        ),

                        const Divider(height: 24, color: border),

                        detail(
                          'Requested seats',

                          request!['requestedSeats']?.toString() ??
                              'Unavailable',
                        ),

                        if (error != null)
                          const Text(
                            'Last known request details',

                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                      ]),

                      const SizedBox(height: 12),

                      // =====================================
                      // NEW FINANCIAL CARD
                      // =====================================

                      // Connection failure par old financial
                      // amounts ko latest data ke tor par show nahi karna.
                      if (error == null && foreground && !sessionInvalid) ...[
                        buildFinancialCard(),

                        const SizedBox(height: 12),
                      ],

                      // =====================================
                      // REQUEST TIMELINE
                      // =====================================
                      if (error == null)
                        card([
                          step(
                            Icons.check_circle_outline,
                            'Request sent',
                            accent,
                          ),

                          step(
                            pending ? Icons.schedule : Icons.info_outline,

                            pending ? 'Waiting for driver' : 'Driver response',

                            accent,
                          ),

                          step(
                            confirmed
                                ? Icons.check_circle_outline
                                : pending
                                ? Icons.circle_outlined
                                : Icons.info_outline,

                            confirmed
                                ? 'Booking confirmed'
                                : pending
                                ? 'Booking confirmation'
                                : heading,

                            confirmed ? green : muted,
                          ),
                        ]),
                    ],
                  ],
                ),
              ),

              // =====================================
              // FIXED BOTTOM ACTIONS
              // =====================================
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          elevation: 0,

                          minimumSize: const Size(0, 48),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        onPressed: acting
                            ? null
                            : confirmed
                            ? (busy || !foreground || error != null
                                  ? null
                                  : openJourney)
                            : canSearch && error == null
                            ? (busy || !foreground ? null : otherRides)
                            : () => Navigator.maybePop(context),

                        child: Text(
                          confirmed
                              ? (booking?['bookingStatus'] == 'Completed'
                                    ? 'View Journey Summary'
                                    : 'View Journey')
                              : canSearch && error == null
                              ? 'View Other Rides'
                              : 'Back',
                        ),
                      ),
                    ),

                    if (pending && request?['canCancel'] == true)
                      TextButton(
                        onPressed: busy || !foreground || error != null
                            ? null
                            : withdraw,

                        child: const Text(
                          'Withdraw Request',

                          style: TextStyle(color: Color(0xFFB94B39)),
                        ),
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
