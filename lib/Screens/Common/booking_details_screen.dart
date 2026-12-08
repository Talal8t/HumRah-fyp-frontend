import 'package:flutter/material.dart';
import 'package:fyp/models/journey_state.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/booking_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

// Driver aur Rider dono isi read-only screen ko use karte hain.
class BookingDetailsScreen extends StatefulWidget {
  final int bookingId;
  final String expectedSessionId;

  const BookingDetailsScreen({
    super.key,
    required this.bookingId,
    required this.expectedSessionId,
  });

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final bookingService = BookingService(protectedApi: protectedApi);

  Map<String, dynamic>? booking;
  bool loading = true;
  bool accessLost = false;
  String? errorMessage;
  int loadVersion = 0;

  bool get foreground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadBooking();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    // Background mein private data clear karo; purani response ignore karo.
    if (state != AppLifecycleState.resumed) {
      loadVersion++;
      setState(() {
        booking = null;
        loading = !accessLost;
      });
    } else if (!accessLost) {
      loadBooking();
    }
  }

  @override
  void dispose() {
    loadVersion++;
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  Future<void> loadBooking() async {
    if (!mounted || !foreground || accessLost) return;
    final version = ++loadVersion;
    setState(() {
      loading = true;
      booking = null;
      errorMessage = null;
    });
    try {
      final data = await bookingService.getBookingById(
        widget.bookingId,
        expectedSessionId: widget.expectedSessionId,
      );
      if (!mounted || !foreground || version != loadVersion) return;
      setState(() => booking = data);
    } on SessionChangedException {
      if (!mounted || version != loadVersion) return;
      setState(() {
        accessLost = true;
        errorMessage = 'Session changed. Please reopen Booking Details.';
      });
    } on ApiResponseException catch (e) {
      if (!mounted || version != loadVersion) return;
      setState(() {
        accessLost = e.accessDenied;
        errorMessage = e.message.toString();
      });
    } catch (_) {
      if (!mounted || version != loadVersion) return;
      setState(
        () => errorMessage = 'Unable to load booking details. Please retry.',
      );
    } finally {
      if (mounted && version == loadVersion) {
        setState(() => loading = false);
      }
    }
  }

  String readText(dynamic value) {
    return value is String && value.trim().isNotEmpty
        ? value.trim()
        : 'Unavailable';
  }

  String readId(dynamic value) {
    return value is int && value > 0 ? '#$value' : 'Unavailable';
  }

  String readTime(dynamic value) {
    // Existing UTC parser reuse karo. PKT = UTC + 5 hours.
    final utc = JourneyState.utcDate(value)?.toUtc();
    if (utc == null) return 'Unavailable';
    final pkt = utc.add(const Duration(hours: 5));
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(pkt.day)}/${two(pkt.month)}/${pkt.year} '
        '${two(pkt.hour)}:${two(pkt.minute)} PKT';
  }

  String readMoney(dynamic value, dynamic currency) {
    // Null fare ko zero assume nahi karna.
    if (value is! num || !value.isFinite || value < 0) return 'Unavailable';
    final code = currency is String && currency.trim().isNotEmpty
        ? '${currency.trim()} '
        : '';
    return '$code${value.toStringAsFixed(2)}';
  }

  String readSeats(dynamic value) {
    if (value is! List || value.any((seat) => seat is! int || seat <= 0)) {
      return 'Unavailable';
    }
    final seats = value.cast<int>().toSet().toList()..sort();
    if (seats.isEmpty) return 'No currently allocated seats';
    return seats.map((seat) => 'Seat $seat').join(', ');
  }

  String statusLabel(String status) {
    if (status == 'PickedUp') return 'Picked up';
    if (status == 'NoShow') return 'No show';
    return status;
  }

  Color statusColor(String status) {
    if (status == 'Cancelled' || status == 'NoShow') return Colors.redAccent;
    if (status == 'Confirmed' || status == 'Completed') return Colors.green;
    return AppColors.orange;
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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

  Widget section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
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
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget locationRow(String label, dynamic value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.orange, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: AppColors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  readText(value),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> preferenceRows(dynamic value) {
    // DTO dictionary ki JSON keys strings hoti hain; names invent nahi karne.
    if (value is! Map) return [const Text('Agreement unavailable.')];
    if (value.isEmpty) return [const Text('No preference agreement recorded.')];
    final rows = <Widget>[];
    for (final entry in value.entries) {
      final id = int.tryParse(entry.key.toString());
      if (id == null || id <= 0 || entry.value is! bool) {
        return [const Text('Agreement unavailable.')];
      }
      rows.add(
        detailRow('Preference #$id', entry.value == true ? 'True' : 'False'),
      );
    }
    return [
      const Text(
        'Recorded agreement values (preference IDs).',
        style: TextStyle(color: AppColors.grey, fontSize: 12),
      ),
      ...rows,
    ];
  }

  List<Widget> buildDetails(Map<String, dynamic> data) {
    final status = readText(data['bookingStatus']);
    final currency = data['currency'];
    final finalAmount = readMoney(data['finalAmount'], currency);
    return [
      Text(
        statusLabel(status),
        style: TextStyle(
          color: statusColor(status),
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        'Booking #${widget.bookingId}',
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      section('Trip details', [
        locationRow(
          'Pickup',
          data['pickupLocation'],
          Icons.radio_button_unchecked,
        ),
        locationRow(
          'Drop-off',
          data['dropoffLocation'],
          Icons.location_on_outlined,
        ),
        const Divider(),
        detailRow('Current seats', readSeats(data['seatNumbers'])),
        const Text(
          'Seat numbers reflect current allocations, not original seat history.',
          style: TextStyle(color: AppColors.grey, fontSize: 12),
        ),
      ]),
      section('Journey times', [
        detailRow('Confirmed at', readTime(data['confirmedAt'])),
        detailRow('Scheduled pickup', readTime(data['scheduledPickupAt'])),
        detailRow('Actual pickup', readTime(data['pickupTime'])),
        detailRow('Actual drop-off', readTime(data['dropoffTime'])),
      ]),
      section('Contribution', [
        detailRow(
          'Estimated amount',
          readMoney(data['estimatedAmount'], currency),
        ),
        detailRow(
          'Maximum accepted',
          readMoney(data['maximumAcceptedAmount'], currency),
        ),
        detailRow('Locked ceiling', readMoney(data['lockedAmount'], currency)),
        detailRow('Current amount', readMoney(data['currentAmount'], currency)),
        const Divider(),
        const Text(
          'Final contribution',
          style: TextStyle(color: AppColors.grey),
        ),
        const SizedBox(height: 5),
        Text(
          finalAmount,
          style: const TextStyle(
            color: AppColors.orange,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        detailRow('Calculation status', readText(data['calculationStatus'])),
      ]),
      section(
        'Preference agreement',
        preferenceRows(data['preferenceAgreement']),
      ),
      section('Booking information', [
        detailRow('Ride ID', readId(data['rideShareId'])),
        detailRow('Request ID', readId(data['requestId'])),
        detailRow('Trip plan ID', readId(data['tripPlanId'])),
        detailRow('Driver ID', readId(data['driverUserId'])),
        detailRow('Rider ID', readId(data['riderUserId'])),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final data = booking;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Booking Details'),
        actions: [
          IconButton(
            tooltip: 'Refresh booking',
            onPressed: loading || accessLost ? null : loadBooking,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadBooking,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              if (loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: AppColors.orange),
                  ),
                )
              else if (errorMessage != null) ...[
                Text(errorMessage!, textAlign: TextAlign.center),
                TextButton(
                  onPressed: accessLost
                      ? () => Navigator.pop(context)
                      : loadBooking,
                  child: Text(accessLost ? 'Go back' : 'Retry'),
                ),
              ] else if (data != null)
                ...buildDetails(data)
              else
                const Text('Booking unavailable.'),
            ],
          ),
        ),
      ),
    );
  }
}
