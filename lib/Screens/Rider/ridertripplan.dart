import 'package:fyp/widgets/journey_preference_options.dart';
import 'package:fyp/models/route_result.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';

import 'riderfindingride.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/rider_trip_plan_service.dart';

class RiderTripPlanScreen extends StatefulWidget {
  final String pickupText;
  final String destinationText;

  final LatLng pickupPoint;
  final LatLng destinationPoint;

  final List<RouteOption> previewRoutes;

  // Saved route ki original authenticated session
  final String? expectedSessionId;

  const RiderTripPlanScreen({
    super.key,
    required this.pickupText,
    required this.destinationText,
    required this.pickupPoint,
    required this.destinationPoint,
    this.previewRoutes = const [],
    this.expectedSessionId,
  });

  @override
  State<RiderTripPlanScreen> createState() => _RiderTripPlanScreenState();
}

class _RiderTripPlanScreenState extends State<RiderTripPlanScreen> {
  String? planSessionId;

  bool sessionInvalid = false;

  bool checkingSession = true;

  bool openingMatches = false;
  // Trip plan ko same authenticated session ke saath bind karo
  Future<bool> verifyPlanSession() async {
    if (!mounted || sessionInvalid) {
      return false;
    }

    try {
      final id = await session.getSessionId();

      if (!mounted) return false;

      if (id == null || (planSessionId != null && planSessionId != id)) {
        throw SessionChangedException();
      }

      planSessionId = id;

      return true;
    } catch (_) {
      if (mounted) {
        setState(() {
          sessionInvalid = true;

          riderPreferences = [];

          selectedValues = {};

          compromiseValues = {};

          createdTripPlan = null;
        });
      }

      return false;
    }
  }
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final tripService = RiderTripPlanService(protectedApi: protectedApi);

  // ==========================================
  // STEP MANAGEMENT
  // ==========================================

  int currentStep = 0;

  final int totalSteps = 4;

  final scrollController = ScrollController();

  final stepTitles = [
    'Vehicle & Seats',
    'Travel Details',
    'Journey Preferences',
    'Review Your Trip',
  ];

  // ==========================================
  // VEHICLE AND SEAT SELECTION
  // ==========================================

  String selectedVehicleType = 'Car';

  // Default ek passenger seat selected hai
  Set<int> selectedSeats = {1};

  // Selected seats ki total quantity
  int get requiredSeats => selectedSeats.length;

  int get maximumSeats => selectedVehicleType == 'Motorcycle' ? 1 : 4;

  // ==========================================
  // TRIP INFORMATION
  // ==========================================

  String tripMode = 'Scheduled';

  DateTime? departureWindowStart;
  DateTime? departureWindowEnd;

  int luggageBags = 0;

  // ==========================================
  // LOCATION FLEXIBILITY
  // ==========================================

  bool isLoadingLimits = true;

  String? limitsError;

  bool flexibilityEnabled = false;

  bool useDefaultFlexibility = true;

  double defaultFlexibilityMeters = 0;
  double maximumFlexibilityMeters = 0;
  double selectedFlexibilityMeters = 0;

  // ==========================================
  // RIDER PROFILE PREFERENCES
  // ==========================================

  List<Map<String, dynamic>> riderPreferences = [];

  bool isLoadingPreferences = true;

  String? preferencesError;

  // Journey ke editable selections. Profile values unchanged rehti hain.
  Map<int, bool?> selectedValues = {};
  Map<int, bool> compromiseValues = {};

  // ==========================================
  // TRIP CREATION STATE
  // ==========================================

  bool isCreatingTrip = false;

  bool creationUncertain = false;

  bool isCheckingTrips = false;

  Map<String, dynamic>? createdTripPlan;

