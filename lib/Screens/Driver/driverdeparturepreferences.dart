import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/stopover.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/Screens/Driver/driverridereview.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverDeparturePreferencesScreen extends StatefulWidget {
  // =====================================
  // PREVIOUS SCREENS KA DATA
  // =====================================

  final String pickupText;
  final String destinationText;

  final LatLng pickupPoint;
  final LatLng destinationPoint;

  final List<Stopover> stopovers;

  final RouteOption selectedRoute;

  final int baselineRouteIndex;

  final double detourToleranceKm;

  final int vehicleId;

  final int availableSeats;

  final String vehicleName;

  const DriverDeparturePreferencesScreen({
    super.key,
    required this.pickupText,
    required this.destinationText,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.stopovers,
    required this.selectedRoute,
    required this.baselineRouteIndex,
    required this.detourToleranceKm,
    required this.vehicleId,
    required this.availableSeats,
    required this.vehicleName,
  });

  @override
  State<DriverDeparturePreferencesScreen> createState() =>
      _DriverDeparturePreferencesScreenState();
}

class _DriverDeparturePreferencesScreenState
    extends State<DriverDeparturePreferencesScreen> {
  // =====================================
  // API SERVICES
  // =====================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // =====================================
  // DEPARTURE STATE
  // =====================================

  String rideMode = 'Scheduled';

  DateTime? departureDate;

  TimeOfDay? departureTime;

  // Driver luggage capacity enter karega
  final luggageController = TextEditingController(text: '0');

  // =====================================
  // PREFERENCES STATE
  // =====================================

  List<Map<String, dynamic>> preferences = [];

  // Key database preference ID hai
  // Value driver ki selected Boolean preference hai
  Map<int, bool?> selectedValues = {};

  // Har preference ka compromise option
  Map<int, bool> compromiseValues = {};

  bool isLoading = true;

  String? errorMessage;

  // Backend ke known preference codes
  final allowedCodes = [
    'JOURNEY_SMOKING_ALLOWED',
    'DRIVER_MUSIC_ALLOWED',
    'DRIVER_PETS_ALLOWED',
  ];

  // =====================================
  // INITIALIZATION
  // =====================================

  @override
  void initState() {
    super.initState();

    loadPreferences();
  }

  @override
  void dispose() {
    luggageController.dispose();

    api.close();

    super.dispose();
  }

  // =====================================
  // GETTERS
  // =====================================

  int? get luggageCapacity {
    return int.tryParse(luggageController.text.trim());
  }

  // Date aur time ko aik DateTime mein combine karo
  DateTime? get scheduledDeparture {
    if (departureDate == null || departureTime == null) {
      return null;
    }

    return DateTime(
      departureDate!.year,
      departureDate!.month,
      departureDate!.day,
      departureTime!.hour,
      departureTime!.minute,
    );
  }

  // Smoking preference ki actual database ID
  int? get smokingPreferenceId {
    for (final preference in preferences) {
      if (preference['preferenceCode'] == 'JOURNEY_SMOKING_ALLOWED') {
        return preference['preferenceId'] as int;
      }
    }

    return null;
  }

  // =====================================
  // CONTINUE VALIDATION
  // =====================================

  bool get canContinue {
    if (isLoading || errorMessage != null) {
      return false;
    }

    final luggage = luggageCapacity;

    if (luggage == null || luggage < 0 || luggage > 32767) {
      return false;
    }

    // Smoking preference mandatory hai
    final smokingId = smokingPreferenceId;

    if (smokingId == null || selectedValues[smokingId] == null) {
      return false;
    }

    // Instant departure backend calculate karega
    if (rideMode == 'Instant') {
      return true;
    }

    // Scheduled departure future mein honi chahiye
    final departure = scheduledDeparture;

    return departure != null && departure.isAfter(DateTime.now());
  }

  // =====================================
  // LOAD ACTUAL PREFERENCES
  // =====================================

  Future<void> loadPreferences() async {
    setState(() {
      isLoading = true;

      errorMessage = null;
    });

    try {
      final result = await profileService.getDriverJourneyPreferences();
      final List<Map<String, dynamic>> availablePreferences = [];

      final Map<int, bool?> values = {};

      final Map<int, bool> compromises = {};

      for (final preference in result) {
        final code = preference['preferenceCode'];

        final id = preference['preferenceId'];

        final type = preference['valueType'];

        // Sirf required Boolean preferences use karo
        if (!allowedCodes.contains(code) ||
            type != 'Boolean' ||
            id is! int ||
            id <= 0 ||
            values.containsKey(id)) {
          continue;
        }

        availablePreferences.add(preference);

        // Saved profile preference initial value hogi
        final savedValue = preference['booleanValue'];

        values[id] = savedValue is bool ? savedValue : null;

        // Default strict preference
        compromises[id] = false;
      }

      if (!mounted) return;

      setState(() {
        preferences = availablePreferences;

        selectedValues = values;

        compromiseValues = compromises;

        isLoading = false;

        // Missing definition par guessed ID use nahi karni
        if (smokingPreferenceId == null) {
          errorMessage = 'Required smoking preference is unavailable.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;

        errorMessage = 'Unable to load journey preferences.';
      });
    }
  }

  // =====================================
  // CHANGE RIDE MODE
  // =====================================

  void selectRideMode(String mode) {
    setState(() {
      rideMode = mode;
    });
  }

  // =====================================
  // SELECT DEPARTURE DATE
  // =====================================

  Future<void> selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final initialDate = departureDate != null && !departureDate!.isBefore(today)
        ? departureDate!
        : today;

    final selected = await showDatePicker(
      context: context,

      initialDate: initialDate,

      firstDate: today,

      lastDate: DateTime(2100),
    );

    if (!mounted || selected == null) return;

    setState(() {
      departureDate = selected;
    });
  }

  // =====================================
  // SELECT DEPARTURE TIME
  // =====================================

  Future<void> selectTime() async {
    final selected = await showTimePicker(
      context: context,

      initialTime:
          departureTime ??
          TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1))),
    );

    if (!mounted || selected == null) return;

    setState(() {
      departureTime = selected;
    });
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
  // COMMON CARD DESIGN
  // =====================================

  Widget sectionCard({required List<Widget> children}) {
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

        children: children,
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,

      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.black,
      ),
    );
  }

  // =====================================
  // RIDE MODE OPTION
  // =====================================

  Widget modeCard({
    required String mode,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final isSelected = rideMode == mode;

    return InkWell(
      onTap: () {
        selectRideMode(mode);
      },

      borderRadius: BorderRadius.circular(12),

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF0E4) : Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: isSelected ? AppColors.orange : AppColors.border,

            width: isSelected ? 2 : 1,
          ),
        ),

        child: Row(
          children: [
            Icon(icon, color: AppColors.orange, size: 28),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    description,

                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),

            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,

              color: isSelected ? AppColors.orange : AppColors.grey,
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // RIDE MODE SECTION
  // =====================================

  Widget buildRideMode() {
    return sectionCard(
      children: [
        sectionTitle('Ride type'),

        const SizedBox(height: 12),

        modeCard(
          mode: 'Instant',

          title: 'Leave soon',

          description: 'Offer a ride for an upcoming departure.',

          icon: Icons.bolt_outlined,
        ),

        const SizedBox(height: 10),

        modeCard(
          mode: 'Scheduled',

          title: 'Schedule a ride',

          description: 'Choose your departure date and time.',

          icon: Icons.calendar_month_outlined,
        ),

        if (rideMode == 'Instant') ...[
          const SizedBox(height: 14),

          const Text(
            'Your departure time will be calculated '
            'by the server when you publish the ride.',

            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ],
    );
  }

  // =====================================
  // DEPARTURE DATE AND TIME
  // =====================================

  Widget buildDepartureCard() {
    final dateText = departureDate == null
        ? 'Select date'
        : MaterialLocalizations.of(context).formatMediumDate(departureDate!);

    final timeText = departureTime == null
        ? 'Select time'
        : departureTime!.format(context);

    final departure = scheduledDeparture;

    final isPast = departure != null && !departure.isAfter(DateTime.now());

    return sectionCard(
      children: [
        sectionTitle('Departure'),

        const SizedBox(height: 12),

        ListTile(
          contentPadding: EdgeInsets.zero,

          leading: const Icon(
            Icons.calendar_today_outlined,
            color: AppColors.orange,
          ),

          title: const Text('Departure date'),

          subtitle: Text(dateText),

          trailing: const Icon(Icons.chevron_right),

          onTap: selectDate,
        ),

        const Divider(),

        ListTile(
          contentPadding: EdgeInsets.zero,

          leading: const Icon(Icons.access_time, color: AppColors.orange),

          title: const Text('Departure time'),

          subtitle: Text(timeText),

          trailing: const Icon(Icons.chevron_right),

          onTap: selectTime,
        ),

        if (isPast)
          const Padding(
            padding: EdgeInsets.only(top: 8),

            child: Text(
              'Please select a future departure time.',

              style: TextStyle(fontSize: 12, color: Colors.redAccent),
            ),
          ),
      ],
    );
  }

  // =====================================
  // LUGGAGE CAPACITY
  // =====================================

  void changeLuggage(int change) {
    final current = luggageCapacity ?? 0;

    final updated = current + change;

    if (updated < 0 || updated > 32767) {
      return;
    }

    setState(() {
      luggageController.text = updated.toString();
    });
  }

  Widget buildLuggageCard() {
    final luggage = luggageCapacity;

    return sectionCard(
      children: [
        sectionTitle('Luggage capacity'),

        const SizedBox(height: 8),

        const Text(
          'How many passenger luggage bags '
          'can you accommodate?',

          style: TextStyle(fontSize: 13, color: AppColors.grey),
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            const Icon(
              Icons.luggage_outlined,

              color: AppColors.orange,

              size: 32,
            ),

            const SizedBox(width: 12),

            const Expanded(child: Text('Total bags')),

            IconButton(
              onPressed: luggage != null && luggage > 0
                  ? () {
                      changeLuggage(-1);
                    }
                  : null,

              icon: const Icon(Icons.remove_circle_outline),
            ),

            SizedBox(
              width: 65,

              child: TextField(
                controller: luggageController,

                textAlign: TextAlign.center,

                keyboardType: TextInputType.number,

                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,

                  LengthLimitingTextInputFormatter(5),
                ],

                decoration: const InputDecoration(
                  isDense: true,

                  border: OutlineInputBorder(),
                ),

                onChanged: (_) {
                  setState(() {});
                },
              ),
            ),

            IconButton(
              onPressed: luggage != null && luggage < 32767
                  ? () {
                      changeLuggage(1);
                    }
                  : null,

              icon: const Icon(
                Icons.add_circle_outline,
                color: AppColors.orange,
              ),
            ),
          ],
        ),

        if (luggage == null || luggage > 32767)
          const Padding(
            padding: EdgeInsets.only(top: 8),

            child: Text(
              'Enter a valid luggage capacity.',

              style: TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ),
      ],
    );
  }

  // =====================================
  // PREFERENCE LABEL
  // =====================================

  String preferenceTitle(String code) {
    if (code == 'JOURNEY_SMOKING_ALLOWED') {
      return 'Smoking';
    }

    if (code == 'DRIVER_MUSIC_ALLOWED') {
      return 'Music';
    }

    if (code == 'DRIVER_PETS_ALLOWED') {
      return 'Pets';
    }

    return 'Preference';
  }

  // =====================================
  // INDIVIDUAL PREFERENCE
  // =====================================

  Widget preferenceCard(Map<String, dynamic> preference) {
    final int id = preference['preferenceId'];

    final String code = preference['preferenceCode'];

    final bool? value = selectedValues[id];

    final isSmoking = code == 'JOURNEY_SMOKING_ALLOWED';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                preferenceTitle(code),

                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),

            if (isSmoking)
              const Text(
                'Required',

                style: TextStyle(fontSize: 11, color: AppColors.orange),
              ),
          ],
        ),

        const SizedBox(height: 10),

        Wrap(
          spacing: 8,

          runSpacing: 8,

          children: [
            ChoiceChip(
              label: const Text('Allowed'),

              selected: value == true,

              selectedColor: const Color(0xFFFFE4CE),

              onSelected: (_) {
                setState(() {
                  selectedValues[id] = true;
                });
              },
            ),

            ChoiceChip(
              label: const Text('Not allowed'),

              selected: value == false,

              selectedColor: const Color(0xFFFFE4CE),

              onSelected: (_) {
                setState(() {
                  selectedValues[id] = false;
                });
              },
            ),

            // Smoking mandatory hai isliye optional nahi
            if (!isSmoking)
              ChoiceChip(
                label: const Text('No preference'),

                selected: value == null,

                selectedColor: const Color(0xFFFFE4CE),

                onSelected: (_) {
                  setState(() {
                    selectedValues[id] = null;

                    compromiseValues[id] = false;
                  });
                },
              ),
          ],
        ),

        // Compromise sirf selected preference par apply hoga
        if (value != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,

            title: const Text(
              'Allow compromise',

              style: TextStyle(fontSize: 13),
            ),

            subtitle: const Text(
              'Consider compatible riders with '
              'different preferences.',

              style: TextStyle(fontSize: 11),
            ),

            value: compromiseValues[id] ?? false,

            activeColor: AppColors.orange,

            onChanged: (selected) {
              setState(() {
                compromiseValues[id] = selected;
              });
            },
          ),

        const Divider(),

        const SizedBox(height: 10),
      ],
    );
  }

  // =====================================
  // JOURNEY PREFERENCES SECTION
  // =====================================

  Widget buildPreferencesCard() {
    return sectionCard(
      children: [
        sectionTitle('Ride preferences'),

        const SizedBox(height: 8),

        const Text(
          'These preferences apply to this ride only.',

          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 18),

        if (isLoading)
          const Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          )
        else if (errorMessage != null) ...[
          Text(
            errorMessage!,

            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
          ),

          TextButton(onPressed: loadPreferences, child: const Text('Retry')),
        ] else
          for (final preference in preferences) preferenceCard(preference),
      ],
    );
  }

  // =====================================
  // JOURNEY SUMMARY
  // =====================================

  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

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
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildJourneySummary() {
    return sectionCard(
      children: [
        sectionTitle('Journey summary'),

        const SizedBox(height: 12),

        summaryRow('Pickup', widget.pickupText),

        summaryRow('Destination', widget.destinationText),

        summaryRow('Vehicle', widget.vehicleName),

        summaryRow('Available seats', '${widget.availableSeats}'),

        summaryRow('Stopovers', '${widget.stopovers.length}'),

        summaryRow(
          'Distance',
          '${widget.selectedRoute.distanceKm.toStringAsFixed(1)} km',
        ),

        summaryRow(
          'Estimated duration',
          '${widget.selectedRoute.durationMinutes.round()} min',
        ),

        summaryRow(
          'Allowed detour',
          '${widget.detourToleranceKm.toStringAsFixed(2)} km',
        ),
      ],
    );
  }

  // =====================================
  // PREPARE JOURNEY PREFERENCES
  // =====================================

  List<Map<String, dynamic>> buildPreferenceData() {
    final List<Map<String, dynamic>> result = [];

    for (final preference in preferences) {
      final int id = preference['preferenceId'];

      final bool? value = selectedValues[id];

      // Optional unset preferences send nahi karni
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

  // =====================================
  // CONVERT COORDINATES INTO JSON
  // =====================================

  Map<String, dynamic> coordinateToJson(LatLng point) {
    return {'latitude': point.latitude, 'longitude': point.longitude};
  }

  // =====================================
  // PREPARE COMPLETE RIDE REQUEST
  // =====================================

  Map<String, dynamic> buildRideData() {
    return {
      'visibility': 'Public',

      'vehicleId': widget.vehicleId,

      'origin': widget.pickupText,

      'destination': widget.destinationText,

      'pickup': coordinateToJson(widget.pickupPoint),

      'dropOff': coordinateToJson(widget.destinationPoint),

      'baselineRouteIndex': widget.baselineRouteIndex,

      'selectedRouteIndex': widget.selectedRoute.routeIndex,

      'rideMode': rideMode,

      // Backend geometry longitude, latitude format mein hai
      'selectedRouteCoordinates': widget.selectedRoute.coordinates.map((point) {
        return [point.longitude, point.latitude];
      }).toList(),

      'stopovers': widget.stopovers.map((stop) {
        return {
          'locationName': stop.name,

          'location': coordinateToJson(stop.point),
        };
      }).toList(),

      // Scheduled time UTC mein send karo
      // Instant time backend khud calculate karega
      'departureTime': rideMode == 'Scheduled'
          ? scheduledDeparture!.toUtc().toIso8601String()
          : null,

      'availableSeats': widget.availableSeats,

      'luggageCapacity': luggageCapacity!,

      'detourToleranceKm': widget.detourToleranceKm,

      'preferences': buildPreferenceData(),
    };
  }

  // =====================================
  // CONTINUE
  // =====================================

  Future<void> continueJourney() async {
    if (!canContinue) {
      showMessage('Please check departure and ride preferences.');

      return;
    }

    // Complete backend request prepare karo
    final rideData = buildRideData();

    // Preference IDs ke against display names
    final Map<int, String> preferenceNames = {};

    for (final preference in preferences) {
      final int id = preference['preferenceId'];

      final String code = preference['preferenceCode'];

      preferenceNames[id] = preferenceTitle(code);
    }

    final closeJourney = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) {
          return DriverRideReviewScreen(
            rideData: rideData,
            vehicleName: widget.vehicleName,
            selectedRoute: widget.selectedRoute,
            pickupPoint: widget.pickupPoint,
            destinationPoint: widget.destinationPoint,
            stopovers: List<Stopover>.of(widget.stopovers),
            preferenceNames: preferenceNames,
          );
        },
      ),
    );

    // Review screen se true aaye to current screen close karo
    if (mounted &&
        closeJourney == true &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context, true);
    }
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
            // Fixed custom navbar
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

            // Scrollable screen content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Departure & Preferences',

                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Set your departure and '
                      'passenger preferences.',

                      style: TextStyle(color: AppColors.grey, fontSize: 13),
                    ),

                    const SizedBox(height: 24),

                    buildRideMode(),

                    const SizedBox(height: 16),

                    // Instant mode mein date/time hide karo
                    if (rideMode == 'Scheduled') ...[
                      buildDepartureCard(),

                      const SizedBox(height: 16),
                    ],

                    buildLuggageCard(),

                    const SizedBox(height: 16),

                    buildPreferencesCard(),

                    const SizedBox(height: 16),

                    buildJourneySummary(),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Fixed Continue button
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
