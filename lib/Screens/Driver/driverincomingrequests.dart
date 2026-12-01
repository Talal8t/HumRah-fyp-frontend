import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driverriderequestdetails.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_request_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';

class DriverIncomingRequestsScreen extends StatefulWidget {
  final int rideId;

  const DriverIncomingRequestsScreen({super.key, required this.rideId});

  @override
  State<DriverIncomingRequestsScreen> createState() =>
      _DriverIncomingRequestsScreenState();
}

class _DriverIncomingRequestsScreenState
    extends State<DriverIncomingRequestsScreen> {
  // API services
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final requestService = RideRequestService(protectedApi: protectedApi);

  // Backend se received requests
  List<Map<String, dynamic>> requests = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // =====================================
  // LOAD INCOMING REQUESTS
  // =====================================

  Future<void> loadRequests() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await requestService.getIncomingRequests(widget.rideId);

      if (!mounted) return;

      setState(() {
        requests = result;
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message.toString();
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load requests.';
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
  // OPEN REQUEST DETAILS
  // =====================================

  Future<void> openRequest(int requestId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverRequestDetailsScreen(requestId: requestId),
      ),
    );

    // Request details se wapas aane par refresh
    if (mounted) {
      await loadRequests();
    }
  }

  // Amount ko PKR format mein display karo
  String formatAmount(dynamic amount) {
    if (amount is num) {
      return 'Rs. ${amount.toStringAsFixed(2)}';
    }

    return 'Unavailable';
  }

  // =====================================
  // INDIVIDUAL REQUEST CARD
  // =====================================

  Widget requestCard(Map<String, dynamic> request) {
    final requestId = request['requestId'];

    final status = request['requestStatus'] ?? '';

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
                child: Text(
                  'Rider #${request['riderUserId']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              Text(
                status.toString(),
                style: TextStyle(
                  color: status == 'Pending'
                      ? AppColors.orange
                      : AppColors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          ListTile(
            contentPadding: EdgeInsets.zero,

            leading: const Icon(Icons.circle, color: Colors.green, size: 14),

            title: Text(request['pickupLocation']?.toString() ?? ''),

            subtitle: const Text('Pickup'),
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,

            leading: const Icon(
              Icons.location_on_outlined,
              color: AppColors.orange,
            ),

            title: Text(request['dropoffLocation']?.toString() ?? ''),

            subtitle: const Text('Destination'),
          ),

          const Divider(),

          Text('Seats: ${request['requestedSeats']}'),

          const SizedBox(height: 8),

          Text('Luggage: ${request['luggageBags']} bag(s)'),

          const SizedBox(height: 12),

          const Text(
            'Estimated passenger contribution',
            style: TextStyle(color: AppColors.grey),
          ),

          const SizedBox(height: 5),

          Text(
            formatAmount(request['estimatedAmount']),

            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          AppButton(
            title: 'View request',
            height: 46,
            borderRadius: 10,

            onPressed: requestId is int ? () => openRequest(requestId) : null,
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

            TextButton(onPressed: loadRequests, child: const Text('Retry')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadRequests,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(20),

        children: [
          const Text(
            'Incoming requests',

            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text('Ride #${widget.rideId}'),

          const SizedBox(height: 20),

          if (requests.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),

              child: Center(child: Text('No incoming requests yet.')),
            ),

          for (final request in requests) requestCard(request),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Ride Requests'),
      ),

      body: SafeArea(child: buildContent()),
    );
  }
}
