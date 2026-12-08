import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'add_edit_vehicle_screen.dart';
import 'vehicle_details_screen.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_vehicle_service.dart';

class MyVehiclesScreen extends StatefulWidget {
  const MyVehiclesScreen({super.key});

  @override
  State<MyVehiclesScreen> createState() => _MyVehiclesScreenState();
}

class _MyVehiclesScreenState extends State<MyVehiclesScreen> {
  // Backend se received actual vehicles
  List<Map<String, dynamic>> _vehicles = [];

  // Loading aur error states
  bool _isLoading = true;
  String? _errorMessage; // BACKEND SERVICES
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final vehicleService = DriverVehicleService(protectedApi: protectedApi);

  @override
  void dispose() {
    // HTTP client close karo
    api.close();

    super.dispose();
  }

  // Backend se current user ki vehicles retrieve karo
  Future<void> loadVehicles() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final vehicles = await vehicleService.getMyVehicles();

      // Check karo har vehicle ki actual ID available hai
      if (vehicles.any((vehicle) => vehicle['vehicleId'] is! int)) {
        throw FormatException('Invalid vehicle ID.');
      }

      if (!mounted) return;

      setState(() {
        _vehicles = vehicles;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _vehicles = [];

        _errorMessage = 'Unable to load your vehicles.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();

    // Screen open hone par vehicles retrieve karo
    loadVehicles();
  }

  Future<void> _addVehicle() async {
    if (_isLoading || _errorMessage != null) {
      return;
    }

    final registrations = _vehicles
        .map((vehicle) => vehicle['registrationNumber']?.toString() ?? '')
        .where((number) => number.isNotEmpty)
        .toList();

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEditVehicleScreen(existingRegistrations: registrations),
      ),
    );

    if (!mounted) return;

    await loadVehicles();
  }

  Future<void> _openVehicleDetails(int vehicleId) async {
    if (_isLoading || _errorMessage != null) {
      return;
    }

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleDetailsScreen(vehicleId: vehicleId),
      ),
    );

    if (!mounted) return;

    // Vehicle edit/remove/deactivate ke baad
    // database se actual list dobara retrieve karo
    await loadVehicles();
  }

  // Vehicle ki verification status
  String _getVerificationStatus(Map<String, dynamic> vehicle) {
    if (vehicle['isVerified'] == true) {
      return 'Verified (Offline Demo)';
    }

    if (vehicle['isVerified'] == false) {
      return 'Verification Required';
    }

    return 'Verification status unavailable';
  }

  // Vehicle ki active state
  String _getActiveStatus(Map<String, dynamic> vehicle) {
    if (vehicle['deletedAt'] != null) {
      return 'Removed vehicle';
    }

    final rowVersion = vehicle['rowVersion'];

    // Legacy response mein managed state
    // available na bhi ho sakti hai
    if (rowVersion is! String || rowVersion.isEmpty) {
      return 'Active status unavailable';
    }

    if (vehicle['isActive'] == true) {
      return 'Active vehicle';
    }

    if (vehicle['isActive'] == false) {
      return 'Inactive vehicle';
    }

    return 'Active status unavailable';
  }

  Widget _vehicleCard(int index) {
    final vehicle = _vehicles[index];

    // Actual database vehicle ID
    final int vehicleId = vehicle['vehicleId'] as int;

    // Backend se received vehicle information
    final make = vehicle['make'] ?? 'Unknown make';
    final model = vehicle['model'] ?? '';
    final year = vehicle['modelYear'] ?? 'Unknown year';
    final color = vehicle['color'] ?? 'Unknown color';
    final type = vehicle['vehicleType'] ?? 'Type unavailable';

    final registration = vehicle['registrationNumber']?.toString() ?? '';

    final capacity =
        vehicle['passengerCapacity']?.toString() ?? 'Not available';

    final bool isVerified = vehicle['isVerified'] == true;

    // Registration number partially display karo
    final maskedRegistration = registration.isEmpty
        ? 'Not available'
        : registration.length > 3
        ? '${registration.substring(0, 3)}-•••'
        : '•••';

    final statusColor = isVerified
        ? const Color(0xFF20816B)
        : const Color(0xFFAD531D);

    final statusBackground = isVerified
        ? const Color(0xFFE5F3ED)
        : const Color(0xFFFFF0E4);

    return Column(
      children: [
        InkWell(
          onTap: () => _openVehicleDetails(vehicleId),

          borderRadius: BorderRadius.circular(17),

          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: const Color(0xFFFFFEFC),

              borderRadius: BorderRadius.circular(17),

              border: Border.all(color: AppColors.border),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // VEHICLE NAME
                Text(
                  '$make $model',

                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),

                const SizedBox(height: 11),

                // YEAR, COLOR AND VEHICLE TYPE
                Text(
                  '$year · $color · $type',

                  style: const TextStyle(fontSize: 13, color: AppColors.grey),
                ),

                const SizedBox(height: 11),

                const Text(
                  'REGISTRATION',

                  style: TextStyle(fontSize: 11, color: AppColors.grey),
                ),

                const SizedBox(height: 5),

                Text(
                  maskedRegistration,

                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 11),

                const Text(
                  'PASSENGER CAPACITY',

                  style: TextStyle(fontSize: 11, color: AppColors.grey),
                ),

                const SizedBox(height: 5),

                Text(
                  capacity,

                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 12),

                // ACTUAL VERIFICATION STATUS
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: statusBackground,

                    borderRadius: BorderRadius.circular(10),
                  ),

                  child: Text(
                    _getVerificationStatus(vehicle),

                    style: TextStyle(
                      fontSize: 13,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ACTUAL ACTIVE STATUS
                Text(
                  _getActiveStatus(vehicle),

                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 15),

        ContactActionTile(
          title: 'View Vehicle Details',

          subtitle: 'See registration, photos and details',

          // List index ki jagah actual database ID
          onTap: () => _openVehicleDetails(vehicleId),
        ),

        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,
              onMenuTap: () => Navigator.pop(context),
              onSafetyTap: () {
                HumRahTopBar.openSafetyCentre(context);
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Vehicles',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Manage registered vehicles and '
                      'their verification status.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // Vehicles load ho rahi hain
                    if (_isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.orange,
                        ),
                      )
                    // API failure
                    else if (_errorMessage != null) ...[
                      Center(
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                      ),

                      Center(
                        child: TextButton(
                          onPressed: loadVehicles,

                          child: const Text(
                            'Retry',
                            style: TextStyle(color: AppColors.orange),
                          ),
                        ),
                      ),
                    ]
                    // Backend se koi vehicle receive nahi hui
                    else if (_vehicles.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFEFC),
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.directions_car_outlined,
                              color: AppColors.orange,
                              size: 40,
                            ),

                            SizedBox(height: 12),

                            Text(
                              'No vehicles added yet',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              'Add your first vehicle to get started.',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Saved vehicles dynamically show karo
                    if (!_isLoading && _errorMessage == null)
                      for (int i = 0; i < _vehicles.length; i++)
                        _vehicleCard(i),
                    const SizedBox(height: 15),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFEFC),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: AppColors.border),
                      ),

                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Multiple vehicles supported',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                            ),
                          ),

                          SizedBox(height: 8),

                          Text(
                            'Add another vehicle if needed. '
                            'Each ride will use the vehicle '
                            'selected for that trip.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Sticky Add Vehicle button
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _isLoading || _errorMessage != null
                  ? null
                  : _addVehicle,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Add Vehicle',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
