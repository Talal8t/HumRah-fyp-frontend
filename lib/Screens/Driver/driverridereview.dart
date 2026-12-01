import 'package:flutter/material.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_ride_service.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/stopover.dart';

import 'package:latlong2/latlong.dart';
import 'package:fyp/widgets/routemap.dart';

class DriverRideReviewScreen extends StatefulWidget {
  // Backend ko send hone wala complete journey data
  final Map<String, dynamic> rideData;

  // UI par vehicle ka naam show karna
  final String vehicleName;

  final RouteOption selectedRoute;

  final LatLng pickupPoint;

  final LatLng destinationPoint;

  final List<Stopover> stopovers;

  // Database preference IDs ke against readable names
  final Map<int, String> preferenceNames;

  const DriverRideReviewScreen({
    super.key,
    required this.rideData,
    required this.vehicleName,
    required this.selectedRoute,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.stopovers,
    required this.preferenceNames,
  });

  @override
  State<DriverRideReviewScreen> createState() => _DriverRideReviewScreenState();
}

class _DriverRideReviewScreenState extends State<DriverRideReviewScreen> {
  // =====================================
  // JOURNEY COST STATE
  // =====================================

  // Backend se received estimated cost
  double? estimatedJourneyCost;

  // Cost calculate ho rahi hai ya nahi
  bool isCostLoading = true;

  // Cost API ka error message
  String? costError;
  // =====================================
  // API SERVICES
  // =====================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final rideService = DriverRideService(protectedApi: protectedApi);

  // =====================================
  // PUBLICATION STATE
  // =====================================

  bool isPublishing = false;

  // Network error ki wajah se result unknown hai
  bool publicationUncertain = false;

  // Stale route ya conflict ke baad retry block karo
  bool needsReview = false;

  String? errorMessage;

  // Backend ka successfully published ride response
  Map<String, dynamic>? publishedRide;

  bool get isPublished {
    return publishedRide != null;
  }

  bool get canPublish {
    return !isPublishing &&
        !isPublished &&
        !publicationUncertain &&
        !needsReview &&
        !isCostLoading &&
        costError == null &&
        estimatedJourneyCost != null;
  }
  // =====================================
  // LOAD ESTIMATED JOURNEY COST
  // =====================================

  Future<void> loadEstimatedCost() async {
    if (!mounted) return;

    setState(() {
      isCostLoading = true;
      costError = null;
      estimatedJourneyCost = null;
    });

    try {
      // Selected OSRM route ki actual distance
      final distanceKm = widget.selectedRoute.distanceKm;

      // Backend service ko call karo
      final cost = await rideService.estimateJourneyCost(distanceKm);

      if (!mounted) return;

      setState(() {
        estimatedJourneyCost = cost;
        isCostLoading = false;
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        costError = e.message;
        isCostLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        costError = 'Unable to estimate journey cost.';
        isCostLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    // Screen open hone par estimated cost retrieve karo
    loadEstimatedCost();
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // =====================================
  // FORMAT DEPARTURE TIME
  // =====================================

  String formatDeparture(dynamic value) {
    if (value is! String) {
      return 'Not specified';
    }

    final date = DateTime.tryParse(value);

    if (date == null) {
      return 'Not specified';
    }

    // Backend UTC time ko local time mein convert karo
    final local = date.toLocal();

    final dateText = MaterialLocalizations.of(context).formatMediumDate(local);

    final timeText = TimeOfDay.fromDateTime(local).format(context);

    return '$dateText, $timeText';
  }

  String get departureText {
    // Published ride ka actual backend departure time
    if (publishedRide != null) {
      return formatDeparture(publishedRide!['departureTime']);
    }

    if (widget.rideData['rideMode'] == 'Instant') {
      return 'Calculated when published';
    }

    return formatDeparture(widget.rideData['departureTime']);
  }

  // =====================================
  // ACTUAL PUBLISH API
  // =====================================

  Future<void> publishRide() async {
    // Duplicate button clicks prevent karo
    if (!canPublish) return;

    // Scheduled departure dobara validate karo
    if (widget.rideData['rideMode'] == 'Scheduled') {
      final departure = DateTime.tryParse(
        widget.rideData['departureTime']?.toString() ?? '',
      );

      if (departure == null || !departure.isAfter(DateTime.now())) {
        setState(() {
          errorMessage =
              'Departure time has passed. '
              'Go back and select a new time.';

          needsReview = true;
        });

        return;
      }
    }

    setState(() {
      isPublishing = true;

      errorMessage = null;
    });

    try {
      // Actual backend POST request
      final result = await rideService.publishRide(widget.rideData);

      if (!mounted) return;

      setState(() {
        publishedRide = result;
      });
    } on RidePublishException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;

        // Failed validation ko correct karna zaroori hai
        needsReview = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        // Ride create hui ya nahi confirm nahi hua
        publicationUncertain = true;

        errorMessage =
            'Publication could not be confirmed. '
            'Check your rides before publishing again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isPublishing = false;
        });
      }
    }
  }

