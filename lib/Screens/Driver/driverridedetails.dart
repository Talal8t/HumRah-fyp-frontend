import 'package:fyp/models/journey_state.dart';
import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';
import 'package:fyp/widgets/driver_financial_summary_widget.dart';

import 'driverbookings.dart';
import 'driverjourney.dart';
import 'driverliveresponses.dart';

class DriverRideDetailsScreen extends StatefulWidget {
  final int rideId;

  const DriverRideDetailsScreen({super.key, required this.rideId});

  @override
  State<DriverRideDetailsScreen> createState() =>
      _DriverRideDetailsScreenState();
}

class _DriverRideDetailsScreenState extends State<DriverRideDetailsScreen> {
  // Approved preview ke colors, sirf is screen ke liye.
  static const Color pageColor = Color(0xFFF6F4F0);
  static const Color cardBorder = Color(0xFFDED8D0);
  static const Color separator = Color(0xFFEEEAE4);
  static const Color accent = Color(0xFFE86A2A);
  static const Color iconBackground = Color(0xFFFCEDE3);
  static const Color ink = Color(0xFF252525);
  static const Color muted = Color(0xFF77716B);

  // =====================================
  // SERVICES
  // =====================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final rideService = DriverRideService(protectedApi: protectedApi);

  // =====================================
  // STATE
  // =====================================

  Map<String, dynamic>? ride;
  Map<String, dynamic>? financialSummary;
  String? loadedSessionId;

  bool isLoading = true;

  bool isCancelling = false;

  bool isConfirming = false;

