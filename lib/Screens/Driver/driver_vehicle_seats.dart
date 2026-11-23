import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/Screens/Driver/my_vehicles_screen.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driver_ride_details.dart';

import 'package:fyp/models/ride_draft.dart';
import 'package:fyp/models/vehicle_configuration.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

// ============================================
// DRIVER VEHICLE & SEATS SCREEN
// ============================================

class DriverVehicleSeatsScreen extends StatefulWidget {
  final RideDraft draft;
  final List<VehicleOption>? initialVehicles;

  // Ride Details screen banne par
  // updated draft us screen ko pass hoga.
  final ValueChanged<RideDraft>? onContinue;

  // Existing vehicle registration flow
  // is callback se connect ho sakta hai.
  final VoidCallback? onAddVehicle;

  const DriverVehicleSeatsScreen({
    super.key,
    required this.draft,
    this.initialVehicles,
    this.onContinue,
    this.onAddVehicle,
  });

  @override
  State<DriverVehicleSeatsScreen> createState() =>
      _DriverVehicleSeatsScreenState();
}

class _DriverVehicleSeatsScreenState extends State<DriverVehicleSeatsScreen> {
  List<VehicleOption> vehicles = [];

  VehicleConfiguration? _configuration;
  LocalHistoryEntry? _vehicleChooser;

  void _changeVehicle() {
    final route = ModalRoute.of(context);
    if (route == null || _vehicleChooser != null) return;
    final entry = LocalHistoryEntry(
      onRemove: () {
        if (mounted) setState(() => _vehicleChooser = null);
      },
    );
    route.addLocalHistoryEntry(entry);
    setState(() => _vehicleChooser = entry);
  }

  @override
  void initState() {
    super.initState();

    // User back aaye to old selection restore ho.
    _configuration = widget.draft.vehicleConfiguration;
    if (widget.initialVehicles case final initial?) {
      vehicles = initial;
    } else {
      _loadVehicles();
    }
  }

  Future<void> _loadVehicles() async {
    try {
      final data = await HumrahApi.instance.request(
        'GET',
        '/api/driver/vehicles',
      ) as List;
      if (!mounted) return;
      setState(() {
        vehicles = [
          for (final item in data.cast<Map<String, dynamic>>())
            if (item['isVerified'] == true &&
                (item['passengerCapacity'] as int? ?? 0) > 0)
              VehicleOption(
                id: item['vehicleId'] as int,
                name: [
                  item['make'],
                  item['model'],
                ].whereType<String>().join(' '),
                registrationNumber: item['registrationNumber'] as String? ?? '',
                year: item['modelYear'] as int? ?? 0,
                passengerCapacity: item['passengerCapacity'] as int,
              ),
        ];
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'driver_vehicle_seats.dart:102',
          content: Text(
            error is ApiException ? error.message : 'Unable to load vehicles.',
          ),
        ),
      );
    }
  }

  // ============================================
  // OPEN SEATS & LUGGAGE BOTTOM SHEET
  // ============================================

  Future<void> _configureVehicle(VehicleOption vehicle) async {
    // Same vehicle edit ho rahi hai to
    // existing seats/luggage restore honge.
    final previous = _configuration;

    final initial = previous?.vehicle.id == vehicle.id ? previous : null;

    final result = await showModalBottomSheet<VehicleConfiguration>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,

      builder: (_) {
        return FractionallySizedBox(
          heightFactor: 0.88,

          child: _SeatsLuggageSheet(vehicle: vehicle, initial: initial),
        );
      },
    );

    if (!mounted || result == null) return;

    _vehicleChooser?.remove();

