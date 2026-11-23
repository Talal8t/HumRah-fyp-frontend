import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'add_edit_vehicle_screen.dart';
import 'saved_driver_documents.dart';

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

    final vehicleId = _vehicle['vehicleId'];
    try {
      await HumrahApi.instance.request(
        'PUT',
        '/api/driver/vehicles/$vehicleId',
        body: {
          'make': updated['make'],
          'model': updated['model'],
          'modelYear': int.tryParse(updated['year'].toString()),
          'color': updated['color'],
          'passengerCapacity': _vehicle['passengerCapacity'],
        },
      );
      final data = await HumrahApi.instance.request(
        'GET',
        '/api/driver/vehicles/$vehicleId',
      ) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _vehicle = {
          ...data,
          'year': data['modelYear'],
          'registration': data['registrationNumber'],
        };
      });
      widget.onVehicleChanged(_vehicle);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'vehicle_details_screen.dart:83',
          content: Text(
            error is ApiException ? error.message : 'Unable to save vehicle.',
          ),
        ),
      );
    }
  }

  Future<void> _openVehicleDocuments(
    Map<String, String> types,
    String title,
  ) async {
    try {
      final documents = await loadDriverDocuments();
      if (!mounted) return;
      String key(Object? value) => value is String
          ? value.toUpperCase().replaceAll(RegExp(r'[ -]'), '')
          : '';
      final plate = key(_vehicle['registration']);
      final registrations = documents
          .where((doc) => doc['documentType'] == 'VEHICLE_REGISTRATION')
          .toList();
      // Initial verification registration aur legacy photos ID order mein save hui thi.
      final oldest = registrations.isEmpty ? null : registrations.last;
      final legacyPlate = key(oldest?['vehicleRegistrationNumber']);
      final legacyMatches =
          oldest != null &&
          plate.isNotEmpty &&
          (legacyPlate == plate ||
              (legacyPlate.isEmpty &&
                  registrations.length == 1 &&
                  widget.otherRegistrations.isEmpty));
      final legacyId = oldest?['documentId'] as int?;
      final followingId = registrations.length > 1
          ? registrations[registrations.length - 2]['documentId'] as int
          : null;
      final saved = <String, Map<String, dynamic>>{};
      for (final doc in documents) {
        final type = doc['documentType'] as String?;
        if (!types.containsKey(type)) continue;
        final docPlate = key(doc['vehicleRegistrationNumber']);
        final id = doc['documentId'] as int;
        final legacyFile =
            legacyMatches &&
            legacyId != null &&
            docPlate.isEmpty &&
            id >= legacyId &&
            (followingId == null || id < followingId);
        if ((plate.isNotEmpty && docPlate == plate) || legacyFile) {
          saved.putIfAbsent(type!, () => doc);
        }
      }
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in types.entries)
                ListTile(
                  title: Text(item.value),
                  subtitle: Text(
                    saved.containsKey(item.key)
                        ? 'View saved file'
                        : 'No file linked to this vehicle',
                  ),
                  onTap: saved.containsKey(item.key)
                      ? () => openSavedDriverDocument(
                          dialogContext,
                          saved[item.key]!['documentId'] as int,
                          item.value,
                        )
                      : null,
                ),
            ],
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          HumrahSnackBar(
            source: 'vehicle_details_screen.dart:167',
            content: Text('Unable to load vehicle documents. Please retry.'),
          ),
        );
      }
    }
  }

  Future<void> _openVehiclePhotos() => _openVehicleDocuments({
    'VEHICLE_FRONT': 'Front',
    'VEHICLE_REAR': 'Rear',
    'VEHICLE_SIDE': 'Side',
  }, 'Vehicle Photos');

  Future<void> _openRegistration() => _openVehicleDocuments({
    'VEHICLE_REGISTRATION': 'Registration document',
  }, 'Registration Documents');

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
                      subtitle: 'View saved registration document',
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
