import 'package:flutter/material.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/booking_service.dart';

import 'package:fyp/theme/app_colors.dart';

class DriverBookingsScreen extends StatefulWidget {
  final int rideId;

  const DriverBookingsScreen({super.key, required this.rideId});

  @override
  State<DriverBookingsScreen> createState() => _DriverBookingsScreenState();
}

class _DriverBookingsScreenState extends State<DriverBookingsScreen> {
  // =====================================
  // API SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final bookingService = BookingService(protectedApi: protectedApi);

  // =====================================
  // SCREEN STATE
  // =====================================

  List<Map<String, dynamic>> bookings = [];

  bool isLoading = true;
  bool isBusy = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // =====================================
  // LOAD BOOKINGS
  // =====================================

  Future<void> loadBookings() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await bookingService.getRideBookings(widget.rideId);

      if (!mounted) return;

      setState(() {
        bookings = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e is StateError
            ? e.message.toString()
            : 'Unable to load bookings.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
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
  // CANCEL BOOKING
  // =====================================

  Future<void> cancelBooking(Map<String, dynamic> booking) async {
    if (isBusy || isLoading || booking['canCancel'] != true) {
      return;
    }

    final bookingId = booking['bookingId'];

    if (bookingId is! int) return;

    setState(() {
      isBusy = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Cancel booking?'),

            content: const Text(
              'Are you sure you want to cancel '
              'this passenger booking?',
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
                  'Cancel Booking',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;

      try {
        await bookingService.cancelBooking(bookingId);

        showMessage('Booking cancelled successfully.');
      } catch (e) {
        showMessage(
          e is StateError
              ? e.message.toString()
              : 'Cancellation could not be confirmed.',
        );
      }

      // Success ya failure dono cases mein
      // latest backend information hasil karo
      await loadBookings();
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  // =====================================
  // FORMATTERS
  // =====================================

  String formatAmount(dynamic amount) {
    if (amount is num) {
      return 'Rs. ${amount.toStringAsFixed(2)}';
    }

    return 'Unavailable';
  }

  String formatTime(dynamic value) {
    if (value is! String) {
      return 'Unavailable';
    }

    final date = DateTime.tryParse(value);

    if (date == null) {
      return 'Unavailable';
    }

    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');

    final time = TimeOfDay.fromDateTime(local).format(context);

    return '$day/$month/${local.year} $time';
  }

  // =====================================
  // BOOKING STATUS COLOR
  // =====================================

  Color statusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return Colors.green;

      case 'Arrived':
      case 'PickedUp':
        return Colors.blue;

      case 'Completed':
        return Colors.green;

      case 'Cancelled':
      case 'NoShow':
        return Colors.redAccent;

      default:
        return AppColors.grey;
    }
  }

  // =====================================
  // DETAIL ROW
  // =====================================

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

  // =====================================
  // ALLOCATED SEATS
  // =====================================

  Widget buildSeats(dynamic value) {
    if (value is! List || value.isEmpty) {
      return const Text('No currently allocated seats.');
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,

      children: [
        for (final seat in value)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),

            decoration: BoxDecoration(
              color: const Color(0xFFFFE8DB),

              borderRadius: BorderRadius.circular(10),
            ),

            child: Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Icon(Icons.event_seat, color: AppColors.orange, size: 20),

                const SizedBox(width: 6),

                Text(
                  'Seat $seat',

                  style: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // =====================================
  // BOOKING CARD
  // =====================================

  Widget bookingCard(Map<String, dynamic> booking) {
    final status = booking['bookingStatus']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),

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
              const CircleAvatar(
                backgroundColor: Color(0xFFFFE8DB),

                child: Icon(Icons.person_outline, color: AppColors.orange),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Rider #${booking['riderUserId']}',

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    Text(
                      'Booking #${booking['bookingId']}',

                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                status,

                style: TextStyle(
                  color: statusColor(status),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Divider(),

          detailRow('Pickup', booking['pickupLocation']?.toString() ?? ''),

          detailRow(
            'Destination',
            booking['dropoffLocation']?.toString() ?? '',
          ),

          detailRow(
            'Scheduled pickup',
            formatTime(booking['scheduledPickupAt']),
          ),

          const Divider(),

          const Text(
            'Allocated seats',

            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          buildSeats(booking['seatNumbers']),

          const SizedBox(height: 16),

          const Divider(),

          detailRow(
            'Locked contribution',
            formatAmount(booking['lockedAmount']),
          ),

          detailRow(
            'Current contribution',
            formatAmount(booking['currentAmount']),
          ),

          if (booking['finalAmount'] != null)
            detailRow(
              'Final contribution',
              formatAmount(booking['finalAmount']),
            ),

          // Backend permission ke according
          // cancel button display karo
          if (booking['canCancel'] == true) ...[
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,

              child: OutlinedButton(
                onPressed: isBusy ? null : () => cancelBooking(booking),

                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,

                  side: const BorderSide(color: Colors.redAccent),
                ),

                child: const Text('Cancel Booking'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =====================================
  // SCREEN CONTENT
  // =====================================

  Widget buildContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Text(errorMessage!),

            TextButton(
              onPressed: isBusy ? null : loadBookings,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),

      padding: const EdgeInsets.all(20),

      children: [
        const Text(
          'Passenger bookings',

          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        Text('Ride #${widget.rideId}'),

        const SizedBox(height: 20),

        if (bookings.isEmpty)
          const Center(child: Text('No passenger bookings yet.')),

        for (final booking in bookings) bookingCard(booking),

        if (isBusy)
          const Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          ),
      ],
    );
  }

  // =====================================
  // MAIN SCREEN
  // =====================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isBusy,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,

          title: const Text('Bookings'),

          automaticallyImplyLeading: !isBusy,

          actions: [
            IconButton(
              onPressed: isLoading || isBusy ? null : loadBookings,

              icon: const Icon(Icons.refresh),
            ),
          ],
        ),

        body: SafeArea(child: buildContent()),
      ),
    );
  }
}
