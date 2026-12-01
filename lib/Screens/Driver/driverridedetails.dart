import 'package:flutter/material.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';

import 'driverbookings.dart';
import 'driverincomingrequests.dart';

import 'package:fyp/theme/app_colors.dart';

class DriverRideDetailsScreen extends StatefulWidget {
  final int rideId;

  const DriverRideDetailsScreen({super.key, required this.rideId});

  @override
  State<DriverRideDetailsScreen> createState() =>
      _DriverRideDetailsScreenState();
}

class _DriverRideDetailsScreenState extends State<DriverRideDetailsScreen> {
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

  bool isLoading = true;

  bool isCancelling = false;

  bool isConfirming = false;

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
    });

    try {
      final result = await rideService.getRideById(widget.rideId);

      if (!mounted) return;

      setState(() {
        ride = result;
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

  Future<void> openBookings() async {
    if (isLoading || isCancelling || isConfirming) {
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
        ride?['rideStatus'] == 'Scheduled' &&
        version is String &&
        version.isNotEmpty;
  }

  Future<void> openIncomingRequests() async {
    if (isLoading || isCancelling || isConfirming) {
      return;
    }

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => DriverIncomingRequestsScreen(rideId: widget.rideId),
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

  String formatDeparture(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) {
      return 'Not specified';
    }

    final utc = date.isUtc
        ? date
        : DateTime.utc(
            date.year,
            date.month,
            date.day,
            date.hour,
            date.minute,
            date.second,
          );

    final local = utc.toLocal();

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
      padding: const EdgeInsets.symmetric(vertical: 10),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Text(
              title,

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
  // COMMON SECTION CARD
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

          const SizedBox(height: 8),

          ...children,
        ],
      ),
    );
  }

  // =====================================
  // RIDE DETAILS CONTENT
  // =====================================

  Widget buildDetails() {
    final data = ride!;

    final stops = data['stopovers'] as List? ?? [];

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        Text(
          'Ride #${widget.rideId}',

          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 20),

        sectionCard('Journey route', [
          detailRow('Pickup', data['origin'].toString()),

          for (int i = 0; i < stops.length; i++)
            detailRow('Stopover ${i + 1}', stops[i]['locationName'].toString()),

          detailRow('Destination', data['destination'].toString()),

          const Divider(),

          detailRow('Distance', '${formatNumber(data['routeDistanceKm'])} km'),

          detailRow(
            'Detour tolerance',
            '${formatNumber(data['detourToleranceKm'])} km',
          ),
        ]),

        const SizedBox(height: 16),

        sectionCard('Ride information', [
          detailRow('Status', data['rideStatus'].toString()),

          detailRow('Ride mode', data['rideMode'].toString()),

          detailRow('Departure', formatDeparture(data['departureTime'])),

          detailRow('Vehicle ID', data['vehicleId'].toString()),

          detailRow('Total seats', data['totalSeats'].toString()),

          detailRow('Available seats', data['availableSeats'].toString()),

          detailRow('Luggage capacity', data['luggageCapacity'].toString()),

          detailRow('Visibility', data['visibility'].toString()),
        ]),

        const SizedBox(height: 16),

        sectionCard('Journey cost', [
          const Text(
            'Estimated total fuel cost',

            style: TextStyle(color: AppColors.grey),
          ),

          const SizedBox(height: 8),

          Text(
            'Rs. ${formatNumber(data['journeyCost'])}',

            style: const TextStyle(
              color: AppColors.orange,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
          ),
        ]),

        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: isCancelling || isConfirming ? null : openIncomingRequests,

          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,

            foregroundColor: Colors.white,

            padding: const EdgeInsets.all(14),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          child: const Text('View incoming requests'),
        ),
        const SizedBox(height: 12),

        ElevatedButton(
          onPressed: isCancelling || isConfirming ? null : openBookings,

          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,

            padding: const EdgeInsets.all(14),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          child: const Text('View Passenger Bookings'),
        ),
        const SizedBox(height: 12),
        // Filhal scheduled rides ke liye cancel button
        if (canCancel)
          OutlinedButton(
            onPressed: cancelRide,

            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,

              side: const BorderSide(color: Colors.redAccent),

              padding: const EdgeInsets.all(14),
            ),

            child: const Text('Cancel Ride'),
          ),

        if (isCancelling)
          const Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          ),
      ],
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

            TextButton(onPressed: loadRide, child: const Text('Retry')),
          ],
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isCancelling,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,

          title: const Text('Ride Details'),

          automaticallyImplyLeading: !isCancelling,
        ),

        body: SafeArea(child: buildContent()),
      ),
    );
  }
}
