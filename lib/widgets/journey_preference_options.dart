import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';

// Database IDs hardcode nahi karni. Server se actual definitions lo.
class JourneyPreferences {
  static const codes = [
    'JOURNEY_SMOKING_ALLOWED',
    'DRIVER_MUSIC_ALLOWED',
    'DRIVER_PETS_ALLOWED',
    'DRIVER_AC_AVAILABLE',
    'DRIVER_QUIET_RIDE',
  ];

  static bool isAc(Map<String, dynamic> preference) =>
      preference['preferenceCode'] == 'DRIVER_AC_AVAILABLE';

  // Missing ya duplicate definition par form ko silently enable nahi karna.
  static List<Map<String, dynamic>> validateCatalog(
    List<Map<String, dynamic>> source,
  ) {
    final result = <Map<String, dynamic>>[];
    final ids = <int>{};
    final seenCodes = <String>{};
    for (final preference in source) {
      final code = preference['preferenceCode'];
      if (code is! String || !codes.contains(code)) continue;
      final id = preference['preferenceId'];
      final value = preference['booleanValue'];
      if (id is! int ||
          id <= 0 ||
          !ids.add(id) ||
          !seenCodes.add(code) ||
          preference['valueType'] != 'Boolean' ||
          (value != null && value is! bool)) {
        throw StateError('Invalid journey preference catalog.');
      }
      result.add(Map<String, dynamic>.from(preference));
    }
    if (seenCodes.length != codes.length) {
      throw StateError('Some journey preferences are unavailable.');
    }
    result.sort(
      (a, b) => codes
          .indexOf(a['preferenceCode'] as String)
          .compareTo(codes.indexOf(b['preferenceCode'] as String)),
    );
    return result;
  }

  static String title(Map<String, dynamic> preference) {
    switch (preference['preferenceCode']) {
      case 'JOURNEY_SMOKING_ALLOWED':
        return 'Smoking';
      case 'DRIVER_MUSIC_ALLOWED':
        return 'Music';
      case 'DRIVER_PETS_ALLOWED':
        return 'Pets';
      case 'DRIVER_AC_AVAILABLE':
        return 'Air Conditioning';
      case 'DRIVER_QUIET_RIDE':
        return 'Quiet Ride';
      default:
        return preference['preferenceName']?.toString() ?? 'Preference';
    }
  }

  static String valueText(Map<String, dynamic> preference, bool? value) {
    if (value == null) return 'No preference';
    if (isAc(preference) ||
        preference['preferenceCode'] == 'DRIVER_QUIET_RIDE') {
      return value ? 'Yes' : 'No';
    }
    return value ? 'Allowed' : 'Not allowed';
  }
}

// Driver ki existing ChoiceChip aur SwitchListTile design dono taraf reuse karo.
class JourneyPreferenceOptions extends StatelessWidget {
  final Map<String, dynamic> preference;
  final bool? value;
  final bool allowCompromise;
  final bool isDriver;
  final ValueChanged<bool?> onChanged;
  final ValueChanged<bool> onCompromiseChanged;

  const JourneyPreferenceOptions({
    super.key,
    required this.preference,
    required this.value,
    required this.allowCompromise,
    required this.isDriver,
    required this.onChanged,
    required this.onCompromiseChanged,
  });

  @override
  Widget build(BuildContext context) {
    final driverAc = isDriver && JourneyPreferences.isAc(preference);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          JourneyPreferences.title(preference),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        if (driverAc)
          const Text(
            'Select actual AC availability, or leave it unspecified.',
            style: TextStyle(fontSize: 11, color: AppColors.grey),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in <bool?>[true, false, null])
              ChoiceChip(
                label: Text(
                  driverAc && option != null
                      ? (option ? 'Available' : 'Unavailable')
                      : JourneyPreferences.valueText(preference, option),
                ),
                selected: value == option,
                selectedColor: const Color(0xFFFFE4CE),
                onSelected: (_) => onChanged(option),
              ),
          ],
        ),
        // AC driver ki actual capability hai, isay compromise nahi karna.
        if (value != null && !driverAc)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Allow compromise',
              style: TextStyle(fontSize: 13),
            ),
            subtitle: const Text(
              'Consider compatible journeys with different preferences.',
              style: TextStyle(fontSize: 11),
            ),
            value: allowCompromise,
            activeThumbColor: AppColors.orange,
            onChanged: onCompromiseChanged,
          ),
        const Divider(),
        const SizedBox(height: 10),
      ],
    );
  }
}
