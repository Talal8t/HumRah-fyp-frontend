import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

class EditDrivingPreferencesScreen extends StatefulWidget {
  // Backend se received preferences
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
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Editing ke liye separate list
  List<Map<String, dynamic>> _preferences = [];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // Parent ki original list modify nahi karni
    _preferences = widget.initialPreferences
        .map((preference) => Map<String, dynamic>.from(preference))
        .toList();
  }

  // =====================================
  // VALIDATE BACKEND CATALOG
  // =====================================

  bool get _validCatalog {
    if (_preferences.isEmpty) return false;

    for (final preference in _preferences) {
      // Actual database ID available honi chahiye
      if (preference['preferenceId'] is! int) {
        return false;
      }

      // Current form sirf Boolean preferences support karti hai
      final type = preference['valueType']?.toString().trim().toLowerCase();

      if (type != 'boolean') {
        return false;
      }

      final value = preference['booleanValue'];

      if (value != null && value is! bool) {
        return false;
      }

      if (preference['numberValue'] != null) {
        return false;
      }
    }

    return true;
  }

  // =====================================
  // DROPDOWN SELECTED VALUE
  // =====================================

  String _getSelectedValue(Map<String, dynamic> preference) {
    final value = preference['booleanValue'];

    if (value == true) {
      return 'yes';
    }

    if (value == false) {
      return 'no';
    }

    return 'none';
  }

  // =====================================
  // UPDATE SELECTED PREFERENCE
  // =====================================

  void _updatePreference(int index, String? value) {
    if (value == null || _isSaving) return;

    setState(() {
      if (value == 'yes') {
        _preferences[index]['booleanValue'] = true;
      } else if (value == 'no') {
        _preferences[index]['booleanValue'] = false;
      } else {
        // No preference select hui hai
        _preferences[index]['booleanValue'] = null;
      }
    });
  }

  // =====================================
  // SHOW MESSAGE
  // =====================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================
  // SAVE PREFERENCES
  // =====================================

  Future<void> _savePreferences() async {
    // Multiple requests prevent karo
    if (_isSaving || !_validCatalog) return;

    // Backend ko bhejne ke liye list
    final selected = <Map<String, dynamic>>[];

    for (final preference in _preferences) {
      final value = preference['booleanValue'];

      // Sirf configured preferences request mein bhejo
      if (value != null) {
        selected.add({
          'preferenceId': preference['preferenceId'],
          'booleanValue': value,
          'numberValue': null,
        });
      }
    }

    setState(() {
      _isSaving = true;
    });

    String? error;

    try {
      // Actual database update
      error = await profileService.saveDriverPreferences(selected);
    } catch (e) {
      error =
          'Unable to confirm the save. '
          'Go back and check saved preferences '
          'before trying again.';
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    // Backend error aaye to screen close mat karo
    if (error != null) {
      _showMessage(error);
      return;
    }

    // HTTP 204: Preferences successfully saved
    Navigator.pop(context, true);
  }

  // =====================================
  // INPUT STYLING
  // =====================================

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

  // =====================================
  // REUSABLE PREFERENCE DROPDOWN
  // =====================================

  Widget _buildPreferenceInput(int index) {
    final preference = _preferences[index];

    // Actual preference name backend se lo
    final name = preference['preferenceName']?.toString() ?? 'Preference';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          name,
          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 6),

        DropdownButtonFormField<String>(
          key: ValueKey(preference['preferenceId']),

          initialValue: _getSelectedValue(preference),

          isExpanded: true,

          decoration: _inputDecoration(),

          items: const [
            DropdownMenuItem(value: 'none', child: Text('No preference')),

            DropdownMenuItem(value: 'yes', child: Text('Yes')),

            DropdownMenuItem(value: 'no', child: Text('No')),
          ],

          onChanged: _isSaving
              ? null
              : (value) {
                  _updatePreference(index, value);
                },
        ),

        const SizedBox(height: 14),
      ],
    );
  }

  // =====================================
  // DISPOSE
  // =====================================

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // =====================================
  // SCREEN UI
  // =====================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
              HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: false,

                onMenuTap: () {
                  if (!_isSaving) {
                    Navigator.pop(context);
                  }
                },

                onSafetyTap: () {
                  if (_isSaving) {
                    return;
                  }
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

                      // INVALID OR EMPTY CATALOG
                      if (!_validCatalog)
                        const Text(
                          'Preference options are unavailable. '
                          'Go back and reload preferences.',
                        )
                      else
                        // PREFERENCES FORM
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
                              // Backend ki har preference
                              // ke liye dropdown create karo
                              for (int i = 0; i < _preferences.length; i++)
                                _buildPreferenceInput(i),
                            ],
                          ),
                        ),

                      const SizedBox(height: 15),

                      const Text(
                        'Select No preference to remove '
                        'a previously saved preference.\n\n'
                        'Preferences do not set departure '
                        'times or seats for an individual ride.',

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

        // STICKY SAVE BUTTON
        bottomNavigationBar: SafeArea(
          top: false,

          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

            child: SizedBox(
              width: double.infinity,
              height: 54,

              child: ElevatedButton(
                onPressed: _isSaving || !_validCatalog
                    ? null
                    : _savePreferences,

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,

                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Save Preferences',

                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
