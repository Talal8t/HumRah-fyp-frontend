import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'driverroutestopover.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp/Screens/Driver/driver_review_publish.dart';

import 'package:fyp/models/ride_draft.dart';
import 'package:fyp/models/ride_details_configuration.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRideDetailsScreen extends StatefulWidget {
  final RideDraft draft;

  // Next Review & Publish screen ka callback
  final ValueChanged<RideDraft>? onReview;

  const DriverRideDetailsScreen({
    super.key,
    required this.draft,
    this.onReview,
  });

  @override
  State<DriverRideDetailsScreen> createState() =>
      _DriverRideDetailsScreenState();
}

class _DriverRideDetailsScreenState extends State<DriverRideDetailsScreen> {
  late RideDraft _draft = widget.draft;

  Future<void> _editRoute() async {
    final result = await editDriverRoute(context, _draft);
    if (!mounted || result == null) return;
    setState(() => _draft = result);
  }

  DepartureMode _departureMode = DepartureMode.leaveNow;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  RideVisibility _visibility = RideVisibility.public;

  // Filhal sample group. Backend group API
  // connect hone par real group ID use hogi.
  static const String _demoGroupId = 'demo-saddar-biit-regulars';

  ConversationPreference _conversation = ConversationPreference.noPreference;

  bool _noSmoking = true;

  late final TextEditingController _noteController;

  // Whole-trip cost, passenger-seat cost nahi.
  double _journeyCostPkr = 0;

  // ===========================================
  // INITIALIZE PREVIOUS DRAFT VALUES
  // ===========================================

  @override
  void initState() {
    super.initState();

    final previous = _draft.rideDetails;

    _departureMode = previous?.departureMode ?? DepartureMode.leaveNow;

    final previousDate = previous?.scheduledDeparture;

    if (previousDate != null) {
      _selectedDate = DateTime(
        previousDate.year,
        previousDate.month,
        previousDate.day,
      );

      _selectedTime = TimeOfDay.fromDateTime(previousDate);
    }

    _visibility = previous?.visibility ?? RideVisibility.public;

    _conversation =
        previous?.conversation ?? ConversationPreference.noPreference;

    _noSmoking = previous?.noSmoking ?? true;

    _noteController = TextEditingController(text: previous?.riderNote ?? '');

    // IMPORTANT:
    // Ye sirf UI testing ke liye dummy
    // estimate hai, actual fare formula nahi.
    _journeyCostPkr =
        previous?.journeyCostPkr ??
        (_draft.selectedRoute.distanceKm * 55).round().toDouble();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // ===========================================
  // DEPARTURE DATE AND TIME
  // ===========================================

  DateTime? get _scheduledDeparture {
    if (_selectedDate == null || _selectedTime == null) {
      return null;
    }

    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  Future<void> _pickDepartureDate() async {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final initial = _selectedDate != null && !_selectedDate!.isBefore(today)
        ? _selectedDate!
        : today;

    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedDate = selected;
    });
  }