  // ==========================================
  // INITIALIZATION
  // ==========================================
  // Trip planning ki initial information load karo
  Future<void> initializeTrip() async {
    try {
      // API requests se pehle session verify karo
      if (!await verifyPlanSession()) {
        return;
      }

      // Independent API requests concurrently chalao
      await Future.wait<void>([loadRoutingLimits(), loadRiderPreferences()]);

      // Dono requests ke baad session verify karo
      await verifyPlanSession();
    } finally {
      if (mounted) {
        setState(() {
          checkingSession = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();

    planSessionId = widget.expectedSessionId;

    initializeTrip();
  }

  @override
  void dispose() {
    scrollController.dispose();
    api.close();

    super.dispose();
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
  // LOAD ROUTING LIMITS
  // ==========================================

  Future<void> loadRoutingLimits() async {
    if (!mounted) return;

    setState(() {
      isLoadingLimits = true;
      limitsError = null;
      flexibilityEnabled = false;
    });

    try {
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      final result = await tripService.getRoutingLimits();

      if (!await verifyPlanSession()) return;

      final enabled = result['individualRiderFlexibilityEnabled'] == true;

      final defaultValue = result['riderLocationFlexibilityMeters'];

      final maximumValue =
          result['effectiveMaximumRiderLocationFlexibilityMeters'];

      if (enabled) {
        if (defaultValue is! num ||
            maximumValue is! num ||
            !defaultValue.isFinite ||
            !maximumValue.isFinite ||
            defaultValue < 0 ||
            maximumValue < 0) {
          throw StateError('Invalid location flexibility limits.');
        }
      }

      if (!mounted) return;

      setState(() {
        flexibilityEnabled = enabled;

        useDefaultFlexibility = true;

        if (enabled) {
          maximumFlexibilityMeters = (maximumValue as num).toDouble();

          defaultFlexibilityMeters = (defaultValue as num)
              .toDouble()
              .clamp(0.0, maximumFlexibilityMeters)
              .toDouble();

          selectedFlexibilityMeters = defaultFlexibilityMeters;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        limitsError = e is StateError
            ? e.message.toString()
            : 'Unable to load routing limits.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingLimits = false;
        });
      }
    }
  }

  // ==========================================
  // LOAD SAVED RIDER PREFERENCES
  // ==========================================

  Future<void> loadRiderPreferences() async {
    if (!mounted) return;

    setState(() {
      isLoadingPreferences = true;
      preferencesError = null;
      riderPreferences = [];
    });

    try {
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      final result = JourneyPreferences.validateCatalog(
        await tripService.getRiderPreferences(),
      );

      if (!await verifyPlanSession()) return;

      if (!mounted) return;

      setState(() {
        riderPreferences = result;
        selectedValues = {};
        compromiseValues = {};
        for (final preference in result) {
          final id = preference['preferenceId'] as int;
          selectedValues[id] = preference['booleanValue'] as bool?;
          compromiseValues[id] = false;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        preferencesError = e is StateError
            ? e.message.toString()
            : 'Unable to load rider preferences.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingPreferences = false;
        });
      }
    }
  }

  // ==========================================
  // SELECT VEHICLE TYPE
  // ==========================================

  void selectVehicleType(String type) {
    // Same vehicle dobara select ho to
    // existing seats preserve karo
    if (selectedVehicleType == type) return;

    setState(() {
      selectedVehicleType = type;

      // Vehicle change par default one seat
      selectedSeats = {1};
    });
  }

  // ==========================================
  // SELECT / DESELECT PASSENGER SEAT
  // ==========================================

  void toggleSeat(int seatNumber) {
    // Invalid seat prevent karo
    if (seatNumber < 1 || seatNumber > maximumSeats) {
      return;
    }

    // Minimum ek passenger seat required hai
    if (selectedSeats.contains(seatNumber) && selectedSeats.length == 1) {
      showMessage('At least one passenger seat is required.');

      return;
    }

    setState(() {
      if (selectedSeats.contains(seatNumber)) {
        selectedSeats.remove(seatNumber);
      } else {
        selectedSeats.add(seatNumber);
      }
    });
  }

  // ==========================================
  // STEP NAVIGATION
  // ==========================================

  void changeStep(int step) {
    if (step < 0 || step >= totalSteps) {
      return;
    }

    setState(() {
      currentStep = step;
    });

    if (scrollController.hasClients) {
      scrollController.jumpTo(0);
    }
  }

  void nextStep() {
    if (isCreatingTrip) return;

    if (currentStep == 0 && selectedSeats.isEmpty) {
      showMessage('Please select at least one seat.');

      return;
    }

    if (currentStep == 1 && !isDepartureValid) {
      showMessage('Please select a valid departure window.');

      return;
    }

    if (currentStep == 2 && !isTripValid) {
      showMessage('Please complete your journey requirements.');

      return;
    }

    if (currentStep < totalSteps - 1) {
      changeStep(currentStep + 1);
    }
  }

  // ==========================================
  // SKIP VEHICLE AND SEAT SELECTION
  // ==========================================

  void skipSeatSelection() {
    if (currentStep != 0 || isCreatingTrip) {
      return;
    }

    setState(() {
      // Skip ka matlab default one passenger
      selectedVehicleType = 'Car';

      selectedSeats = {1};
    });

    changeStep(1);
  }

  // ==========================================
  // BACK NAVIGATION
  // ==========================================

  void goBack() {
    if (isCreatingTrip || isCheckingTrips) {
      return;
    }

    if (createdTripPlan != null || creationUncertain || currentStep == 0) {
      Navigator.maybePop(context);

      return;
    }

    changeStep(currentStep - 1);
  }

  // ==========================================
  // SELECT DEPARTURE DATE AND TIME
  // ==========================================

  Future<void> selectDepartureTime({required bool isStart}) async {
    if (!isStart && departureWindowStart == null) {
      showMessage('Select earliest departure first.');

      return;
    }

    final now = DateTime.now();

    final lastDate = now.add(const Duration(days: 365));

    DateTime initialDateTime = now.add(const Duration(minutes: 30));

    if (isStart && departureWindowStart != null) {
      initialDateTime = departureWindowStart!;
    }

    if (!isStart) {
      initialDateTime =
          departureWindowEnd ??
          departureWindowStart!.add(const Duration(minutes: 30));
    }

    if (initialDateTime.isBefore(now)) {
      initialDateTime = now;
    }

    if (initialDateTime.isAfter(lastDate)) {
      initialDateTime = lastDate;
    }

    final date = await showDatePicker(
      context: context,

      initialDate: initialDateTime,

      firstDate: DateTime(now.year, now.month, now.day),

      lastDate: lastDate,
    );

    if (!mounted || date == null) return;

    final time = await showTimePicker(
      context: context,

      initialTime: TimeOfDay.fromDateTime(initialDateTime),
    );

    if (!mounted || time == null) return;

    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (!selected.isAfter(DateTime.now())) {
      showMessage('Please select a future date and time.');

      return;
    }

    if (isStart) {
      setState(() {
        departureWindowStart = selected;

        if (departureWindowEnd != null &&
            !departureWindowEnd!.isAfter(selected)) {
          departureWindowEnd = null;
        }
      });
    } else {
      if (!selected.isAfter(departureWindowStart!)) {
        showMessage('Latest departure must be after earliest departure.');

        return;
      }

      setState(() {
        departureWindowEnd = selected;
      });
    }
  }

  // ==========================================
  // FORMATTERS
  // ==========================================

  String formatDateTime(DateTime? value) {
    if (value == null) {
      return 'Select date and time';
    }

    final local = value.toLocal();

    final day = local.day.toString().padLeft(2, '0');

    final month = local.month.toString().padLeft(2, '0');

    final time = TimeOfDay.fromDateTime(local).format(context);

    return '$day/$month/${local.year} $time';
  }

  String formatFlexibility(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(2)} km';
    }

    return '${meters.round()} m';
  }

  // ==========================================
  // DEPARTURE VALIDATION
  // ==========================================

  bool get isDepartureValid {
    if (tripMode == 'Instant') {
      return true;
    }

    if (tripMode != 'Scheduled') {
      return false;
    }

    final start = departureWindowStart;
    final end = departureWindowEnd;

    if (start == null || end == null) {
      return false;
    }

    return start.isAfter(DateTime.now()) && end.isAfter(start);
  }

  // ==========================================
  // COMPLETE FORM VALIDATION
  // ==========================================

  bool get isTripValid {
    if (isLoadingLimits ||
        limitsError != null ||
        isLoadingPreferences ||
        preferencesError != null) {
      return false;
    }

    if (widget.pickupText.trim().isEmpty ||
        widget.pickupText.trim().length > 200 ||
        widget.destinationText.trim().isEmpty ||
        widget.destinationText.trim().length > 200) {
      return false;
    }

    if (requiredSeats < 1 ||
        requiredSeats > maximumSeats ||
        luggageBags < 0 ||
        luggageBags > 32767) {
      return false;
    }

    if (flexibilityEnabled && !useDefaultFlexibility) {
      if (!selectedFlexibilityMeters.isFinite ||
          selectedFlexibilityMeters < 0 ||
          selectedFlexibilityMeters > maximumFlexibilityMeters) {
        return false;
      }
    }

    return isDepartureValid;
  }

  // ==========================================
  // BUILD BACKEND REQUEST DATA
  // ==========================================

  Map<String, dynamic> buildTripData() {
    if (!isTripValid) {
      throw StateError('Please complete your trip information.');
    }

    final data = <String, dynamic>{
      'origin': widget.pickupText.trim(),

      'destination': widget.destinationText.trim(),

      'pickup': {
        'latitude': widget.pickupPoint.latitude,

        'longitude': widget.pickupPoint.longitude,
      },

      'dropOff': {
        'latitude': widget.destinationPoint.latitude,

        'longitude': widget.destinationPoint.longitude,
      },

      'tripMode': tripMode,

      // Sirf seats ki quantity backend ko bhejo
      // Selected seat numbers sirf UI ke liye hain
      'requiredSeats': requiredSeats,

      'luggageBags': luggageBags,

      'preferences': buildPreferenceData(),
    };

    if (tripMode == 'Scheduled') {
      data['departureWindowStart'] = departureWindowStart!
          .toUtc()
          .toIso8601String();

      data['departureWindowEnd'] = departureWindowEnd!
          .toUtc()
          .toIso8601String();
    }

    // Instant timings backend khud generate karega

    if (flexibilityEnabled && !useDefaultFlexibility) {
      data['riderLocationFlexibilityMeters'] = selectedFlexibilityMeters;
    }

    return data;
  }

  // ==========================================
  // CREATE TRIP PLAN
  // ==========================================

  Future<void> createTripPlan() async {
    if (!mounted ||
        isCreatingTrip ||
        createdTripPlan != null ||
        creationUncertain ||
        checkingSession ||
        sessionInvalid) {
      return;
    }

    if (!isTripValid) {
      showMessage('Please complete your trip requirements.');
      return;
    }

    final data = buildTripData();

    setState(() {
      isCreatingTrip = true;
    });

    try {
      final started = Stopwatch()..start();

      // 1. API request se pehle session verify karo
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      // 2. Backend par trip create karo
      final result = await tripService.createTripPlan(data);

      // 3. API response ke baad session verify karo
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      // Backend response validate karo
      if (result['tripPlanId'] is! int || (result['tripPlanId'] as int) <= 0) {
        throw FormatException('Invalid trip creation response.');
      }

      // Animation minimum 2 seconds tak show karo
      final delay = 2000 - started.elapsedMilliseconds;

      if (delay > 0) {
        await Future<void>.delayed(Duration(milliseconds: delay));
      }

      // 4. Animation delay ke baad session verify karo
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      // Confirmed trip plan store karo
      setState(() {
        createdTripPlan = result;
      });

      if (scrollController.hasClients) {
        scrollController.jumpTo(0);
      }
    } on SessionChangedException {
      // Session change hone par private data clear karo
      await verifyPlanSession();
      return;
    } on StateError catch (e) {
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      showMessage(e.message.toString());
    } catch (_) {
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      // Unknown response par duplicate POST nahi karni
      setState(() {
        creationUncertain = true;
      });

      if (scrollController.hasClients) {
        scrollController.jumpTo(0);
      }

      showMessage(
        'Trip creation could not be confirmed. '
        'Check your saved trips.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isCreatingTrip = false;
        });
      }
    }

    // Confirmed trip ke matching rides open karo
    if (mounted && !sessionInvalid && createdTripPlan != null) {
      await openMatchingRides();
    }
  }
  // ==========================================
  // CHECK SAVED TRIPS
  // ==========================================

  Future<void> checkSavedTrips() async {
    if (isCheckingTrips) return;

    setState(() {
      isCheckingTrips = true;
    });

    try {
      if (!await verifyPlanSession()) return;
      if (!mounted) return;

      final plans = await tripService.getMyTripPlans();

      if (!await verifyPlanSession()) return;

      if (!mounted) return;

      await showDialog<void>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Saved trip plans'),

            content: SizedBox(
              width: double.maxFinite,

              height: 350,

              child: ListView(
                children: [
                  if (plans.isEmpty) const Text('No trip plans found.'),

                  for (final plan in plans)
                    ListTile(
                      title: Text('Trip #${plan['tripPlanId']}'),

                      subtitle: Text(
                        '${plan['origin']} → '
                        '${plan['destination']}\n'
                        '${plan['planStatus']}\n'
                        '${formatDateTime(DateTime.tryParse(plan['createdAt']?.toString() ?? ''))}',
                      ),
                    ),
                ],
              ),
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },

                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } catch (_) {
      if (!mounted) return;

      showMessage('Unable to retrieve saved trips.');
    } finally {
      if (mounted) {
        setState(() {
          isCheckingTrips = false;
        });
      }
    }
  }

  // ==========================================
  // REUSABLE SECTION CARD
  // ==========================================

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

            style: const TextStyle(
              fontSize: 16,

              fontWeight: FontWeight.bold,

              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 14),

          ...children,
        ],
      ),
    );
  }

  // ==========================================
  // STEP PROGRESS
  // ==========================================

  Widget buildStepIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            for (int i = 0; i < totalSteps; i++)
              Expanded(
                child: Container(
                  height: 5,

                  margin: const EdgeInsets.symmetric(horizontal: 3),

                  decoration: BoxDecoration(
                    color: i <= currentStep
                        ? AppColors.orange
                        : AppColors.border,

                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          'Step ${currentStep + 1} of $totalSteps',

          style: const TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 6),

        Text(
          stepTitles[currentStep],

          style: const TextStyle(
            fontSize: 26,

            fontWeight: FontWeight.bold,

            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // JOURNEY CARD
  // ==========================================

  Widget buildJourneyCard() {
    return sectionCard('Your Journey', [
      ListTile(
        contentPadding: EdgeInsets.zero,

        leading: const Icon(Icons.circle, color: Colors.green, size: 14),

        title: Text(widget.pickupText),

        subtitle: const Text('Pickup'),
      ),

      const Divider(),

      ListTile(
        contentPadding: EdgeInsets.zero,

        leading: const Icon(
          Icons.location_on_outlined,

          color: AppColors.orange,
        ),

        title: Text(widget.destinationText),

        subtitle: const Text('Destination'),
      ),
    ]);
  }

  // ==========================================
  // VEHICLE TYPE OPTION
  // ==========================================

  Widget vehicleOption({
    required String type,
    required IconData icon,
    required String description,
  }) {
    final isSelected = selectedVehicleType == type;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),

        onTap: () {
          selectVehicleType(type);
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFE8DB) : Colors.white,

            borderRadius: BorderRadius.circular(14),

            border: Border.all(
              color: isSelected ? AppColors.orange : AppColors.border,

              width: isSelected ? 2 : 1,
            ),
          ),

          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,

                child: Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,

                  size: 18,

                  color: isSelected ? AppColors.orange : AppColors.grey,
                ),
              ),

              Icon(
                icon,

                size: 42,

                color: isSelected ? AppColors.orange : AppColors.grey,
              ),

              const SizedBox(height: 10),

              Text(
                type,

                style: const TextStyle(
                  fontWeight: FontWeight.bold,

                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                description,

                textAlign: TextAlign.center,

                style: const TextStyle(fontSize: 11, color: AppColors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // SELECT CAR OR MOTORCYCLE
  // ==========================================

  Widget buildVehicleSelection() {
    return sectionCard('Select vehicle layout', [
      const Text(
        'Choose how many passenger seats '
        'you need for your journey.',

        style: TextStyle(color: AppColors.grey, fontSize: 13),
      ),

      const SizedBox(height: 16),

      Row(
        children: [
          vehicleOption(
            type: 'Car',

            icon: Icons.directions_car_filled,

            description: 'Up to 4 passengers',
          ),

          const SizedBox(width: 12),

          vehicleOption(
            type: 'Motorcycle',

            icon: Icons.two_wheeler,

            description: '1 passenger',
          ),
        ],
      ),
    ]);
  }

  // ==========================================
  // LOCKED DRIVER SEAT
  // ==========================================

  Widget buildDriverSeat() {
    return Container(
      width: 64,

      height: 76,

      decoration: BoxDecoration(
        color: const Color(0xFFE6E6E6),

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: const Color(0xFFBDBDBD)),
      ),

      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(Icons.lock_outline, color: AppColors.grey, size: 26),

          SizedBox(height: 5),

          Text(
            'Driver',

            style: TextStyle(
              fontSize: 10,

              fontWeight: FontWeight.w600,

              color: AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }
  // ==========================================
  // OPEN MATCHING RIDES
  // ==========================================

  // Confirmed trip plan ke matching rides open karo
  Future<void> openMatchingRides() async {
    if (!mounted ||
        createdTripPlan == null ||
        isCreatingTrip ||
        openingMatches ||
        sessionInvalid) {
      return;
    }

    openingMatches = true;

    try {
      // Matching se pehle authenticated session verify karo
      if (!await verifyPlanSession()) return;

      if (!mounted ||
          createdTripPlan == null ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      final tripPlanId = createdTripPlan!['tripPlanId'];

      if (tripPlanId is! int || tripPlanId <= 0) {
        return;
      }

      Navigator.pushReplacement(
        context,

        MaterialPageRoute<void>(
          builder: (_) => RiderFindingRideScreen(
            initialPlan: createdTripPlan!,
            expectedSessionId: planSessionId,

            pickupPoint: widget.pickupPoint,

            destinationPoint: widget.destinationPoint,

            previewRoutes: widget.previewRoutes,
          ),
        ),
      );
    } finally {
      openingMatches = false;
    }
  }

  // ==========================================
  // INTERACTIVE PASSENGER SEAT
  // ==========================================

  Widget buildPassengerSeat(int seatNumber) {
    final selected = selectedSeats.contains(seatNumber);

    return Semantics(
      button: true,

      selected: selected,

      label: 'Passenger seat $seatNumber',

      child: InkWell(
        borderRadius: BorderRadius.circular(12),

        onTap: () {
          toggleSeat(seatNumber);
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          width: 64,

          height: 76,

          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFE8DB) : Colors.white,

            borderRadius: BorderRadius.circular(12),

            border: Border.all(
              color: selected ? AppColors.orange : AppColors.border,

              width: selected ? 2 : 1,
            ),
          ),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(
                Icons.event_seat,

                size: 30,

                color: selected ? AppColors.orange : AppColors.grey,
              ),

              const SizedBox(height: 5),

              Text(
                'Seat $seatNumber',

                style: TextStyle(
                  fontSize: 10,

                  fontWeight: FontWeight.w600,

                  color: selected ? AppColors.orange : AppColors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CAR SEATING LAYOUT
  // ==========================================

  Widget buildCarLayout() {
    return Center(
      child: Container(
        width: 254,

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: const Color(0xFFF8F7F5),

          borderRadius: BorderRadius.circular(38),

          border: Border.all(color: AppColors.border, width: 2),
        ),

        child: Column(
          children: [
            // Car ka front
            const Icon(
              Icons.keyboard_double_arrow_up,

              color: AppColors.grey,

              size: 28,
            ),

            const Text(
              'FRONT',

              style: TextStyle(
                fontSize: 10,

                color: AppColors.grey,

                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            // Windscreen
            Container(
              width: double.infinity,

              height: 30,

              decoration: BoxDecoration(
                color: const Color(0xFFE2E5E8),

                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),

                  topRight: Radius.circular(24),

                  bottomLeft: Radius.circular(8),

                  bottomRight: Radius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Front row
            // Passenger left side, driver right side
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                buildPassengerSeat(1),

                const SizedBox(width: 25),

                buildDriverSeat(),
              ],
            ),

            const SizedBox(height: 24),

            const Divider(color: AppColors.border),

            const SizedBox(height: 14),

            // Rear row: three passenger seats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                buildPassengerSeat(2),

                buildPassengerSeat(3),

                buildPassengerSeat(4),
              ],
            ),

            const SizedBox(height: 18),

            // Rear windscreen
            Container(
              width: double.infinity,

              height: 24,

              decoration: BoxDecoration(
                color: const Color(0xFFE2E5E8),

                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),

                  bottomRight: Radius.circular(24),

                  topLeft: Radius.circular(8),

                  topRight: Radius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'REAR',

              style: TextStyle(
                fontSize: 10,

                color: AppColors.grey,

                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MOTORCYCLE SEATING LAYOUT
  // ==========================================

  Widget buildMotorcycleLayout() {
    return Center(
      child: Container(
        width: 154,

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: const Color(0xFFF8F7F5),

          borderRadius: BorderRadius.circular(50),

          border: Border.all(color: AppColors.border, width: 2),
        ),

        child: Column(
          children: [
            const Icon(
              Icons.keyboard_double_arrow_up,

              size: 28,

              color: AppColors.grey,
            ),

            const Text(
              'FRONT',

              style: TextStyle(fontSize: 10, color: AppColors.grey),
            ),

            const SizedBox(height: 10),

            // Front wheel
            Container(
              width: 25,

              height: 44,

              decoration: BoxDecoration(
                color: const Color(0xFF616161),

                borderRadius: BorderRadius.circular(20),
              ),
            ),

            // Handlebar
            Container(
              width: 100,

              height: 10,

              decoration: BoxDecoration(
                color: const Color(0xFF9E9E9E),

                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 14),

            // Locked driver
            buildDriverSeat(),

            const SizedBox(height: 8),

            // Motorcycle ki sirf ek passenger seat
            buildPassengerSeat(1),

            const SizedBox(height: 12),

            // Rear wheel
            Container(
              width: 25,

              height: 44,

              decoration: BoxDecoration(
                color: const Color(0xFF616161),

                borderRadius: BorderRadius.circular(20),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'REAR',

              style: TextStyle(fontSize: 10, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SEAT LEGEND ITEM
  // ==========================================

  Widget seatLegend(Color color, String title, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Icon(icon, color: color, size: 18),

        const SizedBox(width: 5),

        Text(
          title,

          style: const TextStyle(fontSize: 11, color: AppColors.grey),
        ),
      ],
    );
  }

  // ==========================================
  // COMPLETE SEAT SELECTION CARD
  // ==========================================

  Widget buildSeatSelectionCard() {
    return sectionCard('Select Passenger Seats', [
      const Text(
        'One seat is selected by default. '
        'Tap additional seats if you are travelling '
        'with someone.',

        style: TextStyle(fontSize: 13, color: AppColors.grey),
      ),

      const SizedBox(height: 24),

      // Selected vehicle ke mutabiq layout
      if (selectedVehicleType == 'Car')
        buildCarLayout()
      else
        buildMotorcycleLayout(),

      const SizedBox(height: 24),

      Center(
        child: Wrap(
          spacing: 14,

          runSpacing: 10,

          children: [
            seatLegend(AppColors.orange, 'Selected', Icons.event_seat),

            seatLegend(AppColors.grey, 'Unselected', Icons.event_seat_outlined),

            seatLegend(AppColors.grey, 'Driver', Icons.lock_outline),
          ],
        ),
      ),

      const SizedBox(height: 20),

      const Divider(),

      const SizedBox(height: 8),

      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          const Text(
            'Required Passenger Seats',

            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),

          Text(
            '$requiredSeats / $maximumSeats',

            style: const TextStyle(
              color: AppColors.orange,

              fontSize: 23,

              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),

      const SizedBox(height: 10),

      const Text(
        'Actual seats and vehicle will be confirmed '
        'after matching and booking.',

        style: TextStyle(color: AppColors.grey, fontSize: 11),
      ),
    ]);
  }

  // ==========================================
  // STEP 1: VEHICLE AND SEATS
  // ==========================================

  Widget buildVehicleSeatsStep() {
    return Column(
      children: [
        buildVehicleSelection(),

        const SizedBox(height: 16),

        buildSeatSelectionCard(),
      ],
    );
  }

  // ==========================================
  // TRIP MODE OPTION
  // ==========================================

  Widget modeOption(String mode, String title, IconData icon) {
    final selected = tripMode == mode;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),

        onTap: () {
          setState(() {
            tripMode = mode;
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFE8DB) : Colors.white,

            borderRadius: BorderRadius.circular(12),

            border: Border.all(
              color: selected ? AppColors.orange : AppColors.border,
            ),
          ),

          child: Column(
            children: [
              Icon(
                icon,

                size: 28,

                color: selected ? AppColors.orange : AppColors.grey,
              ),

              const SizedBox(height: 10),

              Text(
                title,

                style: TextStyle(
                  color: selected ? AppColors.orange : AppColors.grey,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TRIP MODE CARD
  // ==========================================

  Widget buildTripModeCard() {
    return sectionCard('When do you want to travel?', [
      Row(
        children: [
          modeOption('Instant', 'Instant', Icons.flash_on),

          const SizedBox(width: 12),

          modeOption('Scheduled', 'Scheduled', Icons.calendar_month),
        ],
      ),

      const SizedBox(height: 12),

      Text(
        tripMode == 'Instant'
            ? 'Find a ride for immediate travel.'
            : 'Plan your journey for a future time.',

        style: const TextStyle(color: AppColors.grey, fontSize: 13),
      ),
    ]);
  }

  // ==========================================
  // DEPARTURE WINDOW
  // ==========================================

  Widget buildDepartureCard() {
    return sectionCard('Departure Window', [
      ListTile(
        contentPadding: EdgeInsets.zero,

        leading: const Icon(Icons.access_time, color: AppColors.orange),

        title: const Text('Earliest departure'),

        subtitle: Text(formatDateTime(departureWindowStart)),

        trailing: const Icon(Icons.chevron_right),

        onTap: () {
          selectDepartureTime(isStart: true);
        },
      ),

      const Divider(),

      ListTile(
        contentPadding: EdgeInsets.zero,

        leading: const Icon(Icons.access_time, color: AppColors.orange),

        title: const Text('Latest departure'),

        subtitle: Text(formatDateTime(departureWindowEnd)),

        trailing: const Icon(Icons.chevron_right),

        onTap: () {
          selectDepartureTime(isStart: false);
        },
      ),

      const SizedBox(height: 8),

      const Text(
        'Choose the time range in which '
        'you are available to travel.',

        style: TextStyle(color: AppColors.grey, fontSize: 12),
      ),
    ]);
  }

  // ==========================================
  // LUGGAGE CARD
  // ==========================================

  Widget buildRequirementsCard() {
    return sectionCard('Luggage Requirements', [
      const Text(
        'How many bags will you carry?',

        style: TextStyle(color: AppColors.grey, fontSize: 13),
      ),

      const SizedBox(height: 16),

      Row(
        children: [
          const Icon(Icons.luggage_outlined, size: 32, color: AppColors.orange),

          const SizedBox(width: 10),

          const Expanded(
            child: Text(
              'Luggage bags',

              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),

          IconButton(
            onPressed: luggageBags > 0
                ? () {
                    setState(() {
                      luggageBags--;
                    });
                  }
                : null,

            icon: const Icon(Icons.remove_circle_outline),
          ),

          Text(
            '$luggageBags',

            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          IconButton(
            onPressed: luggageBags < 32767
                ? () {
                    setState(() {
                      luggageBags++;
                    });
                  }
                : null,

            icon: const Icon(Icons.add_circle_outline),

            color: AppColors.orange,
          ),
        ],
      ),
    ]);
  }

  // ==========================================
  // LOCATION FLEXIBILITY
  // ==========================================

  Widget buildFlexibilityCard() {
    if (isLoadingLimits) {
      return sectionCard('Location Flexibility', [
        const Center(child: CircularProgressIndicator(color: AppColors.orange)),
      ]);
    }

    if (limitsError != null) {
      return sectionCard('Location Flexibility', [
        Text(limitsError!),

        TextButton(onPressed: loadRoutingLimits, child: const Text('Retry')),
      ]);
    }

    if (!flexibilityEnabled) {
      return const SizedBox.shrink();
    }

    return sectionCard('Location Flexibility', [
      const Text(
        'How far from the driver route '
        'can your pickup and destination be?',

        style: TextStyle(color: AppColors.grey, fontSize: 13),
      ),

      const SizedBox(height: 12),

      SwitchListTile(
        contentPadding: EdgeInsets.zero,

        title: const Text('Use default flexibility'),

        subtitle: Text(formatFlexibility(defaultFlexibilityMeters)),

        value: useDefaultFlexibility,

        activeThumbColor: AppColors.orange,

        onChanged: (value) {
          setState(() {
            useDefaultFlexibility = value;

            if (value) {
              selectedFlexibilityMeters = defaultFlexibilityMeters;
            }
          });
        },
      ),

      if (!useDefaultFlexibility) ...[
        const Divider(),

        Center(
          child: Text(
            formatFlexibility(selectedFlexibilityMeters),

            style: const TextStyle(
              fontSize: 28,

              fontWeight: FontWeight.bold,

              color: AppColors.orange,
            ),
          ),
        ),

        if (maximumFlexibilityMeters > 0)
          Slider(
            min: 0,

            max: maximumFlexibilityMeters,

            value: selectedFlexibilityMeters,

            activeColor: AppColors.orange,

            onChanged: (value) {
              setState(() {
                selectedFlexibilityMeters = value
                    .roundToDouble()
                    .clamp(0.0, maximumFlexibilityMeters)
                    .toDouble();
              });
            },
          ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [
            const Text('0 m'),

            Text(formatFlexibility(maximumFlexibilityMeters)),
          ],
        ),
      ],

      const SizedBox(height: 12),

      const Text(
        'Higher flexibility may allow more '
        'compatible rides. Driver detour limits '
        'will still apply.',

        style: TextStyle(fontSize: 12, color: AppColors.grey),
      ),
    ]);
  }

  // ==========================================
  // SAVED PROFILE PREFERENCES
  // ==========================================

  List<Map<String, dynamic>> buildPreferenceData() {
    final result = <Map<String, dynamic>>[];
    for (final preference in riderPreferences) {
      final id = preference['preferenceId'] as int;
      final value = selectedValues[id];
      // No preference ko request mein include nahi karna.
      if (value == null) continue;
      result.add({
        'preferenceId': id,
        'booleanValue': value,
        'numberValue': null,
        'allowCompromise': compromiseValues[id] ?? false,
      });
    }
    return result;
  }

  Widget buildPreferencesCard() {
    if (isLoadingPreferences) {
      return sectionCard('Journey Preferences', [
        const Center(child: CircularProgressIndicator(color: AppColors.orange)),
      ]);
    }
    if (preferencesError != null) {
      return sectionCard('Journey Preferences', [
        Text(preferencesError!),
        TextButton(onPressed: loadRiderPreferences, child: const Text('Retry')),
      ]);
    }
    return sectionCard('Journey Preferences', [
      const Text(
        'Saved preferences are preselected. Changes apply to this trip only.',
        style: TextStyle(fontSize: 12, color: AppColors.grey),
      ),
      const SizedBox(height: 18),
      for (final preference in riderPreferences)
        JourneyPreferenceOptions(
          preference: preference,
          value: selectedValues[preference['preferenceId']],
          allowCompromise:
              compromiseValues[preference['preferenceId']] ?? false,
          isDriver: false,
          onChanged: (value) {
            setState(() {
              final id = preference['preferenceId'] as int;
              selectedValues[id] = value;
              if (value == null) compromiseValues[id] = false;
            });
          },
          onCompromiseChanged: (value) {
            setState(() {
              compromiseValues[preference['preferenceId'] as int] = value;
            });
          },
        ),
    ]);
  }

  // ==========================================
  // REVIEW DETAIL ROW
  // ==========================================

  Widget reviewDetail({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,

      leading: Icon(icon, color: AppColors.orange),

      title: Text(title),

      subtitle: Text(value),
    );
  }

  // ==========================================
  // REVIEW TRIP
  // ==========================================

  Widget buildReviewCard() {
    return sectionCard('Trip Summary', [
      reviewDetail(
        icon: Icons.event_seat,

        title: 'Required Seats',

        value: '$requiredSeats',
      ),

      const Divider(),

      reviewDetail(
        icon: Icons.luggage_outlined,

        title: 'Luggage Bags',

        value: '$luggageBags',
      ),

      const Divider(),

      reviewDetail(
        icon: Icons.access_time,

        title: 'Trip Mode',

        value: tripMode,
      ),

      if (tripMode == 'Scheduled') ...[
        const Divider(),

        reviewDetail(
          icon: Icons.calendar_month,

          title: 'Earliest Departure',

          value: formatDateTime(departureWindowStart),
        ),

        const Divider(),

        reviewDetail(
          icon: Icons.calendar_month,

          title: 'Latest Departure',

          value: formatDateTime(departureWindowEnd),
        ),
      ],

      if (flexibilityEnabled) ...[
        const Divider(),

        reviewDetail(
          icon: Icons.route,

          title: 'Location Flexibility',

          value: useDefaultFlexibility
              ? 'Default '
                    '(${formatFlexibility(defaultFlexibilityMeters)})'
              : formatFlexibility(selectedFlexibilityMeters),
        ),
      ],

      const Divider(),

      for (final preference in riderPreferences)
        reviewDetail(
          icon: Icons.tune,
          title: JourneyPreferences.title(preference),
          value:
              JourneyPreferences.valueText(
                preference,
                selectedValues[preference['preferenceId']],
              ) +
              (selectedValues[preference['preferenceId']] != null
                  ? (compromiseValues[preference['preferenceId']] == true
                        ? ' (Flexible)'
                        : ' (Strict)')
                  : ''),
        ),
    ]);
  }

  // ==========================================
  // BUILD CURRENT STEP
  // ==========================================

  Widget buildCurrentStep() {
    switch (currentStep) {
      // Step 1: Car / Motorcycle seating
      case 0:
        return buildVehicleSeatsStep();

      // Step 2: Travel details
      case 1:
        return Column(
          children: [
            buildTripModeCard(),

            if (tripMode == 'Scheduled') ...[
              const SizedBox(height: 16),

              buildDepartureCard(),
            ],

            const SizedBox(height: 16),

            buildRequirementsCard(),
          ],
        );

      // Step 3: Preferences
      case 2:
        return Column(
          children: [
            buildFlexibilityCard(),

            const SizedBox(height: 16),

            buildPreferencesCard(),
          ],
        );

      // Step 4: Review
      case 3:
        return buildReviewCard();

      default:
        return const SizedBox.shrink();
    }
  }

  // ==========================================
  // SUCCESS CARD
  // ==========================================

  Widget buildCreatedTripCard() {
    final plan = createdTripPlan!;

    return sectionCard('Trip Plan Created', [
      const Center(
        child: Icon(Icons.check_circle_outline, size: 72, color: Colors.green),
      ),

      const SizedBox(height: 16),

      const Center(
        child: Text(
          'Your trip is ready!',

          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),

      const SizedBox(height: 20),

      reviewDetail(
        icon: Icons.confirmation_number_outlined,

        title: 'Trip ID',

        value: '#${plan['tripPlanId']}',
      ),

      const Divider(),

      reviewDetail(
        icon: Icons.event_seat,

        title: 'Required Seats',

        value: '${plan['requiredSeats']}',
      ),

      const Divider(),

      reviewDetail(
        icon: Icons.access_time,

        title: 'Trip Mode',

        value: '${plan['tripMode']}',
      ),

      const Divider(),

      reviewDetail(
        icon: Icons.info_outline,

        title: 'Plan Status',

        value: '${plan['planStatus']}',
      ),

      const SizedBox(height: 12),

      const Text(
        'Your trip plan has been saved. '
        'No passenger seat has been reserved yet.',

        style: TextStyle(fontSize: 13, color: AppColors.grey),
      ),

      const SizedBox(height: 20),
      if (tripMode == 'Scheduled')
        AppButton(
          title: 'Find Matching Rides',
          height: 54,
          borderRadius: 12,
          onPressed: isCreatingTrip ? null : openMatchingRides,
        ),

      const SizedBox(height: 12),
      AppButton(
        title: 'Back to Home',

        height: 52,

        borderRadius: 12,

        onPressed: goBack,
      ),
    ]);
  }

  // ==========================================
  // UNCERTAIN CREATION CARD
  // ==========================================

  Widget buildUncertainCard() {
    return sectionCard('Check Trip Status', [
      const Icon(Icons.info_outline, color: AppColors.orange, size: 40),

      const SizedBox(height: 14),

      const Text(
        'Your trip may have been saved. '
        'Check your saved plans before '
        'creating another trip.',
      ),

      const SizedBox(height: 16),

      AppButton(
        title: 'Check Saved Trips',

        height: 52,

        isLoading: isCheckingTrips,

        onPressed: isCheckingTrips ? null : checkSavedTrips,
      ),
    ]);
  }

  // ==========================================
  // STICKY BOTTOM PANEL
  // ==========================================

  Widget buildBottomPanel() {
    return SafeArea(
      top: false,

      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

        decoration: const BoxDecoration(
          color: Colors.white,

          border: Border(top: BorderSide(color: AppColors.border)),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            // Skip option sirf vehicle and seats par
            if (currentStep == 0)
              TextButton(
                onPressed: skipSeatSelection,

                child: const Text(
                  'Skip — Continue with 1 seat',

                  style: TextStyle(color: AppColors.grey),
                ),
              ),

            AppButton(
              title: currentStep == 0
                  ? 'Continue with $requiredSeats '
                        '${requiredSeats == 1 ? 'seat' : 'seats'}'
                  : currentStep == 3
                  ? 'Create Trip Plan'
                  : 'Continue',

              height: 54,

              borderRadius: 12,

              isLoading: isCreatingTrip,

              loadingText: 'Creating trip...',

              onPressed: isCreatingTrip
                  ? null
                  : currentStep == 3
                  ? createTripPlan
                  : nextStep,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (sessionInvalid) {
      return Scaffold(
        appBar: AppBar(title: const Text('Plan Your Trip')),

        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),

            child: Text(
              'Session unavailable. '
              'Please reopen trip planning.',

              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (checkingSession) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.orange)),
      );
    }
    if (isCreatingTrip) {
      return const PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: Color(0xFFF6F4F0),
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        color: Color(0xFFE86A2A),
                        strokeWidth: 4,
                      ),
                    ),
                    SizedBox(height: 28),
                    Text(
                      'Creating your plan',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Preparing your journey and travel preferences.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF77716B), fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    final finished = createdTripPlan != null || creationUncertain;

    return PopScope(
      canPop:
          !isCreatingTrip && !isCheckingTrips && (currentStep == 0 || finished),

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop &&
            !isCreatingTrip &&
            !isCheckingTrips &&
            !finished &&
            currentStep > 0) {
          changeStep(currentStep - 1);
        }
      },

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,

          elevation: 0,

          automaticallyImplyLeading: false,

          leading: IconButton(
            onPressed: isCreatingTrip || isCheckingTrips ? null : goBack,

            icon: const Icon(Icons.arrow_back),
          ),

          title: const Text('Plan Your Trip'),
        ),

        body: SafeArea(
          child: AbsorbPointer(
            absorbing: isCreatingTrip,

            child: ListView(
              controller: scrollController,

              padding: const EdgeInsets.all(20),

              children: [
                if (createdTripPlan != null) ...[
                  buildJourneyCard(),

                  const SizedBox(height: 16),

                  buildCreatedTripCard(),
                ] else if (creationUncertain) ...[
                  buildUncertainCard(),
                ] else ...[
                  buildStepIndicator(),

                  const SizedBox(height: 20),

                  buildJourneyCard(),

                  const SizedBox(height: 16),

                  buildCurrentStep(),
                ],
              ],
            ),
          ),
        ),

        bottomNavigationBar: finished ? null : buildBottomPanel(),
      ),
    );
  }
}
