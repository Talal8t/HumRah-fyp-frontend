import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/screens/driver/preferences/edit_driving_preferences_screen.dart';

class DrivingPreferencesScreen extends StatefulWidget {
  const DrivingPreferencesScreen({super.key});

  @override
  State<DrivingPreferencesScreen> createState() =>
      _DrivingPreferencesScreenState();
}

class _DrivingPreferencesScreenState extends State<DrivingPreferencesScreen> {
  // Filhal preferences current screen ki memory mein hain
  Map<String, dynamic>? _preferences;

  // Check karo preferences add hui hain ya nahi
  bool get _hasPreferences => _preferences != null;

  // Add/Edit screen open karo
  Future<void> _openEditScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditDrivingPreferencesScreen(initialPreferences: _preferences),
      ),
    );

    // User ne back kiya to koi change nahi hoga
    if (!mounted || result == null) return;

    setState(() {
      // Save ki hui preferences display karo
      _preferences = result;
    });
  }

  // Read-only details display karne ka generic function
  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Selected values read karo
    final int detour = _preferences?['detourToleranceKm'] as int? ?? 3;

    final bool smallBags = _preferences?['smallBagsAllowed'] as bool? ?? true;

    final bool quietRide =
        _preferences?['quietRidePreferred'] as bool? ?? false;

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
                      'Driving Preferences',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Manage optional preferences that '
                      'carry across your trips.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // EMPTY STATE: FIGMA KE MUTABIQ
                    if (!_hasPreferences)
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
                            Icon(Icons.tune, color: AppColors.orange, size: 26),
                            SizedBox(height: 12),
                            Text(
                              'No driving preferences configured.',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'You can set detour tolerance and '
                              'luggage preferences later.',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      // SAVED PREFERENCES CARD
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
                            _detail(
                              'Detour tolerance',
                              detour == 0 ? 'No detour' : 'Up to $detour km',
                            ),
                            const Divider(color: AppColors.border),
                            const SizedBox(height: 8),
                            _detail(
                              'Luggage allowance',
                              smallBags ? 'Small bags allowed' : 'No luggage',
                            ),
                            const Divider(color: AppColors.border),
                            const SizedBox(height: 8),
                            _detail(
                              'Additional preferences',
                              quietRide
                                  ? 'Quiet ride preferred'
                                  : 'No preference',
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 15),

                    // OPTIONAL PREFERENCES INFORMATION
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
                            'Preferences are optional',
                            style: TextStyle(
                              color: AppColors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Route, departure time, vehicle and '
                            'offered seats belong to an individual '
                            'ride, not your permanent driver profile.',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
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

      // STICKY ADD/EDIT BUTTON
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 54,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _openEditScreen,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _hasPreferences ? 'Edit Preferences' : 'Add Preferences',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
