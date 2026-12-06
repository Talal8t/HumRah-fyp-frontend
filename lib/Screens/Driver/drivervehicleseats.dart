import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/models/group_ride_plan.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_vehicle_service.dart';
import 'package:fyp/Screens/Driver/driverdeparturepreferences.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverVehicleSeatsScreen extends StatefulWidget {
  // Previous route screen se received data
  // Previous screen ki authenticated session
  final String expectedSessionId;
  final GroupRidePlan? groupPlan;
  final String pickupText;
  final String destinationText;
  // Original route ka index
  final int baselineRouteIndex;

  // Passenger-induced detour tolerance
  final double detourToleranceKm;
  final LatLng pickupPoint;
  final LatLng destinationPoint;

  final List<Stopover> stopovers;

  final RouteOption selectedRoute;

  const DriverVehicleSeatsScreen({
    super.key,
    this.groupPlan,
    required this.expectedSessionId,
    required this.pickupText,
    required this.destinationText,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.baselineRouteIndex,
    required this.detourToleranceKm,
    required this.stopovers,
    required this.selectedRoute,
  });

  @override
  State<DriverVehicleSeatsScreen> createState() =>
      _DriverVehicleSeatsScreenState();
}

class _DriverVehicleSeatsScreenState extends State<DriverVehicleSeatsScreen> {
  // =====================================
  // API SERVICES
  // =====================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final vehicleService = DriverVehicleService(protectedApi: protectedApi);

  // =====================================
  // VEHICLE STATE
  // =====================================

  // Backend se received eligible vehicles
  List<Map<String, dynamic>> vehicles = [];

  // Driver ki selected vehicle
  Map<String, dynamic>? selectedVehicle;

  // User ki selected passenger seats
  Set<int> selectedSeats = {1};

  // Selected seats ki total quantity
  int get availableSeats {
    return selectedSeats.length;
  }

  bool isLoading = true;
  bool openingNext = false;

  String? errorMessage;

  // =====================================
  // GETTERS
  // =====================================

  // Selected vehicle ki actual passenger capacity
  int get maxSeats {
    return selectedVehicle?['passengerCapacity'] as int? ?? 0;
  }

  // Selected vehicle ki actual database ID
  int? get selectedVehicleId {
    return selectedVehicle?['vehicleId'] as int?;
  }

  // Next screen par jane ki validation
  bool get canContinue {
    return !isLoading &&
        !openingNext &&
        errorMessage == null &&
        selectedVehicleId != null &&
        availableSeats >= 1 &&
        availableSeats <= maxSeats;
  }

  // =====================================
  // INITIALIZATION
  // =====================================

