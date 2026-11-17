import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'package:fyp/screens/driver/vehicles/add_edit_vehicle_screen.dart';
import 'package:fyp/screens/driver/vehicles/vehicle_photos_screen.dart';
import 'package:fyp/screens/driver/verification/driver_document_photo_screen.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> vehicle;
  final List<String> otherRegistrations;
  final ValueChanged<Map<String, dynamic>> onVehicleChanged;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicle,
    required this.onVehicleChanged,
    this.otherRegistrations = const [],
  });

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  late Map<String, dynamic> _vehicle;

  @override
  void initState() {
    super.initState();

    // Original map ko directly modify nahi karna
    _vehicle = Map<String, dynamic>.from(widget.vehicle);
  }

  // Vehicle edit form open karo
  Future<void> _editVehicle() async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditVehicleScreen(
          initialVehicle: _vehicle,
          existingRegistrations: widget.otherRegistrations,
        ),
      ),
    );

    if (!mounted || updated == null) return;

    setState(() {
      _vehicle = updated;
    });

    // Updated vehicle My Vehicles list ko bhejo
    widget.onVehicleChanged(updated);
  }

  // Vehicle ki existing 3 photos view/update karo
  Future<void> _openVehiclePhotos() async {
    final currentPhotos = Map<String, String>.from(
      _vehicle['photos'] ?? <String, String>{},
    );

    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => VehiclePhotosScreen(initialPhotos: currentPhotos),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _vehicle['photos'] = result;
    });

    widget.onVehicleChanged(Map<String, dynamic>.from(_vehicle));
  }

  // Ek registration photo view/update karo
  Future<void> _openRegistration() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => DriverDocumentPhotoScreen(
          documentTitle: 'Vehicle Registration',
          initialPath: _vehicle['registrationPhoto'] as String?,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _vehicle['registrationPhoto'] = result;
    });

    widget.onVehicleChanged(Map<String, dynamic>.from(_vehicle));
  }

  // Reusable read-only detail row
  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.grey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final make = _vehicle['make'].toString();
    final model = _vehicle['model'].toString();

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
                      'Vehicle Details',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      '$make $model · Registered vehicle',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(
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
                          _detail('MAKE', make),
                          _detail('MODEL', model),
                          _detail('YEAR', _vehicle['year'].toString()),
                          _detail('COLOR', _vehicle['color'].toString()),

                          const Divider(color: AppColors.border),

                          _detail(
                            'REGISTRATION',
                            _vehicle['registration'].toString(),
                          ),
                          _detail(
                            'PASSENGER CAPACITY',
                            _vehicle['capacity'].toString(),
                          ),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5F3ED),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Vehicle details complete (offline demo)',
                              style: TextStyle(
                                color: Color(0xFF20816B),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    ContactActionTile(
                      title: 'Vehicle Images',
                      subtitle: 'Front, Rear and Side photos',
                      onTap: _openVehiclePhotos,
                    ),

                    const SizedBox(height: 15),

                    ContactActionTile(
                      title: 'Registration Documents',
                      subtitle: 'View or replace registration photo',
                      onTap: _openRegistration,
                    ),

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
                            'Seats offered per ride',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Passenger capacity is the vehicle limit. '
                            'Available seats will be selected separately '
                            'when offering a ride.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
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

      // Sticky Edit Vehicle button
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _editVehicle,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Edit Vehicle',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
