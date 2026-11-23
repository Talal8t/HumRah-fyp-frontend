import 'package:flutter/material.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'edit_driving_preferences_screen.dart';

class DrivingPreferencesScreen extends StatefulWidget {
  const DrivingPreferencesScreen({super.key});

  @override
  State<DrivingPreferencesScreen> createState() =>
      _DrivingPreferencesScreenState();
}

class _DrivingPreferencesScreenState extends State<DrivingPreferencesScreen> {
  static const _path = '/api/profile/driver/preferences';
  List<Map<String, dynamic>> _preferences = [];
  bool _loading = true;
  String? _error;

  bool get _hasPreferences =>
      _preferences.any((item) => item['booleanValue'] != null);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await HumrahApi.instance.request('GET', _path) as List;
      if (!mounted) return;
      setState(() => _preferences = data.cast<Map<String, dynamic>>());
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditScreen() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditDrivingPreferencesScreen(initialPreferences: _preferences),
      ),
    );
    if (mounted && saved == true) await _load();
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
                    if (_loading)
                      const Center(child: CircularProgressIndicator())
                    else if (_error != null)
                      TextButton(
                        onPressed: _load,
                        child: Text('$_error\nRetry'),
                      )
                    else if (!_hasPreferences)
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
                              'You can set your music and pet preferences here.',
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
                            for (final preference in _preferences)
                              _detail(
                                driverPreferenceLabel(preference),
                                switch (preference['booleanValue']) {
                                  true => 'Allowed',
                                  false => 'Not allowed',
                                  _ => 'No preference',
                                },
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
              onPressed: _loading || _error != null || _preferences.isEmpty
                  ? null
                  : _openEditScreen,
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
