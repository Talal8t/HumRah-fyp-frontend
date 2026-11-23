import 'package:flutter/material.dart';
import 'package:fyp/services/humrah_api.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

String driverPreferenceLabel(Map<String, dynamic> preference) =>
    switch (preference['preferenceCode']) {
      'DRIVER_MUSIC_ALLOWED' => 'Music',
      'DRIVER_PETS_ALLOWED' => 'Pets',
      _ => preference['preferenceName'] as String? ?? 'Preference',
    };

class EditDrivingPreferencesScreen extends StatefulWidget {
  // Edit karte waqt existing preferences pass hongi
  final List<Map<String, dynamic>> initialPreferences;

  const EditDrivingPreferencesScreen({
    super.key,
    required this.initialPreferences,
  });

  @override
  State<EditDrivingPreferencesScreen> createState() =>
      _EditDrivingPreferencesScreenState();
}

class _EditDrivingPreferencesScreenState
    extends State<EditDrivingPreferencesScreen> {
  // Figma ke sample defaults
  late final _values = {
    for (final item in widget.initialPreferences)
      item['preferenceId'] as int: item['booleanValue'] as bool?,
  };
  bool _saving = false;
  String? _error;

  Future<void> _savePreferences() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      // API ko catalog ke asli IDs aur selected values bhejo.
      await HumrahApi.instance.request(
        'PUT',
        '/api/profile/driver/preferences',
        body: {
          'preferences': [
            for (final entry in _values.entries)
              if (entry.value != null)
                {'preferenceId': entry.key, 'booleanValue': entry.value},
          ],
        },
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString();
        });
      }
    }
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
                          for (final item in widget.initialPreferences)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: DropdownButtonFormField<int>(
                                initialValue:
                                    switch (_values[item['preferenceId']]) {
                                      true => 1,
                                      false => 0,
                                      _ => -1,
                                    },
                                decoration: InputDecoration(
                                  labelText: driverPreferenceLabel(item),
                                  border: const OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: -1,
                                    child: Text('No preference'),
                                  ),
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text('Allowed'),
                                  ),
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text('Not allowed'),
                                  ),
                                ],
                                onChanged: _saving
                                    ? null
                                    : (value) => setState(() {
                                        _values[item['preferenceId']
                                            as int] = switch (value) {
                                          1 => true,
                                          0 => false,
                                          _ => null,
                                        };
                                      }),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red)),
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
              onPressed: _saving ? null : _savePreferences,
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
