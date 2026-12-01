import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/rider_trip_plan_service.dart';

class RiderPreferencesScreen extends StatefulWidget {
  const RiderPreferencesScreen({super.key});

  @override
  State<RiderPreferencesScreen> createState() => _RiderPreferencesScreenState();
}

class _RiderPreferencesScreenState extends State<RiderPreferencesScreen> {
  final api = ApiService();

  final session = SessionService();

  final formKey = GlobalKey<FormState>();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final tripService = RiderTripPlanService(protectedApi: protectedApi);

  List<Map<String, dynamic>> preferences = [];

  bool isLoading = true;
  bool isSaving = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadPreferences();
  }

  Future<void> loadPreferences() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await tripService.getRiderPreferences();

      if (!mounted) return;

      setState(() {
        preferences = result;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load preferences.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> savePreferences() async {
    if (isSaving || isLoading) return;

    if (formKey.currentState?.validate() != true) {
      return;
    }

    formKey.currentState!.save();

    final data = <Map<String, dynamic>>[];

    for (final preference in preferences) {
      final booleanValue = preference['booleanValue'];

      final numberValue = preference['numberValue'];

      // Unselected preferences send nahi karni
      if (booleanValue == null && numberValue == null) {
        continue;
      }

      data.add({
        'preferenceId': preference['preferenceId'],

        'booleanValue': booleanValue,

        'numberValue': numberValue,
      });
    }

    setState(() {
      isSaving = true;
    });

    try {
      await tripService.saveRiderPreferences(data);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Preferences saved.')));

      await loadPreferences();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Save could not be confirmed. '
            'Refreshing preferences.',
          ),
        ),
      );

      await loadPreferences();
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildPreference(Map<String, dynamic> preference) {
    final name =
        preference['preferenceName']?.toString() ??
        preference['preferenceCode']?.toString() ??
        'Preference';

    final type = preference['valueType']?.toString().toLowerCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            name,

            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 14),

          if (type == 'boolean') ...[
            DropdownButton<bool>(
              isExpanded: true,

              value: preference['booleanValue'] as bool?,

              hint: const Text('Not selected'),

              items: const [
                DropdownMenuItem(value: true, child: Text('Yes')),

                DropdownMenuItem(value: false, child: Text('No')),
              ],

              onChanged: (value) {
                setState(() {
                  preference['booleanValue'] = value;
                  preference['numberValue'] = null;
                });
              },
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  preference['booleanValue'] = null;
                });
              },

              child: const Text('Clear selection'),
            ),
          ] else if (type == 'number')
            TextFormField(
              initialValue: preference['numberValue']?.toString(),

              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),

              decoration: const InputDecoration(
                hintText: 'Enter value',
                border: OutlineInputBorder(),
              ),

              validator: (value) {
                final text = value?.trim() ?? '';

                if (text.isEmpty) return null;

                final number = double.tryParse(text);

                if (number == null || !number.isFinite || number < 0) {
                  return 'Enter a valid number';
                }

                return null;
              },

              onSaved: (value) {
                preference['numberValue'] = double.tryParse(
                  value?.trim() ?? '',
                );

                preference['booleanValue'] = null;
              },
            )
          else
            const Text('Unsupported preference type.'),
        ],
      ),
    );
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSaving,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,

          automaticallyImplyLeading: !isSaving,

          title: const Text('Rider Preferences'),
        ),

        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.orange),
              )
            : errorMessage != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Text(errorMessage!),

                    TextButton(
                      onPressed: loadPreferences,

                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : AbsorbPointer(
                absorbing: isSaving,

                child: Form(
                  key: formKey,

                  child: ListView(
                    padding: const EdgeInsets.all(20),

                    children: [
                      const Text(
                        'Your Travel Preferences',

                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (preferences.isEmpty)
                        const Text('No preferences available.'),

                      for (final preference in preferences)
                        buildPreference(preference),

                      if (preferences.isNotEmpty)
                        AppButton(
                          title: 'Save Preferences',

                          height: 54,

                          isLoading: isSaving,

                          onPressed: isSaving ? null : savePreferences,
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
