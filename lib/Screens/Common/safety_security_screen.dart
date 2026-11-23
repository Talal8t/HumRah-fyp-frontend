import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/account_verification_screen.dart';
import 'package:fyp/Screens/Common/change_password_screen.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'emergency_contacts_screen.dart';

class SafetySecurityScreen extends StatefulWidget {
  // Email aur phone ke actual verification statuses
  final bool isEmailVerified;
  final String? phoneNumber;
  final bool isPhoneVerified;
  final String email;
  // Bina model ke existing emergency contacts
  final List<Map<String, dynamic>> initialEmergencyContacts;

  // Updated contacts parent screen ko bhejne ke liye
  final ValueChanged<List<Map<String, dynamic>>>? onEmergencyContactsChanged;

  // Future screens ke liye optional callbacks
  final VoidCallback? onChangePasswordTap;
  final VoidCallback? onAccountVerificationTap;

  const SafetySecurityScreen({
    super.key,
    this.isEmailVerified = false,
    this.phoneNumber,
    this.isPhoneVerified = false,
    this.initialEmergencyContacts = const [],
    this.onEmergencyContactsChanged,
    this.onChangePasswordTap,
    this.onAccountVerificationTap,
    this.email = '',
  });

  @override
  State<SafetySecurityScreen> createState() => _SafetySecurityScreenState();
}

class _SafetySecurityScreenState extends State<SafetySecurityScreen> {
  // Contacts isi screen ki memory mein temporarily rahenge
  late List<Map<String, dynamic>> _contacts;

  @override
  void initState() {
    super.initState();

    // Parent ki original list modify nahi karni
    _contacts = widget.initialEmergencyContacts
        .map((contact) => Map<String, dynamic>.from(contact))
        .toList();
  }

  // Temporary message dikhane ka reusable function
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'safety_security_screen.dart:62',
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Emergency Contacts screen open karo
  void _openEmergencyContacts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmergencyContactsScreen(
          initialContacts: _contacts,

          onChanged: (updatedContacts) {
            if (!mounted) return;

            // Updated list UI ki current state mein rakho
            setState(() {
              _contacts = updatedContacts
                  .map((contact) => Map<String, dynamic>.from(contact))
                  .toList();
            });

            // Parent ko bhi changes inform karo
            widget.onEmergencyContactsChanged?.call(
              _contacts
                  .map((contact) => Map<String, dynamic>.from(contact))
                  .toList(),
            );
          },
        ),
      ),
    );
  }

  // Dynamic account verification summary
  String get _verificationSummary {
    final emailStatus = widget.isEmailVerified
        ? 'Email verified'
        : 'Email not verified';

    final hasPhone =
        widget.phoneNumber != null && widget.phoneNumber!.trim().isNotEmpty;

    final String phoneStatus;

    if (!hasPhone) {
      phoneStatus = 'Phone not added';
    } else if (widget.isPhoneVerified) {
      phoneStatus = 'Phone verified';
    } else {
      phoneStatus = 'Phone not verified';
    }

    return '$emailStatus · $phoneStatus';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      // ====================================
      // MAIN BODY
      // ====================================
      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah topbar reuse karo
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                _showMessage('Safety tools will be connected later');
              },
            ),

            // Choti screens par content scroll hoga
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // SCREEN TITLE
                    const Text(
                      'Safety & Security',
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // FIGMA HELPER TEXT
                    const Text(
                      'Protect your account and manage safety settings.',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ====================================
                    // CARD 1: CHANGE PASSWORD
                    // ====================================
                    ContactActionTile(
                      title: 'Change password',
                      subtitle: 'Update your account password securely',

                      onTap:
                          widget.onChangePasswordTap ??
                          () {
                            // Common password screen open karo
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ChangePasswordScreen(),
                              ),
                            );
                          },
                    ),

                    const SizedBox(height: 15),

                    // ====================================
                    // CARD 2: ACCOUNT VERIFICATION
                    // ====================================
                    ContactActionTile(
                      title: 'Account verification',
                      subtitle: _verificationSummary,

                      onTap:
                          widget.onAccountVerificationTap ??
                          () {
                            // Email aur phone ke statuses pass karo
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AccountVerificationScreen(
                                  email: widget.email,
                                  phoneNumber: widget.phoneNumber,
                                  isEmailVerified: widget.isEmailVerified,
                                  isPhoneVerified: widget.isPhoneVerified,
                                ),
                              ),
                            );
                          },
                    ),

                    const SizedBox(height: 15),

                    // ====================================
                    // CARD 3: EMERGENCY CONTACTS
                    // ====================================
                    ContactActionTile(
                      title: 'Emergency contacts',
                      subtitle: 'Manage your trusted contacts',
                      onTap: _openEmergencyContacts,
                    ),

                    const SizedBox(height: 15),

                    // ====================================
                    // CARD 4: ACCOUNT SECURITY INFORMATION
                    // ====================================
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFEFC),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),

                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Account security',
                            style: TextStyle(
                              color: AppColors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          SizedBox(height: 9),

                          Text(
                            'Use verified contact information and '
                            'avoid sharing your password or '
                            'authentication codes.',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
    );
  }
}
