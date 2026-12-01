import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/models/user_profile.dart';

class DriverEligibilityCard extends StatelessWidget {
  // Backend se complete driver eligibility information
  final DriverEligibility? eligibility;
  final VoidCallback onViewVerification;

  const DriverEligibilityCard({
    super.key,
    required this.eligibility,
    required this.onViewVerification,
  });
  // Backend requirements ko readable text mein convert karo
  String getRequirementLabel(String requirement) {
    switch (requirement) {
      case 'DriverVerification':
        return 'Complete driver verification';

      case 'VerifiedVehicle':
        return 'Add an eligible verified vehicle';

      case 'EmergencyContact':
        return 'Add an emergency contact';

      default:
        return requirement;
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    // Backend eligibility object hasil karo
    final data = eligibility;

    // Backend ka actual publishing status
    final bool canPublishRide = data?.canPublishRide ?? false;

    // Eligible driver ke liye green, warna orange
    final Color statusColor = canPublishRide ? Colors.green : AppColors.orange;

    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // SECTION 1: Card heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text(
                  'Driver Eligibility',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),

                Icon(
                  canPublishRide
                      ? Icons.verified_user_outlined
                      : Icons.shield_outlined,

                  color: statusColor,
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Agar backend eligibility available nahi hai
            if (data == null)
              const Text(
                'Driver eligibility is unavailable. '
                'Please check your current mode.',

                style: TextStyle(fontSize: 13, color: AppColors.grey),
              )
            else ...[
              // SECTION 2: Actual publishing eligibility
              Text(
                canPublishRide
                    ? 'Eligible to Offer Rides'
                    : 'Not Eligible to Offer Rides',

                style: TextStyle(
                  color: statusColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              // Actual driver verification status
              Text(
                data.status == 'VerificationRequired'
                    ? 'Verification Required'
                    : data.status,

                style: const TextStyle(fontSize: 13, color: AppColors.grey),
              ),

              const SizedBox(height: 10),

              // SECTION 3: Verified vehicle status
              Row(
                children: [
                  Icon(
                    data.hasVerifiedVehicle
                        ? Icons.check_circle_outline
                        : Icons.info_outline,

                    color: data.hasVerifiedVehicle
                        ? Colors.green
                        : AppColors.orange,

                    size: 18,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      data.hasVerifiedVehicle
                          ? 'Verified vehicle available'
                          : 'No eligible verified vehicle',

                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ],
              ),

              // SECTION 4: Missing requirements
              if (data.missingRequirements.isNotEmpty) ...[
                const SizedBox(height: 16),

                const Text(
                  'Missing Requirements',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                // Har missing requirement display karo
                for (String requirement in data.missingRequirements)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.orange,
                          size: 16,
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            getRequirementLabel(requirement),

                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],

              // Tamam eligibility requirements complete hain
              if (canPublishRide)
                const Text(
                  'Your driver eligibility requirements '
                  'are complete.',

                  style: TextStyle(fontSize: 13, color: AppColors.grey),
                ),

              const SizedBox(height: 18),

              // SECTION 5: Verification button
              SizedBox(
                width: double.infinity,
                height: 48,

                child: ElevatedButton(
                  onPressed: onViewVerification,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: Text(
                    data.driverVerified
                        ? 'View Verification Details'
                        : 'Complete Verification',

                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
