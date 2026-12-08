import 'package:fyp/widgets/journey_preference_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/models/group_ride_plan.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/Screens/Driver/driverridereview.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverDeparturePreferencesScreen extends StatefulWidget {
  // =====================================
  // PREVIOUS SCREENS KA DATA
  // =====================================

  // Previous screen ki authenticated session
  final String expectedSessionId;
  final GroupRidePlan? groupPlan;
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
    this.groupPlan,
    required this.expectedSessionId,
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

  // Personal ride default Public; schedule default GroupOnly.
  late String visibility = widget.groupPlan == null ? 'Public' : 'GroupOnly';
  int? selectedGroupId;
  String? selectedGroupName;
  bool openingVisibility = false;

  late final groupService = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );

  // Schedule ka group change nahi hoga, sirf audience change ho sakti hai.
  int? get rideGroupId =>
      widget.groupPlan?.groupId ??
      (visibility == 'Public' ? null : selectedGroupId);

  String? get rideGroupName =>
      widget.groupPlan?.groupName ??
      (visibility == 'Public' ? null : selectedGroupName);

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

  // Preferences section shuru mein band rakho.
  bool preferencesExpanded = false;

  bool isLoading = true;
  bool openingNext = false;

  String? errorMessage;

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
    // Group schedule ka exact UTC time preserve karo.
    if (widget.groupPlan != null) return widget.groupPlan!.departureUtc;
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

  // =====================================
  // CONTINUE VALIDATION
  // =====================================

  bool get canContinue {
    if (isLoading || openingNext || openingVisibility || errorMessage != null) {
      return false;
    }

    if (visibility != 'Public' && rideGroupId == null) {
      return false;
    }

    final luggage = luggageCapacity;

    if (luggage == null || luggage < 0 || luggage > 32767) {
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

  // Account change ho jaye toh purana draft continue nahi karna.
  Future<void> verifyPlanningSession() async {
    final id = await session.getSessionId();
    if (id == null || id != widget.expectedSessionId) {
      throw SessionChangedException();
    }
  }

  Future<void> loadPreferences() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;

      errorMessage = null;
      preferences = [];
      selectedValues = {};
      compromiseValues = {};
    });

    try {
      await verifyPlanningSession();
      if (!mounted) return;
      final result = await profileService.getDriverJourneyPreferences();
      await verifyPlanningSession();
      final availablePreferences = JourneyPreferences.validateCatalog(result);
      final values = <int, bool?>{};
      final compromises = <int, bool>{};
      for (final preference in availablePreferences) {
        final id = preference['preferenceId'] as int;
        // Saved preference ko current ride ki initial value banao.
        values[id] = preference['booleanValue'] as bool?;
        compromises[id] = false;
      }

      if (!mounted) return;

      setState(() {
        preferences = availablePreferences;

        selectedValues = values;

        compromiseValues = compromises;

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;

        errorMessage = e is SessionChangedException
            ? 'Session changed. Please reopen ride planning.'
            : 'Unable to load journey preferences.';
      });
    }
  }

  // =====================================
  // CHANGE RIDE MODE
  // =====================================

  void selectRideMode(String mode) {
    if (widget.groupPlan != null) return;
    setState(() {
      rideMode = mode;
    });
  }

  // =====================================
  // SELECT DEPARTURE DATE
  // =====================================

  Future<void> selectDate() async {
    if (widget.groupPlan != null) return;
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
    if (widget.groupPlan != null) return;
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

  // PKT clock show karo, lekin API ko original UTC timestamp jayega.
  Widget buildGroupDeparture() {
    final plan = widget.groupPlan!;
    final pkt = plan.departureUtc.toUtc().add(const Duration(hours: 5));
    final date = MaterialLocalizations.of(context).formatMediumDate(pkt);
    final time = TimeOfDay(hour: pkt.hour, minute: pkt.minute).format(context);
    return sectionCard(
      children: [
        sectionTitle('Group departure'),
        const SizedBox(height: 12),
        summaryRow('Group', plan.groupName),
        summaryRow('Ride mode', 'Scheduled'),
        summaryRow('Departure', '$date, $time PKT'),
        const SizedBox(height: 8),
        const Text(
          'Departure is fixed by the selected schedule.',
          style: TextStyle(color: AppColors.grey),
        ),
        if (!plan.departureUtc.isAfter(DateTime.now().toUtc()))
          const Text(
            'This departure has passed. Go back and select another date.',
            style: TextStyle(color: Colors.redAccent),
          ),
      ],
    );
  }

  // Backend ko exact strings bhejni hain, UI mein friendly labels dikhane hain.
  String visibilityLabel(String value) {
    if (value == 'GroupOnly') return 'Group Only';
    if (value == 'GroupFirst') return 'Group First';
    return 'Public';
  }

  String visibilityDescription(String value) {
    if (value == 'GroupOnly') {
      return 'Only active members of the selected group can find this ride.';
    }
    if (value == 'GroupFirst') {
      return 'Group members have priority for 30 minutes after publication. '
          'Then other eligible riders can request available seats.';
    }
    return 'All compatible HumRah riders can discover and request this ride.';
  }

  // Figma ke visibility bottom sheet ka simple StatefulBuilder version.
  Future<void> chooseVisibility() async {
    if (openingVisibility || openingNext || isLoading || errorMessage != null) {
      return;
    }
    setState(() => openingVisibility = true);
    try {
      await verifyPlanningSession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final plan = widget.groupPlan;
      final groups = <int, String>{};
      String? lookupError;
      if (plan == null) {
        // Sirf logged-in user ke active groups; koi public user directory nahi.
        try {
          final rows = await groupService.getMyGroups();
          for (final row in rows) {
            final id = row['groupId'];
            final name = row['groupName'];
            if (id is int &&
                id > 0 &&
                name is String &&
                name.trim().isNotEmpty &&
                row['isActive'] == true) {
              groups[id] = name;
            }
          }
        } on SessionChangedException {
          rethrow;
        } catch (_) {
          lookupError = 'Could not load groups. Public is still available.';
        }
      }
      await verifyPlanningSession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      String draftVisibility = visibility;
      int? draftGroupId = plan?.groupId ?? selectedGroupId;
      if (plan == null && !groups.containsKey(draftGroupId)) {
        draftGroupId = null;
      }

      final result = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, updateSheet) {
              final needsGroup = plan == null && draftVisibility != 'Public';
              final valid = !needsGroup || groups.containsKey(draftGroupId);
              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle('Who can see this ride?'),
                      const SizedBox(height: 12),
                      for (final option in [
                        'Public',
                        'GroupOnly',
                        'GroupFirst',
                      ]) ...[
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () =>
                              updateSheet(() => draftVisibility = option),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: draftVisibility == option
                                  ? const Color(0xFFFFF0E4)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: draftVisibility == option
                                    ? AppColors.orange
                                    : AppColors.border,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  draftVisibility == option
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: AppColors.orange,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        visibilityLabel(option),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        visibilityDescription(option),
                                        style: const TextStyle(
                                          color: AppColors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (plan != null)
                        Text(
                          'Regular Group: ${plan.groupName} (fixed by schedule)',
                        ),
                      if (lookupError != null)
                        Text(
                          lookupError,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      if (needsGroup) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Regular Group',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (groups.isEmpty)
                          const Text(
                            'No active groups available. Select Public or return to Groups.',
                          )
                        else
                          DropdownButton<int>(
                            isExpanded: true,
                            value: draftGroupId,
                            hint: const Text('Select a group'),
                            items: groups.entries
                                .map(
                                  (entry) => DropdownMenuItem<int>(
                                    value: entry.key,
                                    child: Text(
                                      entry.value,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (id) =>
                                updateSheet(() => draftGroupId = id),
                          ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.orange,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: !valid
                                  ? null
                                  : () {
                                      Navigator.pop(
                                        sheetContext,
                                        <String, dynamic>{
                                          'visibility': draftVisibility,
                                          'groupId':
                                              plan?.groupId ??
                                              (draftVisibility == 'Public'
                                                  ? null
                                                  : draftGroupId),
                                          'groupName':
                                              plan?.groupName ??
                                              (draftVisibility == 'Public'
                                                  ? null
                                                  : groups[draftGroupId]),
                                        },
                                      );
                                    },
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
      if (!mounted) return;
      await verifyPlanningSession();
      if (!mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          result == null) {
        return;
      }
      setState(() {
        visibility = result['visibility'] as String;
        selectedGroupId = result['groupId'] as int?;
        selectedGroupName = result['groupName'] as String?;
      });
    } on SessionChangedException {
      if (!mounted) return;
      setState(() {
        preferences = [];
        selectedValues = {};
        compromiseValues = {};
        selectedGroupId = null;
        selectedGroupName = null;
        errorMessage = 'Session changed. Please reopen ride planning.';
      });
    } catch (_) {
      if (mounted) showMessage('Unable to change ride visibility.');
    } finally {
      if (mounted) setState(() => openingVisibility = false);
    }
  }

  Widget buildVisibilityCard() {
    return sectionCard(
      children: [
        sectionTitle('Ride visibility'),
        const SizedBox(height: 10),
        summaryRow('Audience', visibilityLabel(visibility)),
        if (rideGroupName != null) summaryRow('Regular Group', rideGroupName!),
        Text(
          visibilityDescription(visibility),
          style: const TextStyle(color: AppColors.grey, fontSize: 12),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed:
              openingVisibility ||
                  openingNext ||
                  isLoading ||
                  errorMessage != null
              ? null
              : chooseVisibility,
          icon: const Icon(Icons.visibility_outlined),
          label: Text(openingVisibility ? 'Opening...' : 'Change visibility'),
        ),
      ],
    );
  }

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
    return JourneyPreferences.title({'preferenceCode': code});
  }

  Widget preferenceCard(Map<String, dynamic> preference) {
    final id = preference['preferenceId'] as int;
    return JourneyPreferenceOptions(
      preference: preference,
      value: selectedValues[id],
      allowCompromise: compromiseValues[id] ?? false,
      isDriver: true,
      onChanged: (value) {
        setState(() {
          selectedValues[id] = value;
          if (value == null || JourneyPreferences.isAc(preference)) {
            compromiseValues[id] = false;
          }
        });
      },
      onCompromiseChanged: (value) {
        setState(() {
          compromiseValues[id] = value;
        });
      },
    );
  }

  // =====================================
  // JOURNEY PREFERENCES SECTION
  // =====================================

  Widget buildPreferencesCard() {
    // True aur false dono selected preferences hain; null optional hai.
    final selectedCount = selectedValues.values
        .where((value) => value != null)
        .length;

    // Loading aur error ko collapsed summary ke peeche hide nahi karna.
    if (isLoading || errorMessage != null) {
      return sectionCard(
        children: [
          sectionTitle('Ride preferences'),
          const SizedBox(height: 12),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            )
          else ...[
            Text(
              errorMessage!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
            TextButton(onPressed: loadPreferences, child: const Text('Retry')),
          ],
        ],
      );
    }

    return sectionCard(
      children: [
        // Sirf section ka display change karo; selected values preserve rahengi.
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.tune, color: AppColors.orange),
          title: sectionTitle('Ride preferences'),
          subtitle: Text(
            selectedCount == 0
                ? 'No specific preferences selected'
                : '$selectedCount of ${preferences.length} preferences selected',
            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
          trailing: Icon(
            preferencesExpanded ? Icons.expand_less : Icons.expand_more,
            color: AppColors.orange,
          ),
          onTap: () {
            setState(() {
              preferencesExpanded = !preferencesExpanded;
            });
          },
        ),
        if (preferencesExpanded) ...[
          const Divider(),
          const Text(
            'These preferences apply to this ride only.',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),
          const SizedBox(height: 18),
          // Existing preference widget aur compromise rules reuse karo.
          for (final preference in preferences) preferenceCard(preference),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                setState(() {
                  preferencesExpanded = false;
                });
              },
              child: const Text('Done'),
            ),
          ),
        ],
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
      // Public personal ride mein groupId nahi; schedule ka group hamesha preserve.
      'visibility': visibility,
      if (rideGroupId != null) 'groupId': rideGroupId,
      if (widget.groupPlan != null)
        'groupScheduleId': widget.groupPlan!.scheduleId,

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

    setState(() {
      openingNext = true;
    });

    try {
      await verifyPlanningSession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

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
              expectedSessionId: widget.expectedSessionId,
              rideData: rideData,
              groupName: rideGroupName,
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

      if (!mounted) return;
      await verifyPlanningSession();

      // Review screen se true aaye to current screen close karo
      if (mounted &&
          closeJourney == true &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      if (e is SessionChangedException) {
        setState(() {
          preferences = [];
          selectedValues = {};
          compromiseValues = {};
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
                  HumRahTopBar.openSafetyCentre(context);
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

                    if (widget.groupPlan == null)
                      buildRideMode()
                    else
                      buildGroupDeparture(),

                    const SizedBox(height: 16),

                    // Instant mode mein date/time hide karo
                    if (widget.groupPlan == null &&
                        rideMode == 'Scheduled') ...[
                      buildDepartureCard(),

                      const SizedBox(height: 16),
                    ],

                    buildVisibilityCard(),

                    const SizedBox(height: 16),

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
