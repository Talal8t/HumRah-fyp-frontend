import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/account_verification_screen.dart';
import 'package:fyp/Screens/Common/change_password_screen.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/recovery_code_dialog.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'emergency_contacts_screen.dart';

import 'package:fyp/models/user_profile.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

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
  // Backend services
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Backend se received actual data
  UserProfile? _profile;

  List<Map<String, dynamic>> _contacts = [];

  // Loading aur error states
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Screen open hone par actual data retrieve karo
    loadSafetyInformation();
  }

  // Actual Change Password screen open karo
  void _openChangePassword() {
    if (_isLoading) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
    );
  }
  // ==========================================
  // LOAD SAFETY INFORMATION
  // ==========================================

  Future<void> loadSafetyInformation() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Actual profile retrieve karo
      final profile = await profileService.getMyProfile();

      if (!mounted) return;

      // Actual emergency contacts retrieve karo
      final contacts = await profileService.getEmergencyContacts();

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _contacts = contacts;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _profile = null;
        _contacts = [];
        _errorMessage = 'Unable to load safety information.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // ==========================================
  // RECOVERY CODE
  // ==========================================

  void _openRecoveryCode() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const RecoveryCodeDialog();
      },
    );
  }

  // ==========================================
  // EMERGENCY CONTACTS
  // ==========================================

  Future<void> _openEmergencyContacts() async {
    if (_isLoading) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EmergencyContactsScreen()),
    );

    if (!mounted) return;

    // Wapas aane par latest contacts retrieve karo
    await loadSafetyInformation();
  }

  // ==========================================
  // ACCOUNT VERIFICATION SUMMARY
  // ==========================================

  String get _verificationSummary {
    final email = _profile?.email ?? '';
    final phone = _profile?.phoneNumber ?? '';

    String emailStatus;
    String phoneStatus;

    // Email status backend se decide karo
    if (email.trim().isEmpty) {
      emailStatus = 'Email not added';
    } else if (_profile?.emailVerified == true) {
      emailStatus = 'Email verified (offline)';
    } else {
      emailStatus = 'Email not verified';
    }

    // Phone status backend se decide karo
    if (phone.trim().isEmpty) {
      phoneStatus = 'Phone not added';
    } else if (_profile?.phoneVerified == true) {
      phoneStatus = 'Phone verified (offline)';
    } else {
      phoneStatus = 'Phone not verified';
    }

    return '$emailStatus · $phoneStatus';
  }

  // ==========================================
  // EMERGENCY CONTACTS SUMMARY
  // ==========================================

  String get _emergencySummary {
    final count = _contacts.length;

    if (count == 0) {
      return 'No emergency contacts added';
    }

    // Backend ki list mein primary contact check karo
    final hasPrimary = _contacts.any((contact) => contact['isPrimary'] == true);

    final contactText = count == 1 ? 'contact' : 'contacts';

    return '$count $contactText · '
        '${hasPrimary ? "Primary contact added" : "No primary contact"}';
  }

  // Account Verification screen open karo
  Future<void> _openAccountVerification() async {
    if (_isLoading || _profile == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AccountVerificationScreen(),
      ),
    );

    if (!mounted) return;

    // Latest account verification information lo
    await loadSafetyInformation();
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // ==========================================
  // SCREEN UI
  // ==========================================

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

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                _showMessage('Safety tools will be connected later');
              },
            ),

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

                    const Text(
                      'Protect your account and manage safety settings.',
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
                          onPressed: loadSafetyInformation,
                          child: const Text(
                            'Retry',
                            style: TextStyle(color: AppColors.orange),
                          ),
                        ),
                      ),
                    ]
                    // SUCCESS STATE
                    else ...[
                      ContactActionTile(
                        title: 'Change password',
                        subtitle: 'Update your account password securely',
                        onTap: _openChangePassword,
                      ),

                      const SizedBox(height: 15),

                      ContactActionTile(
                        title: 'Recovery code',
                        subtitle:
                            'Recover your account if you forget your password',
                        onTap: _openRecoveryCode,
                      ),

                      const SizedBox(height: 15),

                      ContactActionTile(
                        title: 'Account verification',
                        subtitle: _verificationSummary,
                        onTap: _openAccountVerification,
                      ),

                      const SizedBox(height: 15),

                      ContactActionTile(
                        title: 'Emergency contacts',
                        subtitle: _emergencySummary,
                        onTap: _openEmergencyContacts,
                      ),

                      const SizedBox(height: 15),

                      // ACCOUNT SECURITY CARD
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
                              'Use trusted contact information and '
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