  // =====================================
  // RETURN TO DRIVER HOME
  // =====================================

  void returnHome() {
    // Screen already close ho rahi ho to dobara pop na karo
    if (!mounted || isPublishing) return;

    if (ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    Navigator.pop(context, true);
  }

  void goBack() {
    if (!mounted || isPublishing) return;

    if (ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    if (isPublished || publicationUncertain) {
      returnHome();
    } else {
      Navigator.pop(context);
    }
  }

  // =====================================
  // REUSABLE CARD
  // =====================================

  Widget sectionCard({required String title, required List<Widget> children}) {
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

            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 12),

          ...children,
        ],
      ),
    );
  }

  // =====================================
  // SUMMARY ROW
  // =====================================

  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Text(
              label,

              style: const TextStyle(fontSize: 13, color: AppColors.grey),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              value,

              textAlign: TextAlign.end,

              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // ROUTE SUMMARY
  // =====================================

  Widget buildRouteCard() {
    final data = widget.rideData;

    return sectionCard(
      title: 'Journey route',

      children: [
        summaryRow('Pickup', data['origin'].toString()),

        const Divider(),

        for (int i = 0; i < widget.stopovers.length; i++)
          summaryRow('Stopover ${i + 1}', widget.stopovers[i].name),

        summaryRow('Destination', data['destination'].toString()),

        const SizedBox(height: 12),

        // Selected actual OSRM route show karo
        SizedBox(
          height: 200,

          child: RouteMap(
            pickupPoint: widget.pickupPoint,

            destinationPoint: widget.destinationPoint,

            stopovers: widget.stopovers,

            routes: [widget.selectedRoute],

            // Yahan list mein sirf selected route hai
            selectedRouteIndex: 0,
          ),
        ),

        const SizedBox(height: 12),

        summaryRow(
          'Distance',
          '${widget.selectedRoute.distanceKm.toStringAsFixed(1)} km',
        ),

        summaryRow(
          'Estimated duration',
          '${widget.selectedRoute.durationMinutes.round()} min',
        ),

        summaryRow(
          'Allowed passenger detour',
          '${(data['detourToleranceKm'] as num).toStringAsFixed(2)} km',
        ),
      ],
    );
  }

  // =====================================
  // VEHICLE AND DEPARTURE SUMMARY
  // =====================================

  Widget buildRideDetails() {
    final data = widget.rideData;

    return sectionCard(
      title: 'Ride details',

      children: [
        summaryRow('Vehicle', widget.vehicleName),

        const Divider(),

        summaryRow('Available seats', data['availableSeats'].toString()),

        summaryRow('Luggage capacity', '${data['luggageCapacity']} bag(s)'),

        const Divider(),

        summaryRow('Ride mode', data['rideMode'].toString()),

        summaryRow('Departure', departureText),

        summaryRow('Visibility', data['visibility'].toString()),
      ],
    );
  }

  // =====================================
  // PREFERENCE SUMMARY
  // =====================================

  Widget buildPreferencesCard() {
    final preferences = widget.rideData['preferences'] as List;

    return sectionCard(
      title: 'Ride preferences',

      children: [
        for (final preference in preferences)
          summaryRow(
            widget.preferenceNames[preference['preferenceId']] ?? 'Preference',

            '${preference['booleanValue'] == true ? 'Allowed' : 'Not allowed'}'
            '${preference['allowCompromise'] == true ? ' (Flexible)' : ' (Strict)'}',
          ),

        const SizedBox(height: 8),

        const Text(
          'These preferences apply only '
          'to your current ride.',

          style: TextStyle(color: AppColors.grey, fontSize: 12),
        ),
      ],
    );
  }

  // =====================================
  // COST INFORMATION
  // =====================================

  // =====================================
  // ESTIMATED JOURNEY COST CARD
  // =====================================

  Widget buildCostCard() {
    return sectionCard(
      title: 'Estimated journey cost',

      children: [
        // Loading state
        if (isCostLoading)
          const Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          )
        // Error state
        else if (costError != null) ...[
          Text(
            costError!,

            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
          ),

          TextButton(onPressed: loadEstimatedCost, child: const Text('Retry')),
        ]
        // Successfully calculated cost
        else if (estimatedJourneyCost != null) ...[
          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: const Color(0xFFFFF0E4),

              borderRadius: BorderRadius.circular(12),
            ),

            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,

                  color: AppColors.orange,

                  size: 36,
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'Total estimated fuel cost',

                        style: TextStyle(color: AppColors.grey, fontSize: 12),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Rs. ${estimatedJourneyCost!.toStringAsFixed(2)}',

                        style: const TextStyle(
                          color: AppColors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          summaryRow(
            'Route distance',
            '${widget.selectedRoute.distanceKm.toStringAsFixed(2)} km',
          ),

          const Divider(),

          const Text(
            'This is the estimated fuel cost of your '
            'complete journey. Passenger contributions '
            'depend on their travel segments.',

            style: TextStyle(color: AppColors.grey, fontSize: 12, height: 1.5),
          ),
        ],
      ],
    );
  }
  // =====================================
  // ERROR MESSAGE
  // =====================================

  Widget buildErrorCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Text(
        errorMessage ?? '',

        style: const TextStyle(color: Colors.redAccent, fontSize: 13),
      ),
    );
  }

  // =====================================
  // SUCCESSFUL PUBLICATION
  // =====================================

  Widget buildSuccessContent() {
    final ride = publishedRide!;

    final cost = ride['journeyCost'];

    return Column(
      children: [
        const SizedBox(height: 24),

        const Icon(Icons.check_circle, color: Colors.green, size: 86),

        const SizedBox(height: 16),

        const Text(
          'Ride published successfully!',

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 24,

            fontWeight: FontWeight.bold,

            color: AppColors.black,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Your ride is now ready for '
          'compatible passenger requests.',

          textAlign: TextAlign.center,

          style: TextStyle(color: AppColors.grey),
        ),

        const SizedBox(height: 24),

        sectionCard(
          title: 'Published ride',

          children: [
            summaryRow('Ride ID', '#${ride['rideShareId']}'),

            summaryRow('Status', ride['rideStatus']?.toString() ?? 'Published'),

            summaryRow('Departure', departureText),

            const Divider(),

            summaryRow(
              'Estimated journey cost',
              cost is num ? 'Rs. ${cost.toStringAsFixed(2)}' : 'Unavailable',
            ),
          ],
        ),

        const SizedBox(height: 16),

        buildRideDetails(),
      ],
    );
  }

  // =====================================
  // REVIEW CONTENT
  // =====================================

  Widget buildReviewContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Review your ride',

          style: TextStyle(
            fontSize: 24,

            fontWeight: FontWeight.bold,

            color: AppColors.black,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Check your journey details '
          'before publishing.',

          style: TextStyle(color: AppColors.grey, fontSize: 13),
        ),

        const SizedBox(height: 24),

        if (errorMessage != null) ...[
          buildErrorCard(),

          const SizedBox(height: 16),
        ],

        buildRouteCard(),

        const SizedBox(height: 16),

        buildRideDetails(),

        const SizedBox(height: 16),

        buildPreferencesCard(),

        const SizedBox(height: 16),

        buildCostCard(),

        const SizedBox(height: 16),
      ],
    );
  }

  // =====================================
  // FIXED BOTTOM ACTION
  // =====================================

  Widget buildBottomButton() {
    // Ride successfully publish ho chuki hai
    if (isPublished) {
      return AppButton(
        title: 'Back to home',

        height: 54,

        borderRadius: 12,

        onPressed: returnHome,
      );
    }

    // Unknown response mein duplicate publish prevent karo
    if (publicationUncertain) {
      return AppButton(
        title: 'Return to home',

        height: 54,

        borderRadius: 12,

        onPressed: returnHome,
      );
    }

    if (needsReview) {
      return AppButton(
        title: 'Go back and review',

        height: 54,

        borderRadius: 12,

        onPressed: goBack,
      );
    }

    return AppButton(
      title: isPublishing ? 'Publishing ride...' : 'Publish ride',

      height: 54,

      borderRadius: 12,

      onPressed: canPublish ? publishRide : null,
    );
  }

  // =====================================
  // MAIN BUILD METHOD
  // =====================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Publishing ke waqt accidental back prevent karo
      canPop: !isPublishing && !isPublished && !publicationUncertain,

      child: Scaffold(
        backgroundColor: const Color(0xFFF8F6F2),

        body: SafeArea(
          child: Column(
            children: [
              // Fixed custom navbar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,

                  vertical: 8,
                ),

                child: HumRahTopBar(
                  showBackButton: true,

                  safetyIconOnly: true,

                  onMenuTap: goBack,

                  onSafetyTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Safety features coming later'),
                      ),
                    );
                  },
                ),
              ),

              if (isPublishing)
                const LinearProgressIndicator(color: AppColors.orange),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),

                  child: isPublished
                      ? buildSuccessContent()
                      : buildReviewContent(),
                ),
              ),

              // Fixed footer
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),

                child: buildBottomButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
