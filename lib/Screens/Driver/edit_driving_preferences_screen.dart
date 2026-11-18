import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class EditDrivingPreferencesScreen extends StatefulWidget {
  // Edit karte waqt existing preferences pass hongi
  final Map<String, dynamic>? initialPreferences;

  const EditDrivingPreferencesScreen({super.key, this.initialPreferences});

  @override
  State<EditDrivingPreferencesScreen> createState() =>
      _EditDrivingPreferencesScreenState();
}

class _EditDrivingPreferencesScreenState
    extends State<EditDrivingPreferencesScreen> {
  // Figma ke sample defaults
  int _detourKm = 3;
  bool _smallBagsAllowed = true;
  bool _quietRidePreferred = false;

  @override
  void initState() {
    super.initState();

    // Agar pehle preferences save ki thi to wahi show karo
    final preferences = widget.initialPreferences;

    if (preferences != null) {
      _detourKm = preferences['detourToleranceKm'] as int? ?? 3;

      _smallBagsAllowed = preferences['smallBagsAllowed'] as bool? ?? true;

      _quietRidePreferred = preferences['quietRidePreferred'] as bool? ?? false;
    }
  }

  // Existing Figma input styling reuse karo
  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
      ),
    );
  }

  // Save button selected values parent screen ko return karega
  void _savePreferences() {
    final result = <String, dynamic>{
      'detourToleranceKm': _detourKm,
      'smallBagsAllowed': _smallBagsAllowed,
      'quietRidePreferred': _quietRidePreferred,
    };

    // Abhi database mein save nahi ho raha
    Navigator.pop(context, result);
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
                      'Edit Driving Preferences',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Optional settings · edit at any time.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // FIGMA PREFERENCES FORM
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
                          // DETOUR TOLERANCE
                          const Text(
                            'Detour tolerance',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          DropdownButtonFormField<int>(
                            initialValue: _detourKm,
                            isExpanded: true,
                            decoration: _inputDecoration(),
                            items: const [
                              DropdownMenuItem(
                                value: 0,
                                child: Text('No detour'),
                              ),
                              DropdownMenuItem(
                                value: 1,
                                child: Text('Up to 1 km'),
                              ),
                              DropdownMenuItem(
                                value: 3,
                                child: Text('Up to 3 km'),
                              ),
                              DropdownMenuItem(
                                value: 5,
                                child: Text('Up to 5 km'),
                              ),
                              DropdownMenuItem(
                                value: 10,
                                child: Text('Up to 10 km'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;

                              setState(() {
                                // Numeric preference update karo
                                _detourKm = value;
                              });
                            },
                          ),

                          const SizedBox(height: 10),

                          // LUGGAGE ALLOWANCE
                          const Text(
                            'Luggage allowance',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          DropdownButtonFormField<bool>(
                            initialValue: _smallBagsAllowed,
                            isExpanded: true,
                            decoration: _inputDecoration(),
                            items: const [
                              DropdownMenuItem(
                                value: true,
                                child: Text('Small bags allowed'),
                              ),
                              DropdownMenuItem(
                                value: false,
                                child: Text('No luggage'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;

                              setState(() {
                                // Boolean preference update karo
                                _smallBagsAllowed = value;
                              });
                            },
                          ),

                          const SizedBox(height: 10),

                          // ADDITIONAL PREFERENCES
                          const Text(
                            'Additional preferences',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          DropdownButtonFormField<bool>(
                            initialValue: _quietRidePreferred,
                            isExpanded: true,
                            decoration: _inputDecoration(),
                            items: const [
                              DropdownMenuItem(
                                value: false,
                                child: Text('No preference'),
                              ),
                              DropdownMenuItem(
                                value: true,
                                child: Text('Quiet ride preferred'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;

                              setState(() {
                                _quietRidePreferred = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Preferences do not set departure times '
                      'or seats for an individual ride.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // FIGMA STICKY SAVE BUTTON
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _savePreferences,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save Preferences',
                style: TextStyle(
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
