import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';

class DriverEligibilityCard extends StatelessWidget {
  final bool isVerified;
  final VoidCallback onViewVerification;

  const DriverEligibilityCard({
    super.key,
    required this.isVerified,
    required this.onViewVerification,
  });

  @override
  Widget build(BuildContext context) {
    // Agar verification complete hai to green, warna orange
    final Color statusColor = isVerified ? Colors.green : AppColors.orange;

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
            // SECTION 1: Card heading aur icon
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
                  isVerified
                      ? Icons.verified_user_outlined
                      : Icons.shield_outlined,
                  color: statusColor,
                ),
              ],
            ),

            const SizedBox(height: 14),

            // SECTION 2: Dynamic verification status
            Row(
              children: [
                Icon(
                  isVerified ? Icons.check_circle_outline : Icons.info_outline,
                  color: statusColor,
                  size: 20,
                ),

                const SizedBox(width: 8),

                Text(
                  isVerified ? 'Verified' : 'Verification Required',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // SECTION 3: Status ke mutabiq description
            Text(
              isVerified
                  ? 'Your driver verification is complete. '
                        'You can now offer rides.'
                  : 'Complete your driver verification '
                        'to start offering rides on HumRah.',
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 18),

            // SECTION 4: Verification details open karne ka button
            SizedBox(
              width: double.infinity,
              height: 48,

              child: ElevatedButton(
                // Parent screen decide karegi button par kya karna hai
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
                  isVerified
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
        ),
      ),
    );
  }
}
