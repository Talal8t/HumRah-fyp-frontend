import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/edit_driving_preferences_screen.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

class DrivingPreferencesScreen extends StatefulWidget {
  const DrivingPreferencesScreen({super.key});

  @override
  State<DrivingPreferencesScreen> createState() =>
      _DrivingPreferencesScreenState();
}

class _DrivingPreferencesScreenState extends State<DrivingPreferencesScreen> {
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Backend se received available preferences
  List<Map<String, dynamic>> _preferences = [];

  // Loading aur error states
  bool _isLoading = true;
  String? _errorMessage;

  // =====================================
  // CHECK SAVED PREFERENCES
  // =====================================

  List<Map<String, dynamic>> get _savedPreferences {
    // Sirf configured preferences retrieve karo
    return _preferences.where((preference) {
      return preference['booleanValue'] != null ||
          preference['numberValue'] != null;
    }).toList();
  }

  // Check karo user ne koi preference save ki hai
  bool get _hasPreferences => _savedPreferences.isNotEmpty;

  @override
  void initState() {
    super.initState();

    // Screen open hone par backend se data lo
    loadPreferences();
  }

  // =====================================
  // LOAD PREFERENCES
  // =====================================

  Future<void> loadPreferences() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Actual driver preferences retrieve karo
      final preferences = await profileService.getDriverPreferences();

      if (!mounted) return;

      setState(() {
        _preferences = preferences;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _preferences = [];
        _errorMessage = 'Unable to load driving preferences.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =====================================
  // DISPLAY PREFERENCE VALUE
  // =====================================

  String _getPreferenceValue(Map<String, dynamic> preference) {
    final type = preference['valueType']?.toString().trim().toLowerCase();

    // Boolean preference
    if (type == 'boolean') {
      final value = preference['booleanValue'];

      if (value == null) {
        return 'Not configured';
      }

      return value == true ? 'Yes' : 'No';
    }

    // Number preference
    if (type == 'number') {
      final value = preference['numberValue'];

      if (value == null) {
        return 'Not configured';
      }

      return value.toString();
    }

    return 'Unsupported preference';
  }

  // Edit preferences screen open karo
  Future<void> _openEditScreen() async {
    if (_isLoading || _errorMessage != null || _preferences.isEmpty) {
      return;
    }

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditDrivingPreferencesScreen(initialPreferences: _preferences),
      ),
    );

    if (!mounted) return;

    // Database se latest saved preferences retrieve karo
    await loadPreferences();
  }

  // =====================================
  // REUSABLE DETAIL WIDGET
  // =====================================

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

  // =====================================
  // EMPTY PREFERENCES CARD
  // =====================================

  Widget _buildEmptyCard() {
    return Container(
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
          const Icon(Icons.tune, color: AppColors.orange, size: 26),

          const SizedBox(height: 12),

          Text(
            _preferences.isEmpty
                ? 'No driving preference options available.'
                : 'No driving preferences configured.',

            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _preferences.isEmpty
                ? 'No options were returned by the server.'
                : 'You can configure your driving preferences later.',

            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SAVED PREFERENCES CARD
  // =====================================

  Widget _buildSavedCard() {
    // Tamam available preferences display karo
    final saved = _preferences;
    return Container(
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
          const Icon(Icons.tune, color: AppColors.orange, size: 26),

          const SizedBox(height: 12),

          Text(
            _hasPreferences
                ? 'Driving preferences saved'
                : 'Available driving preferences',

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 16),

          // Har saved preference dynamically display karo
          for (int i = 0; i < saved.length; i++) ...[
            _detail(
              saved[i]['preferenceName']?.toString() ?? 'Preference',

              _getPreferenceValue(saved[i]),
            ),

            // Last item ke baad divider nahi lagana
            if (i < saved.length - 1) ...[
              const Divider(color: AppColors.border),

              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }

  // =====================================
  // OPTIONAL INFORMATION CARD
  // =====================================

  Widget _buildInformationCard() {
    return Container(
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

            style: TextStyle(color: AppColors.grey, fontSize: 12, height: 1.5),
          ),
        ],
      ),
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
    final bool canEdit =
        !_isLoading && _errorMessage == null && _preferences.isNotEmpty;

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

                    // LOADING STATE
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),

                          child: CircularProgressIndicator(
                            color: AppColors.orange,
                          ),
                        ),
                      )
                    // ERROR STATE
                    else if (_errorMessage != null) ...[
                      Center(
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                      ),

                      Center(
                        child: TextButton(
                          onPressed: loadPreferences,

                          child: const Text(
                            'Retry',
                            style: TextStyle(color: AppColors.orange),
                          ),
                        ),
                      ),
                    ]
                    // EMPTY STATE
                    else if (_preferences.isEmpty)
                      _buildEmptyCard()
                    // SAVED PREFERENCES
                    else
                      _buildSavedCard(),

                    const SizedBox(height: 15),

                    _buildInformationCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // STICKY ADD / EDIT BUTTON
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

          child: SizedBox(
            height: 54,
            width: double.infinity,

            child: ElevatedButton(
              onPressed: canEdit ? _openEditScreen : null,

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