  // Journey ki screen duplicate open nahi honi chahiye.
  bool isOpeningJourney = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadRide();
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // Matching riders ki screen open karna
  Future<void> findMatchingRiders(int rideId) async {
    if (isLoading || isCancelling || isConfirming || isOpeningJourney) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DriverLiveResponsesScreen(rideId: rideId, initialTab: 1),
      ),
    );

    // Matching screen se wapas aane par fresh ride data lo
    if (mounted) await loadRide();
  }

  // Current session change hone par private financial data reuse nahi karna.
  Future<void> verifySession() async {
    final id = await session.getSessionId();
    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      throw StateError('Session unavailable. Please reopen your ride.');
    }
    loadedSessionId = id;
  }

  // =====================================
  // GET LATEST RIDE
  // =====================================

  Future<void> loadRide() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;

      errorMessage = null;

      // Purani ride information use nahi karni
      ride = null;
      financialSummary = null;
    });

    try {
      await verifySession();
      final result = await rideService.getRideById(widget.rideId);
      await verifySession();
      if (result['rideShareId'] != widget.rideId) {
        throw StateError('Invalid ride details response.');
      }

      // Financial request fail ho to existing ride details phir bhi show karo.
      Map<String, dynamic>? finances;
      try {
        finances = await rideService.getFinancialSummary(
          widget.rideId,
          rideState: result,
        );
      } catch (_) {
        // Missing financial data ko zero assume nahi karna.
      }
      await verifySession();
      if (!mounted) return;

      setState(() {
        ride = result;
        financialSummary = finances;
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message.toString();
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load ride details.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Scheduled aur active ride mein journey screen khol sakte hain.
  // Start Ride ki permission alag lifecycle API decide karti hai.
  bool get canOpenJourney => JourneyState.driverCanOpen(ride, widget.rideId);

  Future<void> openJourney() async {
    if (!mounted ||
        !canOpenJourney ||
        isLoading ||
        isCancelling ||
        isConfirming ||
        isOpeningJourney) {
      return;
    }

    // Double tap se same screen dobara open na ho.
    setState(() => isOpeningJourney = true);
    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DriverJourneyScreen(rideId: widget.rideId),
        ),
      );
    } finally {
      if (mounted) {
        // Journey se wapas aate hi backend ka latest status lo.
        await loadRide();
        if (mounted) setState(() => isOpeningJourney = false);
      }
    }
  }

  // Primary journey action scroll karne par bhi nazar aaye.
  Widget? buildJourneyFooter() {
    if (!canOpenJourney || errorMessage != null) return null;

    final active = ride?['rideStatus'] == 'InProgress';
    final busy = isLoading || isCancelling || isConfirming || isOpeningJourney;

    // Primary action hamesha scrollable content se bahar rahega.
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: busy ? null : openJourney,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(active ? 'Continue Journey' : 'Manage Journey'),
              ),
            ),
            if (ride?['rideStatus'] == 'Scheduled')
              TextButton(
                onPressed: canCancel ? cancelRide : null,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB94B39),
                  minimumSize: const Size(0, 44),
                ),
                child: const Text('Cancel Ride'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> openBookings() async {
    if (isLoading || isCancelling || isConfirming || isOpeningJourney) {
      return;
    }

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => DriverBookingsScreen(rideId: widget.rideId),
      ),
    );

    // Booking cancel hone ke baad available seats
    // backend se dobara retrieve karo
    if (mounted) {
      await loadRide();
    }
  }
  // =====================================
  // CANCEL VALIDATION
  // =====================================

  bool get canCancel {
    final version = ride?['rowVersion'];

    return !isLoading &&
        !isCancelling &&
        !isConfirming &&
        !isOpeningJourney &&
        ride?['rideStatus'] == 'Scheduled' &&
        version is String &&
        version.isNotEmpty;
  }

  Future<void> openIncomingRequests() async {
    if (isLoading || isCancelling || isConfirming || isOpeningJourney) {
      return;
    }

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => DriverLiveResponsesScreen(rideId: widget.rideId),
      ),
    );

    // Request operations ke baad ride refresh karo
    if (mounted) {
      await loadRide();
    }
  }
  // =====================================
  // SHOW MESSAGE
  // =====================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================
  // CANCEL RIDE
  // =====================================

  Future<void> cancelRide() async {
    if (!canCancel) return;

    setState(() {
      isConfirming = true;
    });

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel ride?'),

          content: const Text(
            'Are you sure you want to cancel '
            'this published ride?',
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
                'Cancel Ride',

                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    setState(() {
      isConfirming = false;
    });

    if (confirmed != true || !canCancel) return;

    // Backend ki actual row version use karo
    final rowVersion = ride!['rowVersion'] as String;

    setState(() {
      isCancelling = true;
    });

    try {
      await rideService.cancelRide(widget.rideId, rowVersion);

      if (!mounted) return;

      showMessage('Ride cancelled successfully.');
    } on StateError catch (e) {
      if (!mounted) return;

      showMessage(e.message.toString());
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Cancellation could not be confirmed. '
        'Checking latest ride status.',
      );
    } finally {
      if (mounted) {
        // Success ya error dono mein fresh status lo
        await loadRide();

        if (mounted) {
          setState(() {
            isCancelling = false;
          });
        }
      }
    }
  }

  // =====================================
  // FORMAT DATE
  // =====================================

  // Backend ki timezone ke baghair date ko UTC samjho
  DateTime? parseDeparture(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');
    if (date == null) return null;

    return date.isUtc
        ? date
        : DateTime.utc(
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

  String formatDeparture(dynamic value) {
    final date = parseDeparture(value);
    if (date == null) return 'Not specified';

    final local = date.toLocal();

    return '${MaterialLocalizations.of(context).formatMediumDate(local)}, '
        '${TimeOfDay.fromDateTime(local).format(context)}';
  }

  // =====================================
  // FORMAT NUMBER
  // =====================================

  String formatNumber(dynamic value) {
    if (value is num) {
      return value.toStringAsFixed(2);
    }

    return 'Unavailable';
  }

  // =====================================
  // REUSABLE DETAIL ROW
  // =====================================

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: muted, fontSize: 13, height: 1.35),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.w600,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget thinDivider() =>
      const Divider(color: separator, height: 1, thickness: 1);

  Widget sectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  // Teen secondary actions ek hi horizontal row mein.
  Widget managementShortcut({
    required String title,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: enabled ? iconBackground : pageColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: enabled ? accent : muted, size: 22),
                ),
                const SizedBox(height: 7),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: enabled ? ink : muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildManagement(Map<String, dynamic> data) {
    final busy = isLoading || isCancelling || isConfirming || isOpeningJourney;
    final seats = data['availableSeats'];
    final departure = parseDeparture(data['departureTime']);
    // Pehle wali matching eligibility ko change nahi karna.
    final canMatch =
        data['rideStatus'] == 'Scheduled' &&
        seats is int &&
        seats > 0 &&
        departure != null &&
        departure.isAfter(DateTime.now().toUtc());

    return sectionCard('Ride Management', [
      Row(
        children: [
          managementShortcut(
            title: 'Requests',
            icon: Icons.inbox_outlined,
            tooltip: 'View incoming requests',
            onTap: busy ? null : openIncomingRequests,
          ),
          Container(width: 1, height: 48, color: separator),
          managementShortcut(
            title: 'Matches',
            icon: Icons.people_outline,
            tooltip: canMatch ? 'View matching riders' : 'Matching unavailable',
            onTap: busy || !canMatch
                ? null
                : () => findMatchingRiders(widget.rideId),
          ),
          Container(width: 1, height: 48, color: separator),
          managementShortcut(
            title: 'Bookings',
            icon: Icons.confirmation_number_outlined,
            tooltip: 'View passenger bookings',
            onTap: busy ? null : openBookings,
          ),
        ],
      ),
    ]);
  }

  Widget locationRow(String label, dynamic value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 3),
                Text(
                  value?.toString() ?? 'Not available',
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget overviewMetric(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: pageColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: muted)),
            const SizedBox(height: 7),
            Text(
              value,
              style: const TextStyle(
                color: ink,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Amount/distance missing ho to fake number ya currency nahi lagani.
  String formatWithUnit(
    dynamic value, {
    String prefix = '',
    String suffix = '',
  }) {
    if (value is! num || !value.isFinite) return 'Unavailable';
    return '$prefix${formatNumber(value)}$suffix';
  }

  Widget buildDetails() {
    final data = ride!;
    final stops = data['stopovers'] is List ? data['stopovers'] as List : [];
    final status = data['rideStatus']?.toString() ?? 'Unknown';
    final available = data['availableSeats'];
    final total = data['totalSeats'];
    final vehicle = data['vehicleId'];
    final seatText = available is int && total is int
        ? '$available / $total'
        : 'Unavailable';
    final heading = status == 'Scheduled' ? 'Published Ride' : 'Ride Details';
    final statusLabel = status == 'InProgress' ? 'In Progress' : status;
    final statusColor = status == 'Completed'
        ? Colors.green.shade700
        : status == 'Cancelled'
        ? const Color(0xFFB94B39)
        : accent;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heading,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ride #${widget.rideId}',
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Sirf heading Expanded hai; badge apni width leta hai.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        sectionCard('Journey Overview', [
          locationRow(
            'From',
            data['origin'],
            Icons.radio_button_unchecked,
            accent,
          ),
          // Existing stopovers bhi preserve kiye hain.
          for (int i = 0; i < stops.length; i++)
            if (stops[i] is Map)
              locationRow(
                'Stopover ${i + 1}',
                stops[i]['locationName'],
                Icons.more_vert,
                muted,
              ),
          locationRow(
            'To',
            data['destination'],
            Icons.location_on_outlined,
            ink,
          ),
          const SizedBox(height: 8),
          thinDivider(),
          detailRow('Departure', formatDeparture(data['departureTime'])),
          const SizedBox(height: 5),
          // Dono cards equal width aur equal height rakhna.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                overviewMetric('Available seats', seatText),
                const SizedBox(width: 10),
                overviewMetric(
                  'Route distance',
                  formatWithUnit(data['routeDistanceKm'], suffix: ' km'),
                ),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 12),
        buildManagement(data),
        const SizedBox(height: 12),
        DriverFinancialSummaryWidget(
          summary: isCancelling || isConfirming || isOpeningJourney
              ? null
              : financialSummary,
          unavailableMessage:
              'Financial summary unavailable. Refresh ride to try again.',
        ),
        const SizedBox(height: 12),
        sectionCard('Ride Details', [
          detailRow('Ride mode', data['rideMode']?.toString() ?? 'Unavailable'),
          thinDivider(),
          detailRow(
            'Vehicle',
            vehicle == null ? 'Unavailable' : 'Vehicle #$vehicle',
          ),
          thinDivider(),
          detailRow(
            'Luggage capacity',
            data['luggageCapacity']?.toString() ?? 'Unavailable',
          ),
          thinDivider(),
          detailRow(
            'Visibility',
            data['visibility']?.toString() ?? 'Unavailable',
          ),
          thinDivider(),
          detailRow(
            'Detour tolerance',
            formatWithUnit(data['detourToleranceKm'], suffix: ' km'),
          ),
          thinDivider(),
          detailRow(
            'Original estimated journey cost',
            formatWithUnit(data['journeyCost'], prefix: 'Rs. '),
          ),
        ]),
        if (isCancelling)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator(color: accent)),
          ),
      ],
    );
  }

  // =====================================
  // SCREEN CONTENT
  // =====================================

  Widget buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: accent));
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(errorMessage!, textAlign: TextAlign.center),
              TextButton(onPressed: loadRide, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (ride == null) {
      return const Center(child: Text('Ride unavailable.'));
    }

    return buildDetails();
  }

  // =====================================
  // MAIN BUILD
  // =====================================

  // Figma ke rounded white header ki layout.
  Widget buildHeader() {
    final busy = isLoading || isCancelling || isConfirming || isOpeningJourney;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: isCancelling || isConfirming || isOpeningJourney
                ? null
                : () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back, size: 22, color: ink),
          ),
          const Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Hum',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: ink,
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
          IconButton(
            tooltip: 'Refresh ride',
            onPressed: busy ? null : loadRide,
            icon: const Icon(Icons.refresh, color: ink, size: 22),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isCancelling && !isConfirming && !isOpeningJourney,
      child: Scaffold(
        backgroundColor: pageColor,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              buildHeader(),
              Expanded(child: buildContent()),
            ],
          ),
        ),
        bottomNavigationBar: buildJourneyFooter(),
      ),
    );
  }
}
