import 'package:flutter/material.dart';

import 'package:fyp/models/location_result.dart';
import 'package:fyp/theme/app_colors.dart';

class LocationSuggestions extends StatelessWidget {
  final List<LocationResult> locations;

  final bool isLoading;

  final String? errorMessage;

  final String title;

  final ValueChanged<LocationResult> onSelected;

  final VoidCallback onClose;

  const LocationSuggestions({
    super.key,
    required this.locations,
    required this.isLoading,
    required this.errorMessage,
    required this.title,
    required this.onSelected,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,

      borderRadius: BorderRadius.circular(16),

      clipBehavior: Clip.antiAlias,

      child: ListView(
        padding: const EdgeInsets.all(12),

        children: [
          // Suggestions ki heading
          Row(
            children: [
              Expanded(
                child: Text(
                  title,

                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
              ),

              IconButton(
                onPressed: onClose,

                icon: const Icon(Icons.close),

                color: AppColors.grey,
              ),
            ],
          ),

          const Divider(),

          // API request chal rahi hai
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(16),

              child: Center(
                child: CircularProgressIndicator(color: AppColors.orange),
              ),
            )
          // Backend request fail ho gayi
          else if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(12),

              child: Text(
                errorMessage!,

                textAlign: TextAlign.center,

                style: const TextStyle(color: AppColors.grey, fontSize: 13),
              ),
            )
          // Database mein matching location nahi mili
          else if (locations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),

              child: Text(
                'No matching locations found.',

                textAlign: TextAlign.center,

                style: TextStyle(color: AppColors.grey, fontSize: 13),
              ),
            )
          // Actual database search results
          else
            for (final location in locations) ...[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),

                leading: const Icon(
                  Icons.location_on_outlined,

                  color: AppColors.orange,
                ),

                title: Text(
                  location.name,

                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),

                // Backend se actual category show karo
                subtitle: Text(
                  location.category,

                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),

                trailing: const Icon(
                  Icons.arrow_outward,

                  size: 18,

                  color: AppColors.grey,
                ),

                onTap: () {
                  // Selected location parent ko return karo
                  onSelected(location);
                },
              ),

              const Divider(height: 1),
            ],
        ],
      ),
    );
  }
}