  @override
  void initState() {
    super.initState();

    // Screen open hone par vehicles load karo
    loadVehicles();
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // =====================================
  // CHECK VEHICLE ELIGIBILITY
  // =====================================

  bool isEligibleVehicle(Map<String, dynamic> vehicle) {
    final id = vehicle['vehicleId'];

    // Backend ki legacy compatibility follow karo
    final type = vehicle['vehicleType'] ?? 'Car';

    final capacity = vehicle['passengerCapacity'];

    // Valid vehicle ID required hai
    if (id is! int || id <= 0) {
      return false;
    }

    // Vehicle verified honi chahiye
    if (vehicle['isVerified'] != true) {
      return false;
    }

    // Vehicle active honi chahiye
    if (vehicle['isActive'] != true) {
      return false;
    }

    // Removed vehicle allow nahi karni
    if (vehicle['deletedAt'] != null) {
      return false;
    }

    // Valid passenger capacity required hai
    if (capacity is! int) {
      return false;
    }

    // Motorcycle mein sirf aik passenger
    if (type == 'Motorcycle') {
      return capacity == 1;
    }

    // Car aur legacy vehicles
    if (type == 'Car') {
      return capacity >= 1 && capacity <= 20;
    }

    return false;
  }

  // =====================================
  // LOAD ACTUAL VEHICLES
  // =====================================

  // Account change ho jaye toh purana draft continue nahi karna.
  Future<void> verifyPlanningSession() async {
    final id = await session.getSessionId();
    if (id == null || id != widget.expectedSessionId) {
      throw SessionChangedException();
    }
  }

  Future<void> loadVehicles() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;

      errorMessage = null;

      // Purani selection clear karo
      selectedVehicle = null;

      vehicles = [];

      selectedSeats = {1};
    });

    try {
      // Backend se driver ki tamam vehicles lo
      await verifyPlanningSession();
      if (!mounted) return;
      final result = await vehicleService.getMyVehicles();
      await verifyPlanningSession();
      // Sirf eligible vehicles filter karo
      final eligibleVehicles = result.where((vehicle) {
        return isEligibleVehicle(vehicle);
      }).toList();

      if (!mounted) return;

      setState(() {
        vehicles = eligibleVehicles;

        isLoading = false;
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load your vehicles.';

        isLoading = false;
      });
    }
  }

  // =====================================
  // SELECT VEHICLE
  // =====================================

  void selectVehicle(Map<String, dynamic> vehicle) {
    // Vehicle selection dobara validate karo
    if (!isEligibleVehicle(vehicle)) return;

    setState(() {
      selectedVehicle = vehicle;

      // Vehicle change par seats reset karo
      selectedSeats = {1};
    });
  }

  // =====================================
  // INCREASE PASSENGER SEATS
  // =====================================

  // Passenger seat select ya deselect karo
  void toggleSeat(int seatNumber) {
    // Invalid seat select nahi honi chahiye
    if (selectedVehicle == null || seatNumber < 1 || seatNumber > maxSeats) {
      return;
    }

    setState(() {
      if (selectedSeats.contains(seatNumber)) {
        // Already selected seat remove karo
        selectedSeats.remove(seatNumber);
      } else {
        // New passenger seat select karo
        selectedSeats.add(seatNumber);
      }
    });
  }

  // =====================================
  // SHOW MESSAGE
  // =====================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  //build seat ui
  Widget buildSeat({required int seatNumber, bool isDriver = false}) {
    final bool isSelected = selectedSeats.contains(seatNumber);

    return GestureDetector(
      // Driver seat permanently locked hai
      onTap: isDriver
          ? null
          : () {
              toggleSeat(seatNumber);
            },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),

        width: 65,
        height: 76,

        decoration: BoxDecoration(
          color: isDriver
              ? const Color(0xFFD9DBDF)
              : isSelected
              ? const Color(0xFFFFF0E4)
              : Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: isDriver
                ? Colors.grey
                : isSelected
                ? AppColors.orange
                : AppColors.border,

            width: isSelected && !isDriver ? 2 : 1,
          ),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              isDriver ? Icons.lock_outline : Icons.event_seat,

              size: 28,

              color: isDriver
                  ? Colors.grey
                  : isSelected
                  ? AppColors.orange
                  : AppColors.grey,
            ),

            const SizedBox(height: 5),

            Text(
              isDriver ? 'Driver' : 'P$seatNumber',

              style: TextStyle(
                fontSize: 11,

                fontWeight: FontWeight.w600,

                color: isSelected && !isDriver
                    ? AppColors.orange
                    : AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCarLayout() {
    return Container(
      width: 260,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFF1F2F3),

        borderRadius: BorderRadius.circular(36),

        border: Border.all(color: const Color(0xFFC7CBD0), width: 2),
      ),

      child: Column(
        children: [
          // Front windshield
          Container(
            width: double.infinity,
            height: 45,

            decoration: BoxDecoration(
              color: const Color(0xFFDCE5EB),

              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
                bottom: Radius.circular(8),
              ),
            ),

            child: const Center(
              child: Text(
                'FRONT',

                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Front seats — Pakistan right-hand drive
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              // Front passenger
              if (maxSeats >= 1) buildSeat(seatNumber: 1),

              // Driver steering aur locked seat
              Column(
                children: [
                  const Icon(Icons.adjust, size: 22, color: AppColors.grey),

                  const SizedBox(height: 4),

                  buildSeat(seatNumber: 0, isDriver: true),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Divider(),

          const SizedBox(height: 12),

          // Remaining passenger seats
          // Har row mein maximum 3 passenger seats
          if (maxSeats > 1)
            Wrap(
              alignment: WrapAlignment.center,

              spacing: 8,
              runSpacing: 12,

              children: [
                for (int i = 2; i <= maxSeats; i++) buildSeat(seatNumber: i),
              ],
            ),

          const SizedBox(height: 16),

          // Rear windshield
          Container(
            width: double.infinity,
            height: 30,

            decoration: BoxDecoration(
              color: const Color(0xFFDCE5EB),

              borderRadius: BorderRadius.circular(10),
            ),

            child: const Center(
              child: Text(
                'REAR',

                style: TextStyle(fontSize: 10, color: AppColors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMotorcycleLayout() {
    return Container(
      width: 130,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFF1F2F3),

        borderRadius: BorderRadius.circular(30),

        border: Border.all(color: AppColors.border, width: 2),
      ),

      child: Column(
        children: [
          const Text(
            'FRONT',

            style: TextStyle(fontSize: 10, color: AppColors.grey),
          ),

          const SizedBox(height: 10),

          const Icon(Icons.two_wheeler, size: 36, color: AppColors.grey),

          const SizedBox(height: 12),

          // Locked driver seat
          buildSeat(seatNumber: 0, isDriver: true),

          const SizedBox(height: 8),

          // Motorcycle mein one passenger seat
          buildSeat(seatNumber: 1),

          const SizedBox(height: 12),

          const Text(
            'REAR',

            style: TextStyle(fontSize: 10, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
  // =====================================
  // CONTINUE
  // =====================================

  Future<void> continueJourney() async {
    if (!canContinue) return;

    setState(() {
      openingNext = true;
    });

    try {
      await verifyPlanningSession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      final closeJourney = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) {
            return DriverDeparturePreferencesScreen(
              expectedSessionId: widget.expectedSessionId,
              groupPlan: widget.groupPlan,
              pickupText: widget.pickupText,
              destinationText: widget.destinationText,
              pickupPoint: widget.pickupPoint,
              destinationPoint: widget.destinationPoint,
              stopovers: List<Stopover>.of(widget.stopovers),
              selectedRoute: widget.selectedRoute,
              baselineRouteIndex: widget.baselineRouteIndex,
              detourToleranceKm: widget.detourToleranceKm,
              vehicleId: selectedVehicleId!,
              availableSeats: availableSeats,
              vehicleName:
                  '${selectedVehicle!['make'] ?? ''} '
                  '${selectedVehicle!['model'] ?? ''}',
            );
          },
        ),
      );

      if (!mounted) return;
      await verifyPlanningSession();

      if (mounted && closeJourney == true) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      if (e is SessionChangedException) {
        setState(() {
          vehicles = [];
          selectedVehicle = null;
          selectedSeats = {1};
          errorMessage = 'Session changed. Please reopen ride planning.';
        });
      } else {
        showMessage('Unable to continue. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          openingNext = false;
        });
      }
    }
  }

  // =====================================
  // VEHICLE CARD
  // =====================================

  Widget vehicleCard(Map<String, dynamic> vehicle) {
    final bool isSelected = selectedVehicleId == vehicle['vehicleId'];

    final bool isMotorcycle = vehicle['vehicleType'] == 'Motorcycle';

    return Card(
      color: Colors.white,

      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),

        side: BorderSide(
          color: isSelected ? AppColors.orange : AppColors.border,

          width: isSelected ? 2 : 1,
        ),
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: Container(
          width: 48,
          height: 48,

          decoration: BoxDecoration(
            color: AppColors.orange.withValues(alpha: 0.10),

            borderRadius: BorderRadius.circular(12),
          ),

          child: Icon(
            isMotorcycle ? Icons.two_wheeler : Icons.directions_car,

            color: AppColors.orange,

            size: 28,
          ),
        ),

        // Actual vehicle make aur model
        title: Text(
          '${vehicle['make'] ?? ''} '
          '${vehicle['model'] ?? ''}',

          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const SizedBox(height: 5),

            Text(
              '${vehicle['vehicleType']} · '
              '${vehicle['color'] ?? ''}',
            ),

            Text('${vehicle['registrationNumber'] ?? ''}'),

            const SizedBox(height: 5),

            Text(
              '${vehicle['passengerCapacity']} passenger seat(s)',

              style: const TextStyle(fontSize: 12, color: AppColors.grey),
            ),

            const SizedBox(height: 5),

            const Row(
              children: [
                Icon(Icons.verified, color: Colors.green, size: 16),

                SizedBox(width: 5),

                Text(
                  'Verified',

                  style: TextStyle(color: Colors.green, fontSize: 12),
                ),
              ],
            ),
          ],
        ),

        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.radio_button_unchecked,

          color: isSelected ? AppColors.orange : AppColors.grey,
        ),

        onTap: () {
          selectVehicle(vehicle);
        },
      ),
    );
  }

  Widget seatLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Container(
          width: 12,
          height: 12,

          decoration: BoxDecoration(
            color: color,

            borderRadius: BorderRadius.circular(3),
          ),
        ),

        const SizedBox(width: 5),

        Text(
          label,

          style: const TextStyle(fontSize: 11, color: AppColors.grey),
        ),
      ],
    );
  }
  // =====================================
  // AVAILABLE SEATS CARD
  // =====================================

  Widget seatsCard() {
    final bool isMotorcycle = selectedVehicle?['vehicleType'] == 'Motorcycle';

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Available seats',

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Tap the passenger seats you want to offer.',

            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),

          const SizedBox(height: 24),

          // Selected vehicle ke mutabiq layout
          Center(
            child: isMotorcycle ? buildMotorcycleLayout() : buildCarLayout(),
          ),

          const SizedBox(height: 24),

          // Seat colors ki explanation
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,

            children: [
              seatLegend(AppColors.orange, 'Selected'),

              seatLegend(AppColors.border, 'Unselected'),

              seatLegend(Colors.grey, 'Driver locked'),
            ],
          ),

          const SizedBox(height: 16),

          const Divider(),

          const SizedBox(height: 12),

          // Total offered passenger seats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              const Text(
                'Offered seats',

                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),

              Text(
                '$availableSeats / $maxSeats',

                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.orange,
                ),
              ),
            ],
          ),

          if (availableSeats == 0)
            const Padding(
              padding: EdgeInsets.only(top: 8),

              child: Text(
                'Please select at least one passenger seat.',

                style: TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  // =====================================
  // JOURNEY SUMMARY
  // =====================================

  Widget journeySummary() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Journey summary',

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 12),

          summaryRow('Pickup', widget.pickupText),

          const Divider(),

          summaryRow('Destination', widget.destinationText),

          const Divider(),

          summaryRow('Stopovers', '${widget.stopovers.length}'),
          const Divider(),

          summaryRow(
            'Allowed detour',
            '${widget.detourToleranceKm.toStringAsFixed(2)} km',
          ),
          const Divider(),

          // Previous screen ki actual OSRM distance
          summaryRow(
            'Distance',
            '${widget.selectedRoute.distanceKm.toStringAsFixed(1)} km',
          ),

          const Divider(),

          // Previous screen ki actual OSRM duration
          summaryRow(
            'Estimated duration',
            '${widget.selectedRoute.durationMinutes.round()} min',
          ),

          if (selectedVehicle != null) ...[
            const Divider(),

            summaryRow(
              'Vehicle',
              '${selectedVehicle!['make']} '
                  '${selectedVehicle!['model']}',
            ),

            const Divider(),

            summaryRow('Offered seats', '$availableSeats'),
          ],
        ],
      ),
    );
  }

  // Reusable summary row
  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Text(
              label,

              style: const TextStyle(color: AppColors.grey, fontSize: 13),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              value,

              textAlign: TextAlign.end,

              style: const TextStyle(
                color: AppColors.black,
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
  // VEHICLE CONTENT
  // =====================================

  Widget buildContent() {
    // Vehicles loading state
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }

    // Backend error state
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Text(errorMessage!, textAlign: TextAlign.center),

              const SizedBox(height: 12),

              TextButton(onPressed: loadVehicles, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    // Koi eligible vehicle available nahi
    if (vehicles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.directions_car_outlined,

                size: 60,

                color: AppColors.grey,
              ),

              const SizedBox(height: 12),

              const Text(
                'No eligible vehicles',

                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),

              const SizedBox(height: 8),

              const Text(
                'You need an active and verified vehicle '
                'to offer a ride.',

                textAlign: TextAlign.center,

                style: TextStyle(color: AppColors.grey),
              ),

              TextButton(onPressed: loadVehicles, child: const Text('Refresh')),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },

                child: const Text('Go back'),
              ),
            ],
          ),
        ),
      );
    }

    // Actual vehicle selection content
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Vehicle & Seats',

            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Choose your vehicle and available seats.',

            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),

          const SizedBox(height: 24),

          const Text(
            'Select your vehicle',

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 8),

          // Backend se received actual vehicles
          for (final vehicle in vehicles) vehicleCard(vehicle),

          const SizedBox(height: 20),

          // Vehicle select hone ke baad seats show karo
          if (selectedVehicle != null) ...[
            seatsCard(),

            const SizedBox(height: 20),
          ],

          journeySummary(),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // =====================================
  // MAIN BUILD METHOD
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),

      body: SafeArea(
        child: Column(
          children: [
            // Fixed top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

              child: HumRahTopBar(
                showBackButton: true,

                safetyIconOnly: true,

                onMenuTap: () {
                  Navigator.pop(context);
                },

                onSafetyTap: () {
                  showMessage('Safety features coming later');
                },
              ),
            ),

            // Sirf main content scrollable hai
            Expanded(child: buildContent()),

            // Fixed bottom Continue button
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: 'Continue',

                height: 54,

                borderRadius: 12,

                onPressed: canContinue ? continueJourney : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
