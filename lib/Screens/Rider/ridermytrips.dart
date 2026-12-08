import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/booking_details_screen.dart';

import 'package:fyp/models/journey_state.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/rider_activity_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

import 'riderrequeststatus.dart';
import 'riderfindingride.dart';
import 'riderinvitationdetails.dart';
import 'riderjourney.dart';

class RiderMyTripsScreen extends StatefulWidget {
  final int initialTab;

  const RiderMyTripsScreen({super.key, this.initialTab = 0});

  @override
  State<RiderMyTripsScreen> createState() => _RiderMyTripsScreenState();
}

class _RiderMyTripsScreenState extends State<RiderMyTripsScreen>
    with WidgetsBindingObserver {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final activityService = RiderActivityService(protectedApi: protectedApi);

  // ==========================================
  // SCREEN STATE
  // ==========================================

  int selectedTab = 0;
  int? userId;

  bool isLoading = false;
  bool isBusy = false;
  bool hasLoaded = false;
  bool foreground = true;
  bool refreshQueued = false;

  String? errorMessage;

  List<Map<String, dynamic>> records = [];

  final tabs = ['Trip Plans', 'Requests', 'Bookings'];

  // Current session ko verify karna.
  String? loadedSessionId;
  bool sessionInvalid = false;
  bool needsSync = true;

  // Expanded cards ki state locally maintain karna.
  // PageStorage casting issue se bachne ke liye.
  final Set<String> expandedCards = {};

  // ==========================================
  // REALTIME STATE
  // ==========================================

  Timer? refreshTimer;
  Timer? eventTimer;

  VoidCallback? unsubscribeRealtime;

  DateTime? lastRefresh;

  // Purani API response ko ignore karne ke liye.
  int generation = 0;

  // Accepted invitation ki booking retrieve karne ke liye.
  // Journey dobara automatically open nahi karni.
  int? acceptedRequestId;

  // Screen visible aur application foreground mein honi chahiye.
  bool get visible =>
      mounted &&
      foreground &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  // Background loading ke waqt buttons disable nahi honge.
  // Lekin account verification aur fresh sync zaroori hai.
  bool get actionsDisabled =>
      isBusy ||
      !hasLoaded ||
      !foreground ||
      needsSync ||
      sessionInvalid ||
      errorMessage != null;

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    selectedTab = widget.initialTab.clamp(0, 2).toInt();

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      startAutomaticUpdates();
      loadRecords();
    });
  }

  // ==========================================
  // AUTOMATIC UPDATES
  // ==========================================

  void startAutomaticUpdates() {
    if (!foreground || !mounted || sessionInvalid) return;

    refreshTimer?.cancel();

    // Shared SignalR connection subscribe karna.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'RideRequests', 'Lifecycle'},
    );

    // SignalR fail ho to REST polling chalti rahegi.
    refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (visible && !isBusy) {
        loadRecords();
      }
    });
  }

  // Multiple realtime events aik refresh mein combine karo.
  void scheduleRefresh() {
    if (!visible || isBusy) return;
    // Event ko busy GET ke darmiyan khona nahin; sirf aik follow-up read queue karo.
    refreshQueued = true;
    if (eventTimer != null) return;
    eventTimer = Timer(const Duration(milliseconds: 350), () {
      eventTimer = null;
      if (!visible || isBusy || isLoading || !refreshQueued) return;
      refreshQueued = false;
      loadRecords();
    });
  }

  void stopAutomaticUpdates() {
    refreshTimer?.cancel();
    refreshTimer = null;

    eventTimer?.cancel();
    eventTimer = null;

    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;

    refreshQueued = false;
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    final resumed = state == AppLifecycleState.resumed;

    if (foreground == resumed) return;

    foreground = resumed;

    generation++;

    // Background se return par fresh records verify karna.
    setState(() {
      needsSync = true;
    });

    if (foreground && !sessionInvalid) {
      startAutomaticUpdates();
      loadRecords();
    } else {
      stopAutomaticUpdates();
    }
  }

  @override
  void dispose() {
    generation++;

    stopAutomaticUpdates();

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }

  // ==========================================
  // SESSION VALIDATION
  // ==========================================

  Future<void> verifySession() async {
    final currentSessionId = await session.getSessionId();

    // Doosre account ke liye previous records reuse nahi karne.
    if (currentSessionId == null ||
        (loadedSessionId != null && loadedSessionId != currentSessionId)) {
      clearSessionData();

      throw StateError('Session unavailable.');
    }

    loadedSessionId = currentSessionId;
  }

  void clearSessionData() {
    if (!mounted) return;

    generation++;

    stopAutomaticUpdates();

    setState(() {
      sessionInvalid = true;

      userId = null;
      records = [];

      expandedCards.clear();

      acceptedRequestId = null;

      hasLoaded = false;
      needsSync = true;

      errorMessage = 'Session unavailable. Please reopen My Trips.';
    });
  }

  // ==========================================
  // LOAD SELECTED TAB DATA
  // ==========================================

  Future<void> loadRecords() async {
    if (!visible || isBusy) return;

    // Agar API already execute ho rahi hai,
    // to next refresh queue mein rakho.
    if (isLoading) {
      refreshQueued = true;
      return;
    }

    isLoading = true;

    lastRefresh = DateTime.now();

    final currentTab = selectedTab;
    final currentGeneration = generation;

    bool validResponse() {
      return visible &&
          !isBusy &&
          currentTab == selectedTab &&
          currentGeneration == generation;
    }

    try {
      await verifySession();

      if (!validResponse()) return;

      // Current logged-in account ki ID.
      final currentUser = await activityService.getUserId();

      if (!validResponse()) return;

      // Doosre account ka purana data show nahi karna.
      if (userId != null && userId != currentUser) {
        clearSessionData();
        return;
      }

      userId = currentUser;

      List<Map<String, dynamic>> result = [];

      // Sirf selected tab ki API execute karna.
      if (currentTab == 0) {
        final plans = await activityService.getMyTrips();

        result = plans.where((plan) {
          return plan['userId'] == currentUser;
        }).toList();
      } else if (currentTab == 1) {
        result = await activityService.getMyRequests(currentUser);
      } else {
        result = await activityService.getMyBookings(currentUser);
      }

      await verifySession();

      // Tab change ya screen close hone par
      // purani response ignore karna.
      if (!validResponse()) return;

      // Active records pehle, historical records baad mein.
      final orderedRecords = orderRecords(result, currentTab);

      setState(() {
        // Existing records pehle clear nahi karne.
        records = orderedRecords;

        hasLoaded = true;
        needsSync = false;

        errorMessage = null;

        // Invitation screen already journey open kar sakti hai.
        // Yahan actual booking milne par sirf banner remove karo.
        if (currentTab == 2 && acceptedRequestId != null) {
          final found = result.any((item) {
            return item['requestId'] == acceptedRequestId &&
                item['riderUserId'] == currentUser &&
                JourneyState.validId(item['bookingId']) &&
                JourneyState.validId(item['rideShareId']);
          });

          if (found) {
            acceptedRequestId = null;
          }
        }
      });
    } catch (_) {
      if (validResponse()) {
        setState(() {
          // Network problem par existing cards remove nahi karne.
          errorMessage = 'Unable to update records. Reconnecting…';
        });
      }
    } finally {
      isLoading = false;

      if (mounted && refreshQueued && visible && !isBusy) {
        refreshQueued = false;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) loadRecords();
        });
      }
    }
  }

  // ==========================================
  // ACTIVE RECORDS FIRST
  // ==========================================

  List<Map<String, dynamic>> orderRecords(
    List<Map<String, dynamic>> rows,
    int tab,
  ) {
    bool isCurrent(Map<String, dynamic> row) {
      if (tab == 0) {
        return JourneyState.canSearch(row);
      }

      if (tab == 1) {
        return row['requestStatus'] == 'Pending';
      }

      return JourneyState.activeBookings.contains(row['bookingStatus']);
    }

    // Backend ki original ordering har group mein preserve karo.
    return [...rows.where(isCurrent), ...rows.where((row) => !isCurrent(row))];
  }

  // ==========================================
  // CHANGE TAB
  // ==========================================

  void changeTab(int index) {
    if (isBusy ||
        sessionInvalid ||
        selectedTab == index ||
        index < 0 ||
        index > 2) {
      return;
    }

    generation++;

    setState(() {
      selectedTab = index;

      // Tab change par doosre tab ka data clear karna.
      records = [];

      hasLoaded = false;
      needsSync = true;

      errorMessage = null;

      acceptedRequestId = null;
    });

    loadRecords();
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
  // FORMAT DATE AND TIME
  // ==========================================

  String formatDateTime(dynamic value) {
    final date = JourneyState.utcDate(value)?.toLocal();

    if (date == null) {
      return 'Not available';
    }

    final time = TimeOfDay.fromDateTime(date).format(context);

    return '${date.day}/${date.month}/${date.year}'
        ' • $time';
  }

  // ==========================================
  // FORMAT CONTRIBUTION
  // ==========================================

  bool validAmount(dynamic value) {
    return value is num && value.isFinite && value >= 0;
  }

  String formatAmount(dynamic value) {
    if (!validAmount(value)) {
      return 'Not available';
    }

    return 'Rs. ${(value as num).toStringAsFixed(2)}';
  }

  String textValue(dynamic value) {
    final text = value?.toString().trim() ?? '';

    return text.isEmpty ? 'Unavailable' : text;
  }

  // ==========================================
  // ACTIVE TRIP VALIDATION
  // ==========================================

  bool isActiveTrip(Map<String, dynamic> trip) {
    return JourneyState.canSearch(trip);
  }

  // ==========================================
  // BUSY STATE
  // ==========================================

  void beginAction() {
    generation++;

    setState(() {
      isBusy = true;
    });
  }

  Future<void> finishAction() async {
    if (!mounted) return;

    setState(() {
      isBusy = false;
      needsSync = true;
    });

    // Operation complete hone ke baad latest records load karo.
    await loadRecords();
  }

  // ==========================================
  // CONFIRMATION DIALOG
  // ==========================================

  Future<bool> confirmAction({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Go Back'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Confirm', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  // ==========================================
  // EXECUTE CONFIRMED ACTION
  // ==========================================

  Future<void> performAction({
    required String title,
    required String message,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    if (actionsDisabled || !visible) return;

    beginAction();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!visible || generation != currentGeneration) return;

      final confirmed = await confirmAction(title: title, message: message);

      if (!mounted || !confirmed || !foreground) return;

      // Dialog ke dauran account change ho sakta hai.
      await verifySession();

      if (!visible || generation != currentGeneration) return;

      // Actual backend operation execute karo.
      // Backend permission aur status validation final authority hai.
      await action();

      await verifySession();

      if (!mounted || sessionInvalid) return;

      showMessage(successMessage);
    } on StateError catch (e) {
      if (!sessionInvalid) {
        showMessage(e.message.toString());
      }
    } catch (_) {
      if (!sessionInvalid) {
        showMessage(
          'Action could not be confirmed. '
          'Checking latest records.',
        );
      }
    } finally {
      await finishAction();
    }
  }

  // ==========================================
  // CANCEL TRIP PLAN
  // ==========================================

  Future<void> cancelTrip(int tripPlanId) async {
    await performAction(
      title: 'Cancel Trip',
      message: 'Are you sure you want to cancel this trip plan?',
      action: () {
        return activityService.cancelTrip(tripPlanId);
      },
      successMessage: 'Trip cancelled successfully.',
    );
  }

  // ==========================================
  // WITHDRAW REQUEST
  // ==========================================

  Future<void> withdrawRequest(int requestId) async {
    await performAction(
      title: 'Withdraw Request',
      message: 'Your pending request will be withdrawn.',
      action: () {
        return activityService.cancelRequest(requestId);
      },
      successMessage: 'Request withdrawn.',
    );
  }

  // ==========================================
  // REJECT INVITATION
  // ==========================================

  Future<void> rejectInvitation(int requestId) async {
    await performAction(
      title: 'Reject Invitation',
      message: 'Are you sure you want to reject this invitation?',
      action: () {
        return activityService.rejectInvitation(requestId);
      },
      successMessage: 'Invitation rejected.',
    );
  }

  // ==========================================
  // CANCEL BOOKING
  // ==========================================

  Future<void> cancelBooking(int bookingId) async {
    await performAction(
      title: 'Cancel Booking',
      message:
          'Your confirmed seats will be released '
          'if cancellation is permitted.',
      action: () {
        return activityService.cancelBooking(bookingId);
      },
      successMessage: 'Booking cancelled.',
    );
  }

  // ==========================================
  // OPEN REQUEST STATUS
  // ==========================================

  Future<void> openRequestStatus(int requestId) async {
    if (actionsDisabled || !visible || !JourneyState.validId(requestId)) {
      return;
    }

    beginAction();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!mounted || !visible || currentGeneration != generation) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RiderRequestStatusScreen(
            requestId: requestId,
            expectedSessionId: loadedSessionId,
          ),
        ),
      );
    } catch (_) {
      if (!sessionInvalid) {
        showMessage('Unable to open request status.');
      }
    } finally {
      await finishAction();
    }
  }

  // ==========================================
  // PREPARE CONFIRMED BOOKING
  // ==========================================

  void prepareConfirmedBooking(int requestId) {
    if (!mounted || sessionInvalid) return;

    generation++;

    setState(() {
      selectedTab = 2;

      records = [];

      hasLoaded = false;
      needsSync = true;

      errorMessage = null;

      // Accepted invitation ki booking retrieve karni hai.
      // Journey screen ko dobara automatically push nahi karna.
      acceptedRequestId = requestId;
    });
  }

  // ==========================================
  // REVIEW DRIVER INVITATION
  // ==========================================

  Future<void> openInvitation(int requestId) async {
    if (actionsDisabled || !visible || !JourneyState.validId(requestId)) {
      return;
    }

    beginAction();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!mounted || !visible || currentGeneration != generation) return;

      final accepted = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => RiderInvitationDetailsScreen(requestId: requestId),
        ),
      );

      if (!mounted) return;

      await verifySession();

      if (!mounted || sessionInvalid) return;

      if (accepted == true) {
        // Existing true return contract preserve karo.
        // Sirf Bookings tab open hogi.
        prepareConfirmedBooking(requestId);
      }
    } catch (_) {
      if (!sessionInvalid) {
        showMessage('Unable to open invitation.');
      }
    } finally {
      await finishAction();
    }
  }

  // Read-only booking detail ko existing journey action se alag rakho.
  Future<void> openBookingDetails(int bookingId) async {
    if (actionsDisabled ||
        !visible ||
        !JourneyState.validId(bookingId) ||
        loadedSessionId == null) {
      return;
    }

    final expectedSessionId = loadedSessionId!;
    beginAction();
    final currentGeneration = generation;
    try {
      await verifySession();
      if (!mounted ||
          !visible ||
          currentGeneration != generation ||
          loadedSessionId != expectedSessionId) {
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingDetailsScreen(
            bookingId: bookingId,
            expectedSessionId: expectedSessionId,
          ),
        ),
      );
      if (!mounted) return;
      await verifySession();
    } catch (_) {
      if (mounted && !sessionInvalid) {
        showMessage('Unable to open booking details.');
      }
    } finally {
      await finishAction();
    }
  }

  // ==========================================
  // OPEN RIDER JOURNEY
  // ==========================================

  Future<void> openJourney(int rideId, int bookingId) async {
    if (actionsDisabled ||
        !visible ||
        !JourneyState.validId(rideId) ||
        !JourneyState.validId(bookingId)) {
      return;
    }

    acceptedRequestId = null;

    beginAction();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!mounted || !visible || currentGeneration != generation) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              RiderJourneyScreen(rideId: rideId, bookingId: bookingId),
        ),
      );
    } catch (_) {
      if (!sessionInvalid) {
        showMessage('Unable to open journey.');
      }
    } finally {
      await finishAction();
    }
  }

  // ==========================================
  // RESTORE EXISTING TRIP
  // ==========================================

  Future<void> findMatchingRides(Map<String, dynamic> trip) async {
    if (actionsDisabled || !visible) return;

    final tripId = trip['tripPlanId'];

    if (tripId is! int || tripId <= 0) return;

    beginAction();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!mounted || !visible || currentGeneration != generation) return;

      final currentUser = await activityService.getUserId();

      if (currentUser != userId) {
        clearSessionData();
        return;
      }

      final plans = await activityService.getMyTrips();

      // Selected trip aur current user verify karna.
      final found = plans.where((plan) {
        return plan['tripPlanId'] == tripId && plan['userId'] == currentUser;
      }).toList();

      if (found.length != 1) {
        throw StateError('Trip details unavailable.');
      }

      final latest = found.single;

      final requests = await activityService.getMyRequests(currentUser);

      final bookings = await activityService.getMyBookings(currentUser);

      await verifySession();

      if (!mounted || !visible || currentGeneration != generation) return;

      final tripBookings = JourneyState.tripBookings(
        bookings,
        tripId,
        currentUser,
      );

      final active = tripBookings.where((booking) {
        return JourneyState.activeBookings.contains(booking['bookingStatus']);
      }).toList();

      final pending = JourneyState.pendingRequests(
        requests,
        tripId,
        currentUser,
      );

      // Priority 1: Existing confirmed booking.
      if (active.length == 1) {
        final booking = active.single;

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RiderJourneyScreen(
              rideId: booking['rideShareId'] as int,
              bookingId: booking['bookingId'] as int,
            ),
          ),
        );
      }
      // Multiple bookings hon to user khud select karega.
      else if (active.length > 1) {
        setState(() {
          selectedTab = 2;
          records = [];
          hasLoaded = false;
        });
      }
      // Priority 2: Existing outgoing request.
      else if (pending.length == 1 &&
          JourneyState.outgoingRequest(pending.single)) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RiderRequestStatusScreen(
              requestId: pending.single['requestId'] as int,
              expectedSessionId: loadedSessionId,
            ),
          ),
        );
      }
      // Priority 3: Existing driver invitation.
      else if (pending.length == 1 &&
          JourneyState.reviewableInvitation(pending.single)) {
        final requestId = pending.single['requestId'] as int;

        final accepted = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => RiderInvitationDetailsScreen(requestId: requestId),
          ),
        );

        if (!mounted) return;

        await verifySession();

        if (mounted && !sessionInvalid && accepted == true) {
          prepareConfirmedBooking(requestId);
        }
      }
      // Multiple pending requests hon to Requests tab.
      else if (pending.isNotEmpty) {
        setState(() {
          selectedTab = 1;
          records = [];
          hasLoaded = false;
        });
      }
      // Request accepted hai lekin booking read abhi pending hai.
      else if (requests.any((request) {
        return request['tripPlanId'] == tripId &&
            request['riderUserId'] == currentUser &&
            request['requestStatus'] == 'Accepted' &&
            !bookings.any((booking) {
              return booking['requestId'] == request['requestId'] &&
                  booking['riderUserId'] == currentUser &&
                  booking['tripPlanId'] == tripId;
            });
      })) {
        setState(() {
          selectedTab = 1;
          records = [];
          hasLoaded = false;
        });
      }
      // Existing historical booking available hai.
      else if (!JourneyState.canSearch(latest) && tripBookings.isNotEmpty) {
        setState(() {
          selectedTab = 2;
          records = [];
          hasLoaded = false;
        });
      }
      // Priority 4: Existing trip ki matching screen.
      else {
        final tab = await Navigator.push<int>(
          context,
          MaterialPageRoute(
            builder: (_) => RiderFindingRideScreen(
              initialPlan: latest,
              fromMyTrips: true,
              expectedSessionId: loadedSessionId,
            ),
          ),
        );

        if (!mounted) return;

        await verifySession();

        if (mounted && !sessionInvalid && tab != null && tab >= 0 && tab <= 2) {
          setState(() {
            selectedTab = tab;
            records = [];
            hasLoaded = false;
          });
        }
      }
    } catch (_) {
      if (!sessionInvalid) {
        showMessage(
          'Unable to check latest trip state. '
          'Please try again.',
        );
      }
    } finally {
      await finishAction();
    }
  }

  // ==========================================
  // STATUS COLOR
  // ==========================================

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'accepted':
      case 'confirmed':
      case 'completed':
        return Colors.green;

      case 'pending':
      case 'arrived':
      case 'pickedup':
      case 'inprogress':
        return AppColors.orange;

      case 'cancelled':
      case 'rejected':
      case 'noshow':
        return Colors.red;

      default:
        return AppColors.grey;
    }
  }

  // ==========================================
  // READABLE STATUS
  // ==========================================

  String statusText(String status) {
    switch (status) {
      case 'PickedUp':
        return 'Onboard';

      case 'InProgress':
        return 'In Progress';

      case 'NoShow':
        return 'No Show';

      case 'Rejected':
        return 'Declined';

      default:
        return status;
    }
  }

  // ==========================================
  // STATUS BADGE
  // ==========================================

  Widget buildStatus(String status) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusText(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ==========================================
  // TAB BUTTON
  // ==========================================

  Widget buildTab(int index) {
    final selected = selectedTab == index;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: isBusy || sessionInvalid
            ? null
            : () {
                changeTab(index);
              },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.orange : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.orange : AppColors.border,
            ),
          ),
          child: Text(
            tabs[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTabs() {
    return Row(
      children: [
        buildTab(0),
        const SizedBox(width: 8),
        buildTab(1),
        const SizedBox(width: 8),
        buildTab(2),
      ],
    );
  }

  // ==========================================
  // REUSABLE CARD
  // ==========================================

  Widget buildCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // ==========================================
  // CARD HEADER
  // ==========================================

  Widget buildCardHeader(String title, String status) {
    return Row(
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
        const SizedBox(width: 8),
        buildStatus(status),
      ],
    );
  }

  // ==========================================
  // LOCATION ROW
  // ==========================================

  Widget locationRow(IconData icon, Color color, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 24, child: Icon(icon, color: color, size: 18)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    );
  }

  Widget buildLocations(String pickup, String destination) {
    return Column(
      children: [
        locationRow(Icons.radio_button_unchecked, Colors.green, pickup),
        const SizedBox(height: 12),
        locationRow(Icons.location_on_outlined, AppColors.orange, destination),
      ],
    );
  }

  // ==========================================
  // DETAIL ROW
  // ==========================================

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.grey),
            ),
          ),
          const SizedBox(width: 12),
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
  // EXPANDABLE DETAILS
  // ==========================================

  Widget buildMoreDetails(String key, List<Widget> children) {
    final expanded = expandedCards.contains(key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 20),

        InkWell(
          onTap: isBusy
              ? null
              : () {
                  setState(() {
                    if (expanded) {
                      expandedCards.remove(key);
                    } else {
                      expandedCards.add(key);
                    }
                  });
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    expanded ? 'Hide Details' : 'More Details',
                    style: const TextStyle(
                      color: AppColors.orange,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppColors.grey,
                ),
              ],
            ),
          ),
        ),

        // Details sirf expand karne par show hongi.
        if (expanded) ...children,
      ],
    );
  }

  // ==========================================
  // PRIMARY BUTTON
  // ==========================================

  Widget primaryButton(String title, VoidCallback action) {
    return AppButton(
      title: title,
      height: 48,
      borderRadius: 10,
      onPressed: actionsDisabled ? null : action,
    );
  }

  // ==========================================
  // CANCEL BUTTON
  // ==========================================

  Widget buildCancelButton({
    required String title,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: TextButton(
        onPressed: actionsDisabled ? null : onPressed,
        child: Text(
          title,
          style: TextStyle(
            color: actionsDisabled ? AppColors.grey : Colors.red,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TRIP PLAN CARD
  // ==========================================

  Widget buildTripCard(Map<String, dynamic> trip) {
    final id = trip['tripPlanId'];
    final active = isActiveTrip(trip);
    final status = trip['planStatus']?.toString() ?? 'Unknown';

    return buildCard([
      buildCardHeader('${trip['tripMode']} Trip', status),

      const SizedBox(height: 16),

      buildLocations(textValue(trip['origin']), textValue(trip['destination'])),

      const Divider(height: 24),

      detailRow('Required seats', textValue(trip['requiredSeats'])),

      detailRow(
        'Travel window ends',
        formatDateTime(JourneyState.searchEnd(trip)),
      ),

      // Existing detailed information remove nahi ki.
      // Compact card ke andar expandable section mein rakhi hai.
      buildMoreDetails('trip-$id', [
        detailRow('Luggage bags', textValue(trip['luggageBags'])),

        detailRow(
          'Earliest departure',
          formatDateTime(trip['departureWindowStart']),
        ),

        detailRow(
          'Latest departure',
          formatDateTime(trip['departureWindowEnd']),
        ),

        detailRow('Expires at', formatDateTime(trip['expiresAt'])),

        if (trip['riderLocationFlexibilityMeters'] != null)
          detailRow(
            'Location flexibility',
            '${trip['riderLocationFlexibilityMeters']} m',
          ),
      ]),

      if (id is int && id > 0) ...[
        const SizedBox(height: 12),

        primaryButton(active ? 'View Trip Status' : 'View Details', () {
          findMatchingRides(trip);
        }),

        if (active)
          buildCancelButton(
            title: 'Cancel Trip',
            onPressed: () {
              cancelTrip(id);
            },
          ),
      ],

      if (!active && status == 'Active')
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'This trip is no longer available for matching.',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ),
    ]);
  }

  // ==========================================
  // RIDE REQUEST CARD
  // ==========================================

  Widget buildRequestCard(Map<String, dynamic> request) {
    final id = request['requestId'];

    final outgoing = request['direction'] == 'Outgoing';

    final invitation = request['requestType'] == 'DriverInvitation';

    final status = request['requestStatus']?.toString() ?? 'Unknown';

    return buildCard([
      buildCardHeader(
        invitation ? 'Driver Invitation' : 'Ride Request',
        status,
      ),

      const SizedBox(height: 14),

      buildLocations(
        textValue(request['pickupLocation']),
        textValue(request['dropoffLocation']),
      ),

      const Divider(height: 24),

      detailRow('Requested seats', textValue(request['requestedSeats'])),

      detailRow(
        'Estimated contribution',
        formatAmount(request['estimatedAmount']),
      ),

      buildMoreDetails('request-$id', [
        detailRow('Direction', outgoing ? 'Sent' : 'Received'),

        detailRow('Requested at', formatDateTime(request['requestedAt'])),

        detailRow(
          'Maximum accepted amount',
          formatAmount(request['maximumAcceptedAmount']),
        ),
      ]),

      if (status == 'Pending' && outgoing)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Waiting for driver approval.',
            style: TextStyle(color: AppColors.orange, fontSize: 12),
          ),
        ),

      // Outgoing request ki actual response screen.
      if (outgoing && !invitation && id is int && id > 0) ...[
        const SizedBox(height: 12),

        primaryButton(
          status == 'Accepted' ? 'View Confirmed Ride' : 'View Response',
          () {
            openRequestStatus(id);
          },
        ),
      ],

      // Backend permission ke according withdraw allow karo.
      if (outgoing && request['canCancel'] == true && id is int && id > 0)
        buildCancelButton(
          title: 'Withdraw Request',
          onPressed: () {
            withdrawRequest(id);
          },
        ),

      // Driver invitation review aur acceptance.
      if (invitation &&
          !outgoing &&
          status == 'Pending' &&
          request['canAccept'] == true &&
          id is int &&
          id > 0) ...[
        const SizedBox(height: 12),

        primaryButton('Review & Accept Invitation', () {
          openInvitation(id);
        }),
      ],

      // Backend permission ke according rejection.
      if (invitation &&
          !outgoing &&
          request['canReject'] == true &&
          id is int &&
          id > 0)
        buildCancelButton(
          title: 'Reject Invitation',
          onPressed: () {
            rejectInvitation(id);
          },
        ),

      // Accepted invitation ki specific booking verify karne
      // ke liye existing invitation details screen use karo.
      if (status == 'Accepted' &&
          invitation &&
          !outgoing &&
          id is int &&
          id > 0) ...[
        const SizedBox(height: 12),

        primaryButton('View Booking', () {
          openInvitation(id);
        }),
      ],
    ]);
  }

  // ==========================================
  // BOOKING CARD
  // ==========================================

  Widget buildBookingCard(Map<String, dynamic> booking) {
    final id = booking['bookingId'];
    final rideId = booking['rideShareId'];

    final status = booking['bookingStatus']?.toString() ?? 'Unknown';

    final completed = status == 'Completed';

    final rawSeats = booking['seatNumbers'];

    final seatNumbers = rawSeats is List
        ? rawSeats.whereType<int>().where((seat) => seat > 0).toSet().toList()
        : <int>[];

    seatNumbers.sort();

    final seats = seatNumbers.map((seat) => 'Seat $seat').join(', ');

    final finalAmount = booking['finalAmount'];
    final currentAmount = booking['currentAmount'];

    // Current contribution ko final contribution assume nahi karna.
    final contributionLabel = completed
        ? 'Final contribution'
        : validAmount(currentAmount)
        ? 'Current contribution'
        : 'Locked contribution';

    final contribution = completed
        ? validAmount(finalAmount)
              ? formatAmount(finalAmount)
              : 'Pending'
        : validAmount(currentAmount)
        ? formatAmount(currentAmount)
        : formatAmount(booking['lockedAmount']);

    return buildCard([
      buildCardHeader(completed ? 'Completed Journey' : 'Your Booking', status),

      const SizedBox(height: 14),

      buildLocations(
        textValue(booking['pickupLocation']),
        textValue(booking['dropoffLocation']),
      ),

      const Divider(height: 24),

      detailRow(
        'Current seats',
        seats.isEmpty ? 'No current allocation' : seats,
      ),

      if (status == 'Confirmed')
        detailRow(
          'Scheduled pickup',
          formatDateTime(booking['scheduledPickupAt']),
        ),

      const SizedBox(height: 8),

      // Important contribution ko prominently display karna.
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contributionLabel,
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),

            const SizedBox(height: 4),

            Text(
              contribution,
              style: TextStyle(
                color: completed && validAmount(finalAmount)
                    ? Colors.green
                    : AppColors.orange,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (completed && !validAmount(finalAmount))
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Waiting for final calculation.',
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ),
          ],
        ),
      ),

      buildMoreDetails('booking-$id', [
        detailRow('Confirmed at', formatDateTime(booking['confirmedAt'])),

        if (status != 'Confirmed')
          detailRow(
            'Scheduled pickup',
            formatDateTime(booking['scheduledPickupAt']),
          ),

        if (contributionLabel != 'Locked contribution')
          detailRow(
            'Locked contribution',
            formatAmount(booking['lockedAmount']),
          ),

        if (completed && validAmount(currentAmount))
          detailRow('Previous contribution', formatAmount(currentAmount)),

        if (!completed && validAmount(finalAmount))
          detailRow('Final contribution', formatAmount(finalAmount)),
      ]),

      if (id is int && id > 0) ...[
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: actionsDisabled ? null : () => openBookingDetails(id),
            child: const Text('View Booking Details'),
          ),
        ),
      ],

      // Sirf valid active ya completed booking open karo.
      if (id is int && rideId is int && JourneyState.riderCanOpen(booking)) ...[
        const SizedBox(height: 12),

        primaryButton(completed ? 'View Journey Summary' : 'View Journey', () {
          openJourney(rideId, id);
        }),
      ],

      if (booking['canCancel'] == true && id is int && id > 0)
        buildCancelButton(
          title: 'Cancel Booking',
          onPressed: () {
            cancelBooking(id);
          },
        ),
    ]);
  }

  // ==========================================
  // SELECT RECORD CARD
  // ==========================================

  Widget buildRecord(Map<String, dynamic> record) {
    if (selectedTab == 0) {
      return buildTripCard(record);
    }

    if (selectedTab == 1) {
      return buildRequestCard(record);
    }

    return buildBookingCard(record);
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget buildEmptyState() {
    final messages = [
      'No trip plans found.',
      'No ride requests found.',
      'No bookings found.',
    ];

    final icons = [
      Icons.route_outlined,
      Icons.inbox_outlined,
      Icons.event_seat_outlined,
    ];

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icons[selectedTab], size: 58, color: AppColors.grey),

          const SizedBox(height: 16),

          Text(
            messages[selectedTab],
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 8),

          const Text(
            'New records will appear automatically.',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CONNECTION ERROR
  // ==========================================

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: AppColors.grey),

            const SizedBox(height: 16),

            Text(
              errorMessage ?? 'Unable to connect.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: sessionInvalid
                  ? () {
                      Navigator.maybePop(context);
                    }
                  : () {
                      loadRecords();
                    },

              child: Text(sessionInvalid ? 'Go Back' : 'Retry connection'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // RECORD LIST
  // ==========================================

  Widget buildContent() {
    if (sessionInvalid) {
      return buildErrorState();
    }

    // Initial load ya fresh session synchronization.
    if ((!hasLoaded || needsSync) && errorMessage == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }

    if (errorMessage != null && (records.isEmpty || needsSync)) {
      return buildErrorState();
    }

    if (records.isEmpty) {
      return buildEmptyState();
    }

    return AbsorbPointer(
      absorbing: isBusy,
      child: ListView.builder(
        // Har tab ki separate scroll position maintain karo.
        key: PageStorageKey<String>('my-trips-$selectedTab'),

        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),

        itemCount: records.length,

        itemBuilder: (context, index) {
          return buildRecord(records[index]);
        },
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isBusy,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,
          elevation: 0,
          automaticallyImplyLeading: !isBusy,

          title: const Text(
            'My Trips',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),

          // Manual refresh button ki zaroorat nahi.
          actions: const [],
        ),

        body: SafeArea(
          child: Column(
            children: [
              // ==========================================
              // TAB BAR
              // ==========================================

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: buildTabs(),
              ),

              // Fixed loader slot taake cards jump na karein.
              SizedBox(
                height: 3,
                child: isBusy
                    ? const LinearProgressIndicator(color: AppColors.orange)
                    : null,
              ),

              // Existing records available hon to
              // connection issue ka compact message show karo.
              if (errorMessage != null &&
                  records.isNotEmpty &&
                  !needsSync &&
                  !sessionInvalid)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEDE3),
                    borderRadius: BorderRadius.circular(10),
                  ),

                  child: const Row(
                    children: [
                      Icon(Icons.wifi_off, color: AppColors.orange, size: 18),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Connection interrupted. '
                          'Reconnecting automatically.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

              // Invitation accepted hai aur booking
              // backend se retrieve ho rahi hai.
              if (acceptedRequestId != null &&
                  !sessionInvalid &&
                  errorMessage == null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE4F3E8),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Colors.green),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Invitation accepted. '
                          'Checking your booking…',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // ==========================================
              // SCROLLABLE RECORDS
              // ==========================================
              Expanded(child: buildContent()),
            ],
          ),
        ),
      ),
    );
  }
}