    // Confirm press hone ke baad hi
    // actual ride configuration change hogi.
    setState(() {
      _configuration = result;
    });
  }

  // ============================================
  // VEHICLE CARD
  // ============================================

  Widget _vehicleCard(VehicleOption vehicle) {
    final selected = _configuration?.vehicle.id == vehicle.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: InkWell(
        borderRadius: BorderRadius.circular(14),

        onTap: () => _configureVehicle(vehicle),

        child: Container(
          padding: const EdgeInsets.all(15),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),

            border: Border.all(
              color: selected ? AppColors.orange : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),

          child: Row(
            children: [
              Icon(
                vehicle.isMotorcycle
                    ? Icons.two_wheeler
                    : Icons.directions_car_outlined,
                color: AppColors.orange,
                size: 31,
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      vehicle.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${vehicle.registrationNumber} '
                      '· ${vehicle.year}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Vehicle capacity · '
                      '${vehicle.passengerCapacity} '
                      'passenger seat(s)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppColors.orange : AppColors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================
  // CONFIRMED CONFIGURATION CARD
  // ============================================

  Widget _configurationCard() {
    final config = _configuration;

    if (config == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Seats offered & luggage · this ride',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ),

              TextButton(
                onPressed: () {
                  _configureVehicle(config.vehicle);
                },
                child: const Text('Edit'),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            '${config.seatsCount} of '
            '${config.vehicle.passengerCapacity} selected',
            style: const TextStyle(color: AppColors.black),
          ),

          const SizedBox(height: 5),

          Text(
            'Luggage: ${config.luggage.label}',
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),

          const SizedBox(height: 8),

          Text(
            config.offeredSeats.map((seat) => seat.label).join(', '),
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================
  // ADD VEHICLE ACTION
  // ============================================

  Future<void> _addVehicle() async {
    if (widget.onAddVehicle != null) {
      widget.onAddVehicle!();
      return;
    }

    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const MyVehiclesScreen()),
    );
    if (mounted) await _loadVehicles();
  }

  // ============================================
  // CONTINUE WITH UPDATED RIDE DRAFT
  // ============================================

  Future<void> _handleContinue() async {
    final config = _configuration;

    if (config == null) return;

    // Purana route data preserve karke
    // selected vehicle aur seats save karo.
    final updatedDraft = widget.draft.withVehicleConfiguration(config);

    // Agar parent callback available hai
    // to parent ko navigation handle karne do.
    if (widget.onContinue != null) {
      widget.onContinue!(updatedDraft);
      return;
    }

    // Next Figma screen open karo.
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DriverRideDetailsScreen(draft: updatedDraft),
      ),
    );
  }

  // ============================================
  // MAIN SCREEN
  // ============================================

  @override
  Widget build(BuildContext context) {
    final choosing = _vehicleChooser != null || _configuration == null;
    final canContinue = !choosing;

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
                onMenuTap: () => Navigator.pop(context),
                onSafetyTap: () {},
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Choose your vehicle',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Select the vehicle you want to '
                      'use for this shared journey.',
                      style: TextStyle(fontSize: 13, color: AppColors.grey),
                    ),

                    const SizedBox(height: 22),

                    // Confirmed seats/luggage summary
                    if (!choosing) _configurationCard(),

                    if (!choosing) const SizedBox(height: 18),

                    if (vehicles.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: Text(
                          'No vehicles added yet. '
                          'Add a vehicle before sharing your ride.',
                        ),
                      ),

                    if (_configuration != null)
                      TextButton(
                        onPressed: _changeVehicle,
                        child: const Text('Change vehicle'),
                      ),

                    // Registered vehicle cards
                    for (final vehicle in vehicles)
                      if (choosing || vehicle.id == _configuration!.vehicle.id)
                        _vehicleCard(vehicle),

                    if (choosing)
                      TextButton.icon(
                        onPressed: _addVehicle,
                        icon: const Icon(Icons.add),
                        label: const Text('Add another vehicle'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.orange,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Fixed bottom area
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  Text(
                    canContinue
                        ? 'Configuration saved · Continue to Ride Details'
                        : 'Select a vehicle, offer seats, and choose luggage.',
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),

                  const SizedBox(height: 10),

                  AppButton(
                    title: 'Continue',
                    height: 54,
                    borderRadius: 12,
                    onPressed: canContinue ? _handleContinue : null,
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

// ============================================
// SEATS & LUGGAGE BOTTOM SHEET
// ============================================

class _SeatsLuggageSheet extends StatefulWidget {
  final VehicleOption vehicle;
  final VehicleConfiguration? initial;

  const _SeatsLuggageSheet({required this.vehicle, this.initial});

  @override
  State<_SeatsLuggageSheet> createState() => _SeatsLuggageSheetState();
}

class _SeatsLuggageSheetState extends State<_SeatsLuggageSheet> {
  final Set<SeatPosition> _selectedSeats = {};

  LuggageAllowance? _selectedLuggage;

  @override
  void initState() {
    super.initState();

    // Edit mode mein saved data copy karo.
    final previous = widget.initial;

    if (previous != null) {
      _selectedSeats.addAll(previous.offeredSeats);
      _selectedLuggage = previous.luggage;
    }
  }

  // ============================================
  // SEAT SELECT / UNSELECT
  // ============================================

  void _toggleSeat(SeatPosition seat) {
    if (!widget.vehicle.availableSeats.contains(seat)) {
      return;
    }

    setState(() {
      if (_selectedSeats.contains(seat)) {
        _selectedSeats.remove(seat);
      } else {
        _selectedSeats.add(seat);
      }
    });
  }

  Widget _seatTile(SeatPosition seat) {
    final selected = _selectedSeats.contains(seat);

    return InkWell(
      onTap: () => _toggleSeat(seat),
      borderRadius: BorderRadius.circular(12),

      child: Container(
        alignment: Alignment.center,
        constraints: const BoxConstraints(minHeight: 75),
        padding: const EdgeInsets.all(8),

        decoration: BoxDecoration(
          color: selected
              ? AppColors.orange.withValues(alpha: 0.10)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.orange : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_circle : Icons.event_seat_outlined,
              color: selected ? AppColors.orange : AppColors.grey,
            ),

            const SizedBox(height: 5),

            Text(
              seat.label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppColors.black),
            ),
          ],
        ),
      ),
    );
  }

  // Driver ki seat selectable nahi hai.
  Widget _driverSeat() {
    return Container(
      constraints: const BoxConstraints(minHeight: 75),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),

      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),

      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, color: AppColors.grey),
          SizedBox(height: 5),
          Text(
            'Driver · Locked',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _seatLayout() {
    final vehicle = widget.vehicle;

    if (vehicle.isMotorcycle) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: _driverSeat()),
              const SizedBox(width: 10),
              Expanded(child: _seatTile(SeatPosition.motorcyclePassenger)),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'FRONT OF VEHICLE',
          style: TextStyle(
            fontSize: 11,
            color: AppColors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(child: _seatTile(SeatPosition.frontPassenger)),
            const SizedBox(width: 10),
            Expanded(child: _driverSeat()),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            for (final seat in const [
              SeatPosition.rearLeft,
              SeatPosition.rearMiddle,
              SeatPosition.rearRight,
            ]) ...[
              if (seat != SeatPosition.rearLeft) const SizedBox(width: 8),

              Expanded(child: _seatTile(seat)),
            ],
          ],
        ),
      ],
    );
  }

  // ============================================
  // LUGGAGE SELECTION
  // ============================================

  Widget _luggageOption(LuggageAllowance option) {
    final selected = _selectedLuggage == option;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedLuggage = option;
        });
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,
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
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  Text(
                    option.description,
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // CONFIRM SHEET
  // ============================================

  void _confirmConfiguration() {
    final luggage = _selectedLuggage;

    if (_selectedSeats.isEmpty || luggage == null) {
      return;
    }

    final configuration = VehicleConfiguration(
      vehicle: widget.vehicle,
      offeredSeats: _selectedSeats,
      luggage: luggage,
    );

    // Parent Vehicle & Seats screen ko
    // confirmed configuration return karo.
    Navigator.pop(context, configuration);
  }

  // ============================================
  // BOTTOM SHEET UI
  // ============================================

  @override
  Widget build(BuildContext context) {
    final valid = _selectedSeats.isNotEmpty && _selectedLuggage != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),

            Center(
              child: Container(
                width: 45,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),

              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Seats & Luggage',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                  ),

                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      widget.vehicle.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${widget.vehicle.registrationNumber} '
                      '· ${widget.vehicle.passengerCapacity} '
                      'passenger seats',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Available Seats',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${_selectedSeats.length} of '
                      '${widget.vehicle.passengerCapacity} selected',
                      style: const TextStyle(color: AppColors.grey),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Select the seats you want to offer.',
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),

                    const SizedBox(height: 16),

                    _seatLayout(),

                    if (_selectedSeats.isEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Select at least one passenger seat.',
                        style: TextStyle(color: Colors.redAccent, fontSize: 12),
                      ),
                    ],

                    const SizedBox(height: 24),

                    const Text(
                      'Luggage Allowance',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Choose one option for this ride.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 12),

                    for (final luggage in LuggageAllowance.values)
                      _luggageOption(luggage),

                    const SizedBox(height: 10),

                    const Text(
                      'Seat and luggage choices apply '
                      'to this ride only.',
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: AppButton(
                title: 'Confirm Configuration',
                height: 54,
                borderRadius: 12,
                onPressed: valid ? _confirmConfiguration : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
