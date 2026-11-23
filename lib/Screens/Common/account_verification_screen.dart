import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'add_change_phone_screen.dart';

class AccountVerificationScreen extends StatelessWidget {
  // Common user information
  final String email;
  final String? phoneNumber;

  // Backend connect hone par ye statuses API se aayenge
  final bool isEmailVerified;
  final bool isPhoneVerified;

  const AccountVerificationScreen({
    super.key,
    required this.email,
    this.phoneNumber,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
  });

  @override
  Widget build(BuildContext context) {
    // =====================================
    // EMAIL STATUS
    // =====================================

    // Check karo email available hai ya nahi
    final bool hasEmail = email.trim().isNotEmpty;

    // Sirf available email verified show ho sakti hai
    final bool emailVerified = hasEmail && isEmailVerified;

    final String emailStatus;

    if (!hasEmail) {
      emailStatus = 'Not added · Not verified';
    } else if (emailVerified) {
      emailStatus = 'Verified · ${email.trim()}';
    } else {
      emailStatus = 'Not verified · ${email.trim()}';
    }

    // =====================================
    // PHONE STATUS
    // =====================================

    final bool hasPhone = phoneNumber != null && phoneNumber!.trim().isNotEmpty;

    final bool phoneVerified = hasPhone && isPhoneVerified;

    final String phoneStatus;

    if (!hasPhone) {
      phoneStatus = 'Not added · Not verified';
    } else if (phoneVerified) {
      phoneStatus = 'Verified · ${phoneNumber!.trim()}';
    } else {
      phoneStatus = 'Not verified · ${phoneNumber!.trim()}';
    }

    return Scaffold(
      backgroundColor: AppColors.cream,

      // =====================================
      // MAIN BODY
      // =====================================
      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah reusable topbar
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                // Previous screen par wapas jao
                Navigator.pop(context);
              },

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  HumrahSnackBar(
                    source: 'account_verification_screen.dart:89',
                    content: Text('Safety tools will be connected later'),
                  ),
                );
              },
            ),

            // Screen content scrollable rahega
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // SCREEN HEADING
                    const Text(
                      'Account Verification',
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'View which account contact methods are verified.',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // =====================================
                    // VERIFICATION STATUS CARD
                    // =====================================
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFEFC),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // EMAIL LABEL
                          const Text(
                            'EMAIL ADDRESS',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Dynamic email verification status
                          Text(
                            emailStatus,
                            style: TextStyle(
                              color: emailVerified
                                  ? const Color(0xFF20816B)
                                  : AppColors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // PHONE LABEL
                          const Text(
                            'PHONE NUMBER',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Dynamic phone verification status
                          Text(
                            phoneStatus,
                            style: TextStyle(
                              color: phoneVerified
                                  ? const Color(0xFF20816B)
                                  : AppColors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // =====================================
                    // ADD / CHANGE PHONE ACTION
                    // =====================================

                    // Existing generic ContactActionTile reuse karo
                    ContactActionTile(
                      title: hasPhone
                          ? 'Change phone number'
                          : 'Add phone number',

                      subtitle: hasPhone
                          ? 'Update your phone and verify the new number'
                          : 'Verify your phone after adding it',

                      onTap: () {
                        // Existing Add / Change Phone screen open karo
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddChangePhoneScreen(
                              currentPhoneNumber: phoneNumber,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
