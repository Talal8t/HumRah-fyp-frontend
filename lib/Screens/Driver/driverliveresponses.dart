import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driverriderequestdetails.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';
import 'package:fyp/services/ride_request_service.dart';
import 'package:fyp/services/driver_matching_service.dart';
import 'package:fyp/services/driver_invitation_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

import 'package:fyp/widgets/journey_preference_options.dart';

class DriverLiveResponsesScreen extends StatefulWidget {
  final int rideId;
  final int initialTab;

  const DriverLiveResponsesScreen({
    super.key,
    required this.rideId,
    this.initialTab = 0,
  });

  @override
  State<DriverLiveResponsesScreen> createState() =>
      _DriverLiveResponsesScreenState();
}

class _DriverLiveResponsesScreenState extends State<DriverLiveResponsesScreen>
    with WidgetsBindingObserver {
  // HumRah colors
  static const pageColor = Color(0xFFF6F4F0);
  static const border = Color(0xFFDED8D0);
  static const accent = Color(0xFFE86A2A);
  static const tint = Color(0xFFFCEDE3);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const green = Color(0xFF278347);

  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final rideService = DriverRideService(protectedApi: protectedApi);

  late final requestService = RideRequestService(protectedApi: protectedApi);

  late final matchingService = DriverMatchingService(
    protectedApi: protectedApi,
  );

  late final invitationService = DriverInvitationService(
    protectedApi: protectedApi,
  );

  late final profileService = ProfileService(protectedApi: protectedApi);

  // ==========================================
  // SCREEN DATA
  // ==========================================

  Map<String, dynamic>? ride;

  List<Map<String, dynamic>> incoming = [];
  List<Map<String, dynamic>> matches = [];
  List<Map<String, dynamic>> sentInvitations = [];

  Map<String, Map<String, dynamic>> preferenceDefinitions = {};

  String? incomingError;
  String? matchingError;
  String? sentError;
  String? rideError;
  String? loadedSessionId;
  String? matchVersion;

  bool incomingLoaded = false;
  bool sentLoaded = false;
  bool matchesLoaded = false;
  bool checking = false;
  bool checkingMatches = false;
  bool isSending = false;
  bool isConfirming = false;
  bool openingDetails = false;
  bool responsesRefreshQueued = false;
  bool foreground = true;
  bool historyExpanded = false;
  bool sessionInvalid = false;
  bool candidateLimitReached = false;

  int selectedTab = 0;
  int generation = 0;

  Timer? timer;
  Timer? eventTimer;

  DateTime? lastResponseCheck;
  DateTime? lastMatchingCheck;

  VoidCallback? unsubscribeRealtime;

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  bool get busy => isSending || isConfirming;

  bool get visible =>
      mounted &&
      foreground &&
      !openingDetails &&
      !busy &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  List<Map<String, dynamic>> get pending => incoming.where((request) {
    return request['requestStatus'] == 'Pending';
  }).toList();

  List<Map<String, dynamic>> get history => incoming.where((request) {
    return request['requestStatus'] != 'Pending';
  }).toList();

  // Ride active ho, seats available hon aur departure
  // time pass na hua ho tabhi matching allow karni hai.
  bool get matchingAvailable {
    final seats = ride?['availableSeats'];
    final departure = parseDeparture(ride?['departureTime']);

    return rideError == null &&
        ride?['rideStatus'] == 'Scheduled' &&
        seats is int &&
        seats > 0 &&
        departure != null &&
        departure.isAfter(DateTime.now().toUtc());
  }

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
      if (!mounted || !foreground) return;

      startUpdates();
      refreshResponses();
    });
  }

  // ==========================================
  // AUTOMATIC UPDATES
  // ==========================================

  void startUpdates() {
    timer?.cancel();

    if (!mounted || !foreground || sessionInvalid) {
      return;
    }

    // Existing shared SignalR connection reuse karo.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'RideRequests', 'Lifecycle'},
    );

    // SignalR unavailable ho to REST polling.
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (visible) refreshResponses();
    });
  }

  void scheduleRefresh() {
    if (!visible) return;
    // Event ko busy GET ke darmiyan khona nahin; sirf aik follow-up read queue karo.
    responsesRefreshQueued = true;
    if (eventTimer != null) return;
    eventTimer = Timer(const Duration(milliseconds: 350), () {
      eventTimer = null;
      if (!visible || checking || !responsesRefreshQueued) return;
      responsesRefreshQueued = false;
      refreshResponses();
    });
  }

  void stopUpdates() {
    timer?.cancel();
    timer = null;

    eventTimer?.cancel();
    eventTimer = null;

    unsubscribeRealtime?.call();
    unsubscribeRealtime = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    foreground = state == AppLifecycleState.resumed;

    generation++;

    if (!foreground) {
      stopUpdates();

      // Resume hone par fresh results zaroori hain.
      matchVersion = null;
      sentLoaded = false;
      incomingLoaded = false;
      lastMatchingCheck = null;
    } else {
      startUpdates();
      refreshResponses();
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

  // ==========================================
  // SESSION VALIDATION
  // ==========================================

  Future<void> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      sessionInvalid = true;

      throw StateError('Session unavailable.');
    }

    loadedSessionId = id;
  }

  bool validResponse(int currentGeneration) {
    return mounted &&
        foreground &&
        !openingDetails &&
        !busy &&
        generation == currentGeneration &&
        ModalRoute.of(context)?.isCurrent == true;
  }

  void clearPrivateData() {
    if (!mounted) return;

    stopUpdates();

    setState(() {
      ride = null;
      incoming = [];
      matches = [];
      sentInvitations = [];

      incomingLoaded = false;
      sentLoaded = false;
      matchesLoaded = false;

      matchVersion = null;
      preferenceDefinitions = {};

      sessionInvalid = true;
    });
  }

  // ==========================================
  // LOAD REQUESTS AND INVITATIONS
  // ==========================================

  Future<void> refreshResponses() async {
    if (!visible || checking) return;

    checking = true;
    lastResponseCheck = DateTime.now();

    final currentGeneration = generation;

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // 1. Incoming rider requests
      try {
        final result = await requestService.getIncomingRequests(widget.rideId);

        await verifySession();

        if (!validResponse(currentGeneration)) return;

        setState(() {
          incoming = result.where((request) {
            return request['rideShareId'] == widget.rideId &&
                request['requestType'] == 'RiderRequest' &&
                request['direction'] == 'Incoming';
          }).toList();

          incomingLoaded = true;
          incomingError = null;
        });
      } catch (_) {
        if (sessionInvalid) rethrow;

        if (!validResponse(currentGeneration)) return;

        setState(() {
          incomingLoaded = false;
          incomingError = 'Requests temporarily unavailable.';
        });
      }

      // 2. Sent invitations
      try {
        final result = await invitationService.getSentInvitations(
          widget.rideId,
        );

        await verifySession();

        if (!validResponse(currentGeneration)) return;

        setState(() {
          sentInvitations = result.where((request) {
            return request['rideShareId'] == widget.rideId;
          }).toList();

          sentLoaded = true;
          sentError = null;
        });
      } catch (_) {
        if (sessionInvalid) rethrow;

        if (!validResponse(currentGeneration)) return;

        setState(() {
          sentLoaded = false;
          sentError = 'Invitation status temporarily unavailable.';
        });
      }

      // 3. Latest ride information
      try {
        final result = await rideService.getRideById(widget.rideId);

        await verifySession();

        if (!validResponse(currentGeneration)) return;

        if (result['rideShareId'] != widget.rideId) {
          throw StateError('Invalid ride response.');
        }

        final versionChanged = ride?['rowVersion'] != result['rowVersion'];

        setState(() {
          ride = result;
          rideError = null;

          if (versionChanged) {
            matchVersion = null;
            lastMatchingCheck = null;
          }

          if (!matchingAvailable) {
            matches = [];
            matchesLoaded = false;
            matchVersion = null;
            candidateLimitReached = false;
          }
        });
      } catch (_) {
        if (sessionInvalid) rethrow;

        if (!validResponse(currentGeneration)) return;

        setState(() {
          rideError = 'Ride information unavailable.';
          matchVersion = null;
        });
      }
    } catch (_) {
      if (sessionInvalid) {
        clearPrivateData();
      }
    } finally {
      checking = false;
      if (responsesRefreshQueued && visible) {
        responsesRefreshQueued = false;
        scheduleRefresh();
      }

      if (validResponse(currentGeneration) &&
          !sessionInvalid &&
          matchingAvailable) {
        refreshMatches();
      }
    }
  }

  // ==========================================
  // MATCHING RIDERS
  // ==========================================

  Future<void> refreshMatches({bool force = false}) async {
    if (!visible || checkingMatches || !matchingAvailable) {
      return;
    }

    final last = lastMatchingCheck;

    // Expensive OSRM matching ko har event par nahi chalana.
    if (!force &&
        last != null &&
        DateTime.now().difference(last).inSeconds < 20) {
      return;
    }

    checkingMatches = true;
    lastMatchingCheck = DateTime.now();

    final currentGeneration = generation;
    final currentRideVersion = ride?['rowVersion'];

    try {
      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Existing valid preferences catalog retrieve karo.
      final definitions = JourneyPreferences.validateCatalog(
        await profileService.getDriverJourneyPreferences(),
      );

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      final catalog = <String, Map<String, dynamic>>{};

      for (final definition in definitions) {
        catalog[definition['preferenceId'].toString()] = definition;
      }

      // Actual matching algorithm backend par execute hoga.
      final result = await matchingService.findMatchingRiders(widget.rideId);

      await verifySession();

      if (!validResponse(currentGeneration)) return;

      // Matching ke dauran ride update hui ho
      // to purane results invitation ke liye use nahi karne.
      if (!matchingAvailable || currentRideVersion != ride?['rowVersion']) {
        return;
      }

      final raw = result['matches'];

      if (raw is! List) {
        throw StateError('Invalid matching response.');
      }

      final records = raw.whereType<Map<String, dynamic>>().where((match) {
        return match['rideShareId'] == widget.rideId;
      }).toList();

      setState(() {
        matches = records;
        preferenceDefinitions = catalog;
        matchesLoaded = true;
        matchingError = null;

        matchVersion = currentRideVersion is String ? currentRideVersion : null;

        candidateLimitReached = result['candidateLimitReached'] == true;
      });
    } catch (_) {
      if (sessionInvalid) {
        clearPrivateData();
        return;
      }

      if (!validResponse(currentGeneration)) return;

      setState(() {
        matchingError = 'Matching temporarily unavailable.';

        matchVersion = null;
      });
    } finally {
      checkingMatches = false;
    }
  }

  // ==========================================
  // CHECK DATE
  // ==========================================

  DateTime? parseDeparture(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) return null;

    if (date.isUtc) return date;

    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  // ==========================================
  // OPEN EXISTING REQUEST DETAILS
  // ==========================================

  Future<void> openRequest(Map<String, dynamic> request) async {
    final id = request['requestId'];

    if (!visible ||
        !incomingLoaded ||
        incomingError != null ||
        id is! int ||
        id <= 0) {
      return;
    }

    generation++;

    setState(() {
      openingDetails = true;
    });

    stopUpdates();

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DriverRequestDetailsScreen(requestId: id),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          openingDetails = false;
          matchVersion = null;
          sentLoaded = false;
          lastMatchingCheck = null;
        });

        startUpdates();

        // Accept/reject ke baad latest responses read karo.
        await refreshResponses();
      }
    }
  }

  // ==========================================
  // DUPLICATE INVITATION CHECK
  // ==========================================

  bool alreadyInvited(dynamic tripPlanId) {
    return sentInvitations.any((request) {
      return request['tripPlanId'] == tripPlanId &&
          ['Pending', 'Accepted'].contains(request['requestStatus']);
    });
  }

  // ==========================================
  // VALIDATE INVITATION
  // ==========================================

  bool canInvite(Map<String, dynamic> match) {
    if (busy ||
        openingDetails ||
        !foreground ||
        sessionInvalid ||
        !matchingAvailable ||
        !matchesLoaded ||
        !sentLoaded ||
        sentError != null ||
        matchingError != null ||
        matchVersion == null ||
        matchVersion != ride?['rowVersion'] ||
        alreadyInvited(match['tripPlanId'])) {
      return false;
    }

    final id = match['tripPlanId'];
    final version = match['rideRowVersion'];
    final agreement = match['preferenceAgreement'];
    final fare = match['fare'];

    if (match['rideShareId'] != widget.rideId ||
        id is! int ||
        id <= 0 ||
        version is! String ||
        version != matchVersion ||
        agreement is! Map ||
        fare is! Map) {
      return false;
    }

    // Backend rowVersion validate karo.
    try {
      if (base64Decode(version).length != 8) {
        return false;
      }
    } catch (_) {
      return false;
    }

    // Unknown preference ya invalid value accept nahi karni.
    for (final entry in agreement.entries) {
      if (entry.key is! String ||
          entry.value is! bool ||
          !preferenceDefinitions.containsKey(entry.key)) {
        return false;
      }
    }

    final estimated = fare['estimatedAmount'];
    final maximum = fare['maximumAmount'];

    return estimated is num &&
        estimated.isFinite &&
        estimated >= 0 &&
        maximum is num &&
        maximum.isFinite &&
        maximum >= estimated;
  }

  // ==========================================
  // INVITATION CONFIRMATION
  // ==========================================

  Future<void> confirmInvitation(Map<String, dynamic> match) async {
    if (!visible || !canInvite(match)) return;

    final agreement = Map<String, dynamic>.from(
      match['preferenceAgreement'] as Map,
    );

    final fare = match['fare'] as Map;

    generation++;

    setState(() {
      isConfirming = true;
    });

    bool? confirmed;

    try {
      confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Send Invitation?'),

            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  locationRow(
                    'Pickup',
                    match['riderOrigin'],
                    Icons.radio_button_unchecked,
                  ),

                  locationRow(
                    'Drop-off',
                    match['riderDestination'],
                    Icons.location_on_outlined,
                  ),

                  const Divider(),

                  detailRow(
                    'Estimated contribution',
                    formatAmount(fare['estimatedAmount']),
                  ),

                  detailRow(
                    'Maximum contribution',
                    formatAmount(fare['maximumAmount']),
                  ),

                  detailRow(
                    'Extra detour',
                    formatNumber(match['totalDetourKm'], ' km'),
                  ),

                  const Divider(),

                  const Text(
                    'Journey preferences',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 8),

                  if (agreement.isEmpty)
                    const Text('No specific preferences agreed.'),

                  for (final entry in agreement.entries)
                    detailRow(
                      JourneyPreferences.title(
                        preferenceDefinitions[entry.key]!,
                      ),

                      JourneyPreferences.valueText(
                        preferenceDefinitions[entry.key]!,
                        entry.value as bool,
                      ),
                    ),

                  const SizedBox(height: 12),

                  const Text(
                    'The rider must accept the invitation '
                    'and contribution before a booking '
                    'is confirmed.',
                    style: TextStyle(color: muted, fontSize: 12),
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
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Send Invitation'),
              ),
            ],
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          isConfirming = false;
        });
      }
    }

    if (!mounted) return;

    if (confirmed == true) {
      await sendInvitation(match);
    } else {
      refreshResponses();
    }
  }

  // ==========================================
  // SEND INVITATION
  // ==========================================

  Future<void> sendInvitation(Map<String, dynamic> match) async {
    if (!visible || !canInvite(match)) {
      showMessage('Checking the latest matching results.');
      refreshResponses();
      return;
    }

    generation++;

    setState(() {
      isSending = true;
    });

    try {
      await verifySession();

      if (!mounted || !foreground) return;

      // Backend ko actual selected agreement aur
      // rowVersion ke saath invitation send karo.
      final request = await invitationService.sendInvitation(
        rideId: widget.rideId,
        tripPlanId: match['tripPlanId'] as int,
        rideRowVersion: match['rideRowVersion'] as String,
        agreement: Map<String, dynamic>.from(
          match['preferenceAgreement'] as Map,
        ),
      );

      await verifySession();

      if (!mounted) return;

      final id = request['requestId'];

      if (request['rideShareId'] != widget.rideId ||
          request['tripPlanId'] != match['tripPlanId'] ||
          id is! int ||
          id <= 0) {
        throw StateError('Invitation could not be confirmed.');
      }

      setState(() {
        // Same response duplicate insert nahi karna.
        sentInvitations.removeWhere((item) => item['requestId'] == id);

        sentInvitations.insert(0, request);

        // Successful invitation ke baad Sent tab.
        selectedTab = 2;
      });

      showMessage('Invitation sent. Waiting for rider acceptance.');
    } catch (_) {
      if (!mounted) return;

      if (sessionInvalid) {
        clearPrivateData();
      } else {
        showMessage(
          'Invitation could not be confirmed. '
          'Checking sent invitations.',
        );
      }

      // Uncertain POST ko automatically repeat nahi karna.
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;

          // Fresh response confirm hone tak
          // doosri invitation send nahi karni.
          sentLoaded = false;
          matchVersion = null;
          lastMatchingCheck = null;
        });

        if (!sessionInvalid) {
          await refreshResponses();
        }
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // FORMAT DISPLAY VALUES
  // ==========================================

  String valueText(dynamic value, [String fallback = 'Unavailable']) {
    if (value is! String || value.trim().isEmpty) {
      return fallback;
    }

    return value.trim();
  }

  String formatDateTime(dynamic value) {
    final date = parseDeparture(value)?.toLocal();

    if (date == null) return 'Unavailable';

    final time = TimeOfDay.fromDateTime(date).format(context);

    return '${date.day}/${date.month}/${date.year} • $time';
  }

  String formatNumber(dynamic value, [String suffix = '']) {
    if (value is! num || !value.isFinite) {
      return 'Unavailable';
    }

    return '${value.toStringAsFixed(1)}$suffix';
  }

  String formatAmount(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) {
      return 'Unavailable';
    }

    return 'Rs. ${value.toStringAsFixed(2)}';
  }

  // ==========================================
  // READABLE REQUEST STATUS
  // ==========================================

  String statusText(dynamic status) {
    switch (status) {
      case 'Pending':
        return 'Pending';

      case 'Accepted':
        return 'Accepted';

      case 'Rejected':
        return 'Declined';

      case 'Cancelled':
        return 'Cancelled';

      case 'Expired':
        return 'Expired';

      default:
        return valueText(status, 'Unknown');
    }
  }

  // ==========================================
  // REUSABLE CARD
  // ==========================================

  Widget card(List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget title(String text, {double size = 16}) {
    return Text(
      text,
      style: TextStyle(color: ink, fontSize: size, fontWeight: FontWeight.w700),
    );
  }

  Widget label(String text) {
    return Text(
      text,
      style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
    );
  }

  // ==========================================
  // DETAIL ROW
  // ==========================================

  Widget detailRow(String name, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: label(name)),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PICKUP AND DROP-OFF
  // ==========================================

  Widget locationRow(String name, dynamic location, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 18),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(name),
                const SizedBox(height: 3),
                title(valueText(location), size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CARD IDENTITY
  // ==========================================

  Widget identity(String name, String subtitle, String status) {
    final color = status == 'Accepted' || status == 'Compatible'
        ? green
        : status == 'Pending'
        ? accent
        : muted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: tint,
          child: Icon(Icons.person_outline, color: accent),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title(name, size: 15),

              const SizedBox(height: 4),

              label(subtitle),
            ],
          ),
        ),

        const SizedBox(width: 6),

        Flexible(
          child: Text(
            status,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // BUTTON
  // ==========================================

  Widget primary(String text, VoidCallback? action) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ==========================================
  // CONTRIBUTION DISPLAY
  // ==========================================

  Widget contribution(dynamic amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label('Estimated contribution'),

        const SizedBox(height: 4),

        Text(
          formatAmount(amount),
          style: const TextStyle(
            color: accent,
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // INCOMING REQUEST CARD
  // ==========================================

  Widget requestCard(Map<String, dynamic> request) {
    final status = request['requestStatus'];

    return card([
      identity(
        'Ride request',
        '${request['requestedSeats'] ?? '—'} requested seat(s)',
        statusText(status),
      ),

      const Divider(height: 24),

      locationRow(
        'Pickup',
        request['pickupLocation'],
        Icons.radio_button_unchecked,
      ),

      locationRow(
        'Drop-off',
        request['dropoffLocation'],
        Icons.location_on_outlined,
      ),

      const Divider(height: 24),

      contribution(request['estimatedAmount']),

      const SizedBox(height: 12),

      primary(
        status == 'Pending' ? 'Review Request' : 'View Request',

        busy || openingDetails || !incomingLoaded || incomingError != null
            ? null
            : () => openRequest(request),
      ),
    ]);
  }

  // ==========================================
  // COMPATIBLE RIDER CARD
  // ==========================================

  Widget matchCard(Map<String, dynamic> match) {
    final fare = match['fare'];

    final estimated = fare is Map ? fare['estimatedAmount'] : null;

    final invited = alreadyInvited(match['tripPlanId']);

    return card([
      identity('Compatible rider', 'Compatible with your route', 'Compatible'),

      const Divider(height: 24),

      locationRow('Pickup', match['riderOrigin'], Icons.radio_button_unchecked),

      locationRow(
        'Drop-off',
        match['riderDestination'],
        Icons.location_on_outlined,
      ),

      const Divider(height: 24),

      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: contribution(estimated)),

          const SizedBox(width: 12),

          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                label('Extra detour'),

                const SizedBox(height: 4),

                title(formatNumber(match['totalDetourKm'], ' km'), size: 14),
              ],
            ),
          ),
        ],
      ),

      const SizedBox(height: 10),

      // Useful journey information preserve karo.
      detailRow('Estimated pickup', formatDateTime(match['estimatedPickupAt'])),

      detailRow(
        'Estimated drop-off',
        formatDateTime(match['estimatedDropOffAt']),
      ),

      const SizedBox(height: 10),

      primary(
        invited ? 'Invitation Already Sent' : 'Review & Invite',

        canInvite(match) ? () => confirmInvitation(match) : null,
      ),
    ]);
  }

  // ==========================================
  // SENT INVITATION CARD
  // ==========================================

  Widget sentCard(Map<String, dynamic> request) {
    final status = request['requestStatus'];

    String message;

    switch (status) {
      case 'Pending':
        message =
            'Waiting for rider acceptance. '
            'No booking confirmed yet.';
        break;

      case 'Accepted':
        message =
            'The rider has accepted your invitation. '
            'Check your bookings for journey details.';
        break;

      case 'Rejected':
        message = 'The rider declined this invitation.';
        break;

      case 'Expired':
        message = 'This invitation has expired.';
        break;

      case 'Cancelled':
        message = 'This invitation was cancelled.';
        break;

      default:
        message = 'Invitation status is unavailable.';
    }

    return card([
      identity(
        'Ride invitation',
        '${request['requestedSeats'] ?? '—'} requested seat(s)',
        statusText(status),
      ),

      const Divider(height: 24),

      locationRow(
        'Pickup',
        request['pickupLocation'],
        Icons.radio_button_unchecked,
      ),

      locationRow(
        'Drop-off',
        request['dropoffLocation'],
        Icons.location_on_outlined,
      ),

      const Divider(height: 24),

      contribution(request['estimatedAmount']),

      const SizedBox(height: 10),

      label(message),
    ]);
  }

  // ==========================================
  // TAB BUTTON
  // ==========================================

  Widget tabItem(int index, String name, String count) {
    final selected = selectedTab == index;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),

        onTap: busy
            ? null
            : () {
                setState(() {
                  selectedTab = index;
                });
              },

        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),

          decoration: BoxDecoration(
            color: selected ? tint : Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),

          child: Column(
            children: [
              Text(
                count,
                style: TextStyle(
                  color: selected ? accent : ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                name,
                style: TextStyle(
                  color: selected ? accent : muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTabs() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          tabItem(
            0,
            'Requests',
            incomingLoaded && incomingError == null ? '${pending.length}' : '—',
          ),

          tabItem(
            1,
            'Matches',
            matchingAvailable &&
                    matchesLoaded &&
                    matchingError == null &&
                    matchVersion != null
                ? '${matches.length}'
                : '—',
          ),

          tabItem(
            2,
            'Sent',
            sentLoaded && sentError == null ? '${sentInvitations.length}' : '—',
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget emptyState(IconData icon, String heading, String message) {
    return card([
      const SizedBox(height: 16),

      Center(child: Icon(icon, size: 40, color: accent)),

      const SizedBox(height: 12),

      Center(child: title(heading, size: 15)),

      const SizedBox(height: 6),

      Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted, fontSize: 13),
        ),
      ),

      const SizedBox(height: 16),
    ]);
  }

  // ==========================================
  // CONNECTION MESSAGE
  // ==========================================

  Widget connectionNotice(String message) {
    return card([
      Text(message, style: const TextStyle(color: muted, fontSize: 13)),

      const SizedBox(height: 4),

      label('Checking again automatically.'),
    ]);
  }

  // ==========================================
  // REQUEST HISTORY
  // ==========================================

  Widget buildHistory() {
    return Column(
      children: [
        card([
          InkWell(
            onTap: () {
              setState(() {
                historyExpanded = !historyExpanded;
              });
            },
            child: Row(
              children: [
                Expanded(
                  child: title(
                    'Previous requests (${history.length})',
                    size: 14,
                  ),
                ),

                Icon(
                  historyExpanded ? Icons.expand_less : Icons.expand_more,
                  color: muted,
                ),
              ],
            ),
          ),
        ]),

        if (historyExpanded)
          for (final request in history) requestCard(request),
      ],
    );
  }

  // ==========================================
  // REQUESTS TAB
  // ==========================================

  List<Widget> buildRequests() {
    return [
      title('Incoming requests'),

      const SizedBox(height: 10),

      if (incomingError != null)
        connectionNotice(incomingError!)
      else if (!incomingLoaded)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(30),
            child: CircularProgressIndicator(color: accent),
          ),
        )
      else ...[
        if (pending.isEmpty)
          emptyState(
            Icons.inbox_outlined,
            'No pending requests',
            'New ride requests will appear here.',
          ),

        for (final request in pending) requestCard(request),

        if (history.isNotEmpty) buildHistory(),
      ],
    ];
  }

  // ==========================================
  // MATCHES TAB
  // ==========================================

  List<Widget> buildMatches() {
    return [
      title('Compatible riders'),

      const SizedBox(height: 10),

      if (rideError != null)
        connectionNotice(rideError!)
      else if (ride == null)
        const Center(child: CircularProgressIndicator(color: accent))
      else if (!matchingAvailable)
        emptyState(
          Icons.route_outlined,
          'Matching unavailable',
          'This ride is no longer eligible for '
              'new passenger invitations.',
        )
      else if (matchingError != null)
        connectionNotice(matchingError!)
      else ...[
        if (sentError != null)
          connectionNotice(
            'Unable to verify existing invitations. '
            'Sending is temporarily disabled.',
          ),

        if (!matchesLoaded)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(color: accent),
            ),
          )
        else if (matchVersion == null)
          connectionNotice('Checking the latest compatible riders.')
        else ...[
          if (matches.isEmpty)
            emptyState(
              Icons.people_outline,
              'No compatible riders yet',
              'We will continue checking automatically.',
            ),

          for (final match in matches) matchCard(match),

          if (candidateLimitReached)
            label(
              'Showing compatible riders found '
              'in the current search.',
            ),
        ],
      ],
    ];
  }

  // ==========================================
  // SENT INVITATIONS TAB
  // ==========================================

  List<Widget> buildSent() {
    return [
      title('Sent invitations'),

      const SizedBox(height: 10),

      if (sentError != null)
        connectionNotice(sentError!)
      else if (!sentLoaded)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(30),
            child: CircularProgressIndicator(color: accent),
          ),
        )
      else ...[
        if (sentInvitations.isEmpty)
          emptyState(
            Icons.send_outlined,
            'No invitations sent',
            'Invite a compatible rider from '
                'the Matches tab.',
          ),

        for (final request in sentInvitations) sentCard(request),
      ],
    ];
  }

  // ==========================================
  // SELECTED TAB CONTENT
  // ==========================================

  List<Widget> tabContent() {
    switch (selectedTab) {
      case 0:
        return buildRequests();

      case 1:
        return buildMatches();

      default:
        return buildSent();
    }
  }

  // ==========================================
  // HUMRAH HEADER
  // ==========================================

  Widget buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: busy ? null : () => Navigator.maybePop(context),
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

          // Manual refresh button remove kar diya.
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        backgroundColor: pageColor,

        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildHeader(),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title('Live Responses', size: 23),

                    const SizedBox(height: 5),

                    label(
                      'Manage requests and invitations '
                      'for your ride.',
                    ),

                    if (ride != null) ...[
                      const SizedBox(height: 8),

                      label(
                        '${valueText(ride!['origin'])} '
                        '→ ${valueText(ride!['destination'])}',
                      ),
                    ],

                    const SizedBox(height: 14),

                    if (!sessionInvalid) buildTabs(),
                  ],
                ),
              ),

              // Background GET requests par loader nahi.
              // Sirf invitation send karte waqt indicator.
              SizedBox(
                height: 3,
                child: isSending
                    ? const LinearProgressIndicator(color: accent)
                    : null,
              ),

              Expanded(
                child: sessionInvalid
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Session unavailable. '
                                'Please reopen your ride.',
                                textAlign: TextAlign.center,
                              ),

                              TextButton(
                                onPressed: () {
                                  Navigator.maybePop(context);
                                },
                                child: const Text('Go Back'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        key: PageStorageKey<String>(
                          'responses-scroll-'
                          '${widget.rideId}-$selectedTab',
                        ),

                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),

                        children: tabContent(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