  Future<void> _pickDepartureTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedTime = selected;
    });
  }

  String get _dateLabel {
    if (_selectedDate == null) {
      return 'Select date';
    }

    return MaterialLocalizations.of(context).formatMediumDate(_selectedDate!);
  }

  String get _timeLabel {
    if (_selectedTime == null) {
      return 'Select time';
    }

    return MaterialLocalizations.of(context).formatTimeOfDay(_selectedTime!);
  }

  // ===========================================
  // JOURNEY COST EDITOR
  // ===========================================

  Future<void> _editJourneyCost() async {
    var amountText = _journeyCostPkr.toStringAsFixed(2);
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<double>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Journey Cost'),

          content: Form(
            key: formKey,

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Enter the estimated total cost '
                  'for your complete journey.',
                ),

                const SizedBox(height: 14),

                TextFormField(
                  initialValue: amountText,
                  onChanged: (value) => amountText = value,

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],

                  decoration: const InputDecoration(
                    labelText: 'Amount in PKR',
                    prefixText: 'PKR ',
                    border: OutlineInputBorder(),
                  ),

                  validator: (text) {
                    final value = double.tryParse(text ?? '');

                    if (value == null || !value.isFinite || value <= 0) {
                      return 'Enter a valid positive amount';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 10),

                const Text(
                  'This is the whole-trip estimate, '
                  'not a price per passenger.',
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) {
                  return;
                }

                Navigator.pop(dialogContext, double.parse(amountText));
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      _journeyCostPkr = result;
    });
  }

  // ===========================================
  // VISIBILITY PICKER
  // ===========================================

  Future<void> _chooseVisibility() async {
    final result = await showModalBottomSheet<RideVisibility>(
      context: context,
      showDragHandle: true,

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Text(
                  'Who can see this ride?',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                ListTile(
                  title: const Text('Public'),
                  subtitle: const Text(
                    'Eligible riders can discover '
                    'and request this ride.',
                  ),
                  trailing: _visibility == RideVisibility.public
                      ? const Icon(Icons.check_circle, color: AppColors.orange)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext, RideVisibility.public);
                  },
                ),

                ListTile(
                  title: const Text('Saddar ↔ BIIT Regulars'),
                  subtitle: const Text('Demo carpool group'),
                  trailing: _visibility == RideVisibility.group
                      ? const Icon(Icons.check_circle, color: AppColors.orange)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext, RideVisibility.group);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      _visibility = result;
    });
  }

  // ===========================================
  // FORM VALIDATION
  // ===========================================

  String? get _validationError {
    if (_draft.vehicleConfiguration == null) {
      return 'Complete Vehicle & Seats first.';
    }

    if (!_journeyCostPkr.isFinite || _journeyCostPkr <= 0) {
      return 'Enter a valid journey cost.';
    }

    if (_departureMode == DepartureMode.scheduleLater) {
      final scheduled = _scheduledDeparture;

      if (scheduled == null) {
        return 'Choose a departure date and time.';
      }

      if (!scheduled.isAfter(DateTime.now())) {
        return 'Choose a future departure time.';
      }
    }

    return null;
  }

  // ===========================================
  // SAVE DETAILS AND REVIEW
  // ===========================================

  Future<void> _reviewRide() async {
    // Pehle saari required details validate karo.
    final error = _validationError;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'driver_ride_details.dart:386',
          content: Text(error),
        ),
      );
      return;
    }

    // Complete Ride Details configuration
    final details = RideDetailsConfiguration(
      departureMode: _departureMode,

      scheduledDeparture: _departureMode == DepartureMode.scheduleLater
          ? _scheduledDeparture
          : null,

      journeyCostPkr: _journeyCostPkr,
      visibility: _visibility,

      groupId: _visibility == RideVisibility.group ? _demoGroupId : null,

      conversation: _conversation,
      noSmoking: _noSmoking,
      riderNote: _noteController.text.trim(),
    );

    // Previous route aur vehicle information
    // preserve karte hue ride details add karo.
    final updatedDraft = _draft.withRideDetails(details);

    // Parent navigation handle karta ho to
    // existing callback use karo.
    if (widget.onReview != null) {
      widget.onReview!(updatedDraft);
      return;
    }

    // Next Figma screen open karo.
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DriverReviewPublishScreen(draft: updatedDraft),
      ),
    );
  }

  // ===========================================
  // REUSABLE UI CARD
  // ===========================================

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: AppColors.border),
      ),

      child: Material(type: MaterialType.transparency, child: child),
    );
  }

  // ===========================================
  // SELECTABLE OPTION
  // ===========================================

  Widget _option({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),

        decoration: BoxDecoration(
          color: selected
              ? AppColors.orange.withValues(alpha: 0.09)
              : Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: selected ? AppColors.orange : AppColors.border,
          ),
        ),

        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? AppColors.orange : AppColors.grey,
              size: 20,
            ),

            const SizedBox(width: 9),

            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppColors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================
  // JOURNEY SUMMARY
  // ===========================================

  Widget _journeySummary() {
    final route = _draft;

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Journey Summary',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),

              TextButton(
                // Previous screen par wapas jao.
                // Vehicle screen se ek aur Back
                // karne par Route & Stopovers milega.
                onPressed: _editRoute,
                child: const Text('Edit Route ›'),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.circle, color: Colors.green, size: 14),
              const SizedBox(width: 10),
              Expanded(child: Text(route.pickupText)),
            ],
          ),

          const Padding(
            padding: EdgeInsets.only(left: 6),
            child: SizedBox(
              height: 22,
              child: VerticalDivider(thickness: 2, color: AppColors.border),
            ),
          ),

          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.orange, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(route.destinationText)),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            route.stopovers.isEmpty
                ? 'No stopovers · Stops are optional'
                : '${route.stopovers.length} stopover(s): '
                      '${route.stopovers.map((s) => s.name).join(', ')}',
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),

          const SizedBox(height: 8),

          Text(
            '${route.selectedRoute.distanceKm.toStringAsFixed(1)} km'
            ' · '
            '${route.selectedRoute.durationMinutes.toStringAsFixed(0)} min',
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ===========================================
  // DEPARTURE SECTION
  // ===========================================

  Widget _departureSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'When are you leaving?',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 14),

          _option(
            label: 'Leave Now',
            selected: _departureMode == DepartureMode.leaveNow,
            onTap: () {
              setState(() {
                _departureMode = DepartureMode.leaveNow;
              });
            },
          ),

          const SizedBox(height: 9),

          _option(
            label: 'Schedule for Later',
            selected: _departureMode == DepartureMode.scheduleLater,
            onTap: () {
              setState(() {
                _departureMode = DepartureMode.scheduleLater;
              });
            },
          ),

          const SizedBox(height: 12),

          if (_departureMode == DepartureMode.leaveNow)
            const Text(
              'Ready to leave after publishing. '
              'Review comes first.',
              style: TextStyle(fontSize: 12, color: AppColors.grey),
            ),

          if (_departureMode == DepartureMode.scheduleLater) ...[
            OutlinedButton.icon(
              onPressed: _pickDepartureDate,
              icon: const Icon(Icons.calendar_month),
              label: Text('Date: $_dateLabel'),
            ),

            const SizedBox(height: 8),

            OutlinedButton.icon(
              onPressed: _pickDepartureTime,
              icon: const Icon(Icons.access_time),
              label: Text('Departure time: $_timeLabel'),
            ),

            if (_scheduledDeparture == null ||
                !_scheduledDeparture!.isAfter(DateTime.now())) ...[
              const SizedBox(height: 8),
              const Text(
                'Choose a future date and '
                'departure time.',
                style: TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // ===========================================
  // COST SECTION
  // ===========================================

  Widget _journeyCostSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Journey Cost',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          InkWell(
            onTap: _editJourneyCost,

            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'PKR ${_journeyCostPkr.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.orange,
                    ),
                  ),
                ),

                const Icon(Icons.edit_outlined),
              ],
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Estimated cost of your complete journey. '
            'Not per seat.',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),

          const SizedBox(height: 5),

          const Text(
            'Demo estimate for UI testing. '
            'Real cost calculation will come '
            'from the backend.',
            style: TextStyle(fontSize: 11, color: AppColors.grey),
          ),
        ],
      ),
    );
  }

  // ===========================================
  // RIDE VISIBILITY
  // ===========================================

  Widget _visibilitySection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Who can see this ride?',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: _chooseVisibility,

            title: Text(
              _visibility == RideVisibility.public
                  ? 'Public'
                  : 'Saddar ↔ BIIT Regulars',
            ),

            trailing: const Icon(Icons.chevron_right),
          ),

          const Text(
            'Control who can discover '
            'and request this ride.',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ===========================================
  // RIDE PREFERENCES
  // ===========================================

  Widget _preferencesSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ride Preferences',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          const Text(
            'Conversation · Optional',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 10),

          _option(
            label: 'No preference',
            selected: _conversation == ConversationPreference.noPreference,
            onTap: () {
              setState(() {
                _conversation = ConversationPreference.noPreference;
              });
            },
          ),

          const SizedBox(height: 8),

          _option(
            label: 'Quiet ride',
            selected: _conversation == ConversationPreference.quietRide,
            onTap: () {
              setState(() {
                _conversation = ConversationPreference.quietRide;
              });
            },
          ),

          const SizedBox(height: 8),

          _option(
            label: 'Happy to chat',
            selected: _conversation == ConversationPreference.happyToChat,
            onTap: () {
              setState(() {
                _conversation = ConversationPreference.happyToChat;
              });
            },
          ),

          const SizedBox(height: 12),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,

            title: const Text('No Smoking'),
            subtitle: const Text('For this ride only'),

            activeThumbColor: AppColors.orange,
            value: _noSmoking,

            onChanged: (value) {
              setState(() {
                _noSmoking = value;
              });
            },
          ),
        ],
      ),
    );
  }

  // ===========================================
  // RIDER NOTE
  // ===========================================

  Widget _riderNoteSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Note for Riders · Optional',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: _noteController,
            maxLines: 4,
            maxLength: 200,

            onChanged: (_) {
              setState(() {});
            },

            decoration: const InputDecoration(
              hintText: 'Add pickup instructions or helpful ride details.',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================
  // MAIN SCREEN
  // ===========================================

  @override
  Widget build(BuildContext context) {
    final canReview = _validationError == null;

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: true,

                onMenuTap: () {
                  Navigator.pop(context);
                },

                onSafetyTap: () {},
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Ride Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Review departure and '
                      'sharing settings.',
                      style: TextStyle(fontSize: 13, color: AppColors.grey),
                    ),

                    const SizedBox(height: 20),

                    _journeySummary(),

                    const SizedBox(height: 16),

                    _departureSection(),

                    const SizedBox(height: 16),

                    _journeyCostSection(),

                    const SizedBox(height: 16),

                    _visibilitySection(),

                    const SizedBox(height: 16),

                    _preferencesSection(),

                    const SizedBox(height: 16),

                    _riderNoteSection(),
                  ],
                ),
              ),
            ),

            // FIXED BOTTOM REVIEW BUTTON
            Container(
              width: double.infinity,

              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: Column(
                children: [
                  if (_validationError != null) ...[
                    Text(
                      _validationError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  AppButton(
                    title: widget.onReview == null
                        ? 'Review Ride'
                        : 'Save changes',
                    height: 54,
                    borderRadius: 12,

                    onPressed: canReview ? _reviewRide : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
