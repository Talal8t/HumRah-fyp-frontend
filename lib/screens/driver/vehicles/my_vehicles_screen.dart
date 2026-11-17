import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'package:fyp/screens/driver/vehicles/add_edit_vehicle_screen.dart';
import 'package:fyp/screens/driver/vehicles/vehicle_details_screen.dart';

class MyVehiclesScreen extends StatefulWidget {
  const MyVehiclesScreen({super.key});

  @override
  State<MyVehiclesScreen> createState() => _MyVehiclesScreenState();
}

class _MyVehiclesScreenState extends State<MyVehiclesScreen> {
  // No model, no database: vehicles ki temporary list
  final List<Map<String, dynamic>> _vehicles = [];

  // ADD VEHICLE
  Future<void> _addVehicle() async {
    final registrations = _vehicles
        .map((vehicle) => vehicle['registration'].toString())
        .toList();

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEditVehicleScreen(existingRegistrations: registrations),
      ),
    );

    if (!mounted || result == null) return;

    // Naya vehicle list mein add karo
    setState(() {
      _vehicles.add(result);
    });
  }

  // VEHICLE DETAILS OPEN
  void _openVehicleDetails(int index) {
    final otherRegistrations = <String>[
      for (int i = 0; i < _vehicles.length; i++)
        if (i != index) _vehicles[i]['registration'].toString(),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleDetailsScreen(
          vehicle: _vehicles[index],
          otherRegistrations: otherRegistrations,

          // Edit hone par original list update karo
          onVehicleChanged: (updatedVehicle) {
            if (!mounted) return;

            setState(() {
              _vehicles[index] = updatedVehicle;
            });
          },
        ),
      ),
    );
  }

  // Figma vehicle summary card
  Widget _vehicleCard(int index) {
    final vehicle = _vehicles[index];

    final make = vehicle['make'].toString();
    final model = vehicle['model'].toString();
    final year = vehicle['year'].toString();
    final color = vehicle['color'].toString();

    final registration = vehicle['registration'].toString();

    // List mein partial registration show karo
    final maskedRegistration = registration.length > 3
        ? '${registration.substring(0, 3)}-•••'
        : '•••';

    return Column(
      children: [
        InkWell(
          onTap: () => _openVehicleDetails(index),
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
                Text(
                  '$make $model',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),

                const SizedBox(height: 11),

                Text(
                  '$year · $color',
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
                  vehicle['capacity'].toString(),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F3ED),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Complete (Offline Demo)',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF20816B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                if (index == 0) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Primary vehicle',
                    style: TextStyle(
                      color: AppColors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 15),

        ContactActionTile(
          title: 'View Vehicle Details',
          subtitle: 'See registration, photos and details',
          onTap: () => _openVehicleDetails(index),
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
              onSafetyTap: () {},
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

                    if (_vehicles.isEmpty)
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
                    for (int i = 0; i < _vehicles.length; i++) _vehicleCard(i),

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
              onPressed: _addVehicle,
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
