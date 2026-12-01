import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'package:fyp/models/user_profile.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

import 'add_change_phone_screen.dart';
import 'change_email_screen.dart';

class AccountVerificationScreen extends StatefulWidget {
  // Existing screens ke saath compatibility ke liye
  final String email;
  final String? phoneNumber;
  final bool isEmailVerified;
  final bool isPhoneVerified;

  const AccountVerificationScreen({
    super.key,
    this.email = '',
    this.phoneNumber,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
  });

  @override
  State<AccountVerificationScreen> createState() =>
      _AccountVerificationScreenState();
}

class _AccountVerificationScreenState extends State<AccountVerificationScreen> {
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Actual backend profile
  UserProfile? _profile;

  // Loading aur error states
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Screen open hone par actual verification status lo
    loadVerificationStatus();
  }

  // =====================================
  // LOAD VERIFICATION STATUS
  // =====================================

  Future<void> loadVerificationStatus() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Actual profile API call
      final profile = await profileService.getMyProfile();

      if (!mounted) return;

      setState(() {
        _profile = profile;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _profile = null;
        _errorMessage = 'Unable to load verification status.';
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
  // ADD / CHANGE EMAIL
  // =====================================

  Future<void> _openEmailScreen() async {
    if (_isLoading || _profile == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChangeEmailScreen(
          currentEmail: _profile?.email ?? '',
          isEmailVerified: _profile?.emailVerified ?? false,
        ),
      ),
    );

    if (!mounted) return;

    // Updated email aur verification status lo
    await loadVerificationStatus();
  }

  // =====================================
  // ADD / CHANGE PHONE
  // =====================================

  Future<void> _openPhoneScreen() async {
    if (_isLoading || _profile == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddChangePhoneScreen(currentPhoneNumber: _profile?.phoneNumber),
      ),
    );

    if (!mounted) return;

    // Updated phone aur verification status lo
    await loadVerificationStatus();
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
    // Actual backend email aur phone
    final email = _profile?.email ?? '';
    final phone = _profile?.phoneNumber ?? '';

    final bool hasEmail = email.trim().isNotEmpty;

    final bool hasPhone = phone.trim().isNotEmpty;

    // Verification backend se receive karo
    final bool emailVerified = hasEmail && _profile?.emailVerified == true;

    final bool phoneVerified = hasPhone && _profile?.phoneVerified == true;

    // EMAIL STATUS
    final String emailStatus;

    if (!hasEmail) {
      emailStatus = 'Not added · Not verified';
    } else if (emailVerified) {
      emailStatus = 'Verified (offline) · $email';
    } else {
      emailStatus = 'Not verified · $email';
    }

    // PHONE STATUS
    final String phoneStatus;

    if (!hasPhone) {
      phoneStatus = 'Not added · Not verified';
    } else if (phoneVerified) {
      phoneStatus = 'Verified (offline) · $phone';
    } else {
      phoneStatus = 'Not verified · $phone';
    }

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // HUMRAH TOPBAR
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Safety tools will be connected later'),
                  ),
                );
              },
            ),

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
                          onPressed: loadVerificationStatus,

                          child: const Text(
                            'Retry',
                            style: TextStyle(color: AppColors.orange),
                          ),
                        ),
                      ),
                    ]
                    // SUCCESS STATE
                    else ...[
                      // VERIFICATION STATUS CARD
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

                            // Actual email verification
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

                            // Actual phone verification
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

                      // ADD / CHANGE EMAIL
                      ContactActionTile(
                        title: hasEmail
                            ? 'Change email address'
                            : 'Add email address',

                        subtitle: hasEmail
                            ? 'Update your registered email'
                            : 'Add an email to your account',

                        onTap: _openEmailScreen,
                      ),

                      const SizedBox(height: 15),

                      // ADD / CHANGE PHONE
                      ContactActionTile(
                        title: hasPhone
                            ? 'Change phone number'
                            : 'Add phone number',

                        subtitle: hasPhone
                            ? 'Update your registered phone number'
                            : 'Add a phone number to your account',

                        onTap: _openPhoneScreen,
                      ),

                      const SizedBox(height: 15),

                      // OFFLINE VERIFICATION INFORMATION
                      const Text(
                        'Contact confirmation is handled '
                        'in offline demo mode. '
                        'Email and SMS OTP verification '
                        'are not currently available.',

                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                          height: 1.5,
                        ),
                      ),
                    ],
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
