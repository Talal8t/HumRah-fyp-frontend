import 'package:flutter/material.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';

import 'package:fyp/Screens/Driver/driverridedetails.dart';

class DriverMyRidesScreen extends StatefulWidget {
  const DriverMyRidesScreen({super.key});

  @override
  State<DriverMyRidesScreen> createState() => _DriverMyRidesScreenState();
}

class _DriverMyRidesScreenState extends State<DriverMyRidesScreen> {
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

  List<Map<String, dynamic>> rides = [];

  bool isLoading = true;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadRides();
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // =====================================
  // LOAD MY RIDES
  // =====================================

  Future<void> loadRides() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await rideService.getMyRides();

      if (!mounted) return;

      setState(() {
        rides = result;
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message.toString();
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load your rides.';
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
  // FORMAT UTC DEPARTURE
  // =====================================

  String formatDeparture(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) {
      return 'Not specified';
    }

    // Backend ki saved departure UTC hai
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

    final dateText = MaterialLocalizations.of(context).formatMediumDate(local);

    final timeText = TimeOfDay.fromDateTime(local).format(context);

    return '$dateText, $timeText';
  }

  // =====================================
  // FORMAT JOURNEY COST
  // =====================================

  String formatCost(dynamic value) {
    if (value is num) {
      return 'Rs. ${value.toStringAsFixed(2)}';
    }

    return 'Unavailable';
  }

  // =====================================
  // STATUS COLOR
  // =====================================

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return Colors.green;

      case 'inprogress':
        return Colors.blue;

      case 'completed':
        return Colors.green;

      case 'cancelled':
        return Colors.redAccent;

      default:
        return Colors.grey;
    }
  }

  // =====================================
  // OPEN RIDE DETAILS
  // =====================================

  Future<void> openRide(int rideId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverRideDetailsScreen(rideId: rideId),
      ),
    );

    if (!mounted) return;

    // Details se wapas aane par fresh rides retrieve karo
    await loadRides();
  }

  // =====================================
  // LOCATION ROW
  // =====================================

  Widget locationRow(String name, Color color) {
    return Row(
      children: [
        Icon(Icons.circle, size: 12, color: color),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // =====================================
  // RIDE CARD
  // =====================================

  Widget rideCard(Map<String, dynamic> ride) {
    final rideId = ride['rideShareId'];

    final status = ride['rideStatus']?.toString() ?? '';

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
              Text(
                'Ride #$rideId',

                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              const Spacer(),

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

          locationRow(ride['origin']?.toString() ?? '', Colors.green),

          const SizedBox(height: 12),

          locationRow(ride['destination']?.toString() ?? '', AppColors.orange),

          const SizedBox(height: 12),

          const Divider(),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: AppColors.grey,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  formatDeparture(ride['departureTime']),

                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Available seats',

                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '${ride['availableSeats']} / '
                      '${ride['totalSeats']}',

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Journey cost',

                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      formatCost(ride['journeyCost']),

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.orange,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          AppButton(
            title: 'View ride details',

            height: 46,

            borderRadius: 10,

            onPressed: rideId is int ? () => openRide(rideId) : null,
          ),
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

            TextButton(onPressed: loadRides, child: const Text('Retry')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadRides,

      color: AppColors.orange,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(20),

        children: [
          const Text(
            'My Rides',

            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Manage your published journeys.',

            style: TextStyle(color: AppColors.grey),
          ),

          const SizedBox(height: 20),

          if (rides.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),

              child: Center(
                child: Text(
                  'You have not published any rides yet.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          for (final ride in rides) rideCard(ride),
        ],
      ),
    );
  }

  // =====================================
  // MAIN BUILD
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      appBar: AppBar(
        backgroundColor: AppColors.cream,

        elevation: 0,

        title: const Text('HumRah'),
      ),

      body: SafeArea(child: buildContent()),
    );
  }
}
