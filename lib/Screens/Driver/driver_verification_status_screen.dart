import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/driver_documents_screen.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

class DriverVerificationStatusScreen extends StatelessWidget {
  // Driver ka offline verification status
  final bool isVerified;

  // Verification record ki date (optional)
  final DateTime? verifiedOn;

  // Parent screen navigation decide karegi
  final VoidCallback? onCompleteVerificationTap;
  final VoidCallback? onDocumentsTap;

  const DriverVerificationStatusScreen({
    super.key,
    required this.isVerified,
    this.verifiedOn,
    this.onCompleteVerificationTap,
    this.onDocumentsTap,
  });

  // Date ko readable format mein display karo
  String get _displayDate {
    if (verifiedOn == null) {
      return 'Date unavailable';
    }

    final date = verifiedOn!;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // Figma ke repeated detail fields ko reusable banao
  Widget _detail({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          value,
          style: const TextStyle(
            color: AppColors.black,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Documents & Licenses screen open karne ka function
  void _openDocuments(BuildContext context) {
    // Agar parent ne navigation callback diya hai to woh use karo
    if (onDocumentsTap != null) {
      onDocumentsTap!();
      return;
    }

    // Warna directly Driver Documents screen open karo
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DriverDocumentsScreen()),
    );
  }

  // Future mein existing Driver Verification form se connect hoga
  // Driver verification incomplete hone par required documents open karo
  void _completeVerification(BuildContext context) {
    // Parent ka custom verification flow ho to use run karo
    if (onCompleteVerificationTap != null) {
      onCompleteVerificationTap!();
      return;
    }

    // Filhal document checklist complete karne ke liye
    // Driver Documents screen open karo
    _openDocuments(context);
  }

  @override
  Widget build(BuildContext context) {
    // Status ke hisaab se colors update karo
    final Color statusColor = isVerified
        ? const Color(0xFF20816B)
        : const Color(0xFFAD531D);

    final Color statusBackground = isVerified
        ? const Color(0xFFE5F3ED)
        : const Color(0xFFFFF0E4);

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah header reuse karo
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  HumrahSnackBar(
                    source: 'driver_verification_status_screen.dart:126',
                    content: Text('Safety tools will be connected later'),
                  ),
                );
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SCREEN HEADING
                    const Text(
                      'Driver Verification',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Check your identity verification and '
                      'publishing eligibility.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // ==================================
                    // IDENTITY VERIFICATION CARD
                    // ==================================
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
                          const Text(
                            'Identity Verification',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                            ),
                          ),

                          const SizedBox(height: 13),

                          // DYNAMIC STATUS BANNER
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 11,
                            ),

                            decoration: BoxDecoration(
                              color: statusBackground,
                              borderRadius: BorderRadius.circular(10),
                            ),

                            child: Row(
                              children: [
                                Icon(
                                  isVerified
                                      ? Icons.check_circle_outline
                                      : Icons.info_outline,
                                  color: statusColor,
                                  size: 19,
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Text(
                                    isVerified
                                        ? 'VERIFIED (OFFLINE DEMO)'
                                        : 'VERIFICATION REQUIRED',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 13),

                          // STATUS DESCRIPTION
                          Text(
                            isVerified
                                ? 'Your required driver information '
                                      'and documents passed the HumRah '
                                      'offline demo validation.'
                                : 'Complete your required identity, '
                                      'driving documents and vehicle '
                                      'information to become eligible.',
                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 13),

                          // VERIFICATION DATE
                          _detail(
                            label: isVerified ? 'VERIFIED ON' : 'SUBMISSION',
                            value: isVerified ? _displayDate : 'Not completed',
                          ),

                          const SizedBox(height: 13),

                          const Divider(color: AppColors.border, height: 1),

                          const SizedBox(height: 13),

                          // DOCUMENT STATUS
                          _detail(
                            label: 'DOCUMENT VALIDATION',
                            value: isVerified
                                ? 'Passed (offline demo)'
                                : 'Incomplete',
                          ),

                          const SizedBox(height: 13),

                          // OUTSTANDING REQUIREMENTS
                          _detail(
                            label: 'OUTSTANDING',
                            value: isVerified
                                ? 'None'
                                : 'Required driver information, '
                                      'documents or vehicle details',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ==================================
                    // PUBLISHING ELIGIBILITY CARD
                    // ==================================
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
                          Text(
                            isVerified
                                ? 'Eligible to offer rides'
                                : 'Publishing currently unavailable',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            isVerified
                                ? 'Your offline demo verification '
                                      'is complete. You can now offer '
                                      'rides on HumRah.'
                                : 'Complete the required driver '
                                      'verification steps before '
                                      'publishing a ride.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ==================================
                    // DOCUMENTS & LICENSES NAVIGATION
                    // ==================================
                    ContactActionTile(
                      title: 'Documents & Licenses',
                      subtitle: 'Review your required documents',
                      onTap: () => _openDocuments(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ==================================
      // STICKY BOTTOM ACTION
      // ==================================
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

          child: SizedBox(
            width: double.infinity,
            height: 54,

            child: ElevatedButton(
              onPressed: () {
                if (isVerified) {
                  _openDocuments(context);
                } else {
                  _completeVerification(context);
                }
              },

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
                    ? 'View Documents & Licenses'
                    : 'Complete Verification',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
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
