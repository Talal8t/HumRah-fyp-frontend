import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/add_change_phone_screen.dart';
import 'package:fyp/Screens/Common/emergency_contacts_screen.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'package:fyp/models/user_profile.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

import 'change_email_screen.dart';

class ContactInformationScreen extends StatefulWidget {
  final String email;
  final String? phoneNumber;
  final bool isEmailVerified;

  // Existing screens ke saath compatibility ke liye
  final int emergencyContactsCount;
  final bool hasPrimaryContact;
  final List<Map<String, dynamic>> initialEmergencyContacts;

  const ContactInformationScreen({
    super.key,
    required this.email,
    this.phoneNumber,
    this.isEmailVerified = false,
    this.emergencyContactsCount = 0,
    this.hasPrimaryContact = false,
    this.initialEmergencyContacts = const [],
  });

  @override
  State<ContactInformationScreen> createState() =>
      _ContactInformationScreenState();
}

class _ContactInformationScreenState extends State<ContactInformationScreen> {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);
  // Add ya Change Email screen open karo
  Future<void> _openEmailScreen() async {
    if (_profile == null || _isLoading) return;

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

    // Latest email aur verification status backend se lo
    await loadContactInformation();
  }

  // Add ya Change Phone screen open karo
  Future<void> _openPhoneScreen() async {
    if (_profile == null || _isLoading) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddChangePhoneScreen(currentPhoneNumber: _profile?.phoneNumber),
      ),
    );

    if (!mounted) return;

    // Latest number aur verification flag retrieve karo
    await loadContactInformation();
  }

  // Backend se received actual profile
  UserProfile? _profile;

  // Backend se received emergency contacts
  List<Map<String, dynamic>> _emergencyContacts = [];

  // Loading aur error states
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Screen open hote hi actual information retrieve karo
    loadContactInformation();
  }

  // ==========================================
  // LOAD CONTACT INFORMATION
  // ==========================================

  Future<void> loadContactInformation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Actual email, phone aur verification flags lo
      final profile = await profileService.getMyProfile();

      if (!mounted) return;

      // Actual emergency contacts retrieve karo
      final contacts = await profileService.getEmergencyContacts();

      if (!mounted) return;

      // Backend se received data state mein save karo
      setState(() {
        _profile = profile;
        _emergencyContacts = contacts;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _profile = null;
        _emergencyContacts = [];
        _errorMessage = 'Unable to load contact information.';
      });

      debugPrint('Contact information error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Emergency Contacts screen open karo
  Future<void> _openEmergencyContacts() async {
    if (_profile == null || _isLoading) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EmergencyContactsScreen()),
    );

    if (!mounted) return;

    // Wapas aane par updated contacts retrieve karo
    await loadContactInformation();
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    // HTTP client ki resources release karo
    api.close();

    super.dispose();
  }

  // ==========================================
  // SCREEN UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    // Backend se actual email aur phone number lo
    final email = _profile?.email ?? '';
    final phone = _profile?.phoneNumber ?? '';

    // Backend se actual verification status lo
    final bool isEmailVerified = _profile?.emailVerified ?? false;

    final bool isPhoneVerified = _profile?.phoneVerified ?? false;

    // EMAIL SUBTITLE
    final emailSubtitle = email.trim().isEmpty
        ? 'Not added · Add email address'
        : '$email · '
              '${isEmailVerified ? "Verified (offline)" : "Not verified"}';
    // PHONE SUBTITLE
    final phoneSubtitle = phone.trim().isEmpty
        ? 'Not added · Add phone number'
        : '$phone · '
              '${isPhoneVerified ? "Verified (offline)" : "Not verified"}';
    // Actual emergency contacts ki total quantity
    final count = _emergencyContacts.length;

    // Check karo koi primary contact available hai
    final hasPrimary = _emergencyContacts.any(
      (contact) => contact['isPrimary'] == true,
    );

    // EMERGENCY CONTACTS SUBTITLE
    final emergencySubtitle = count == 0
        ? 'No contacts added · Add required contact'
        : '$count ${count == 1 ? "contact" : "contacts"} · '
              '${hasPrimary ? "Primary contact added" : "No primary contact"}';

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // =============================
            // HUMRAH TOPBAR
            // =============================

            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Safety screen will be connected later'),
                  ),
                );
              },
            ),

            // =============================
            // MAIN CONTENT
            // =============================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // SCREEN TITLE
                    const Text(
                      'Contact Information',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // HELPER TEXT
                    const Text(
                      'Manage email, phone and your emergency contacts.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // =============================
                    // LOADING STATE
                    // =============================
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),

                          child: CircularProgressIndicator(
                            color: AppColors.orange,
                          ),
                        ),
                      )
                    // =============================
                    // ERROR STATE
                    // =============================
                    else if (_errorMessage != null) ...[
                      Center(
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Center(
                        child: TextButton(
                          onPressed: loadContactInformation,

                          child: const Text(
                            'Retry',
                            style: TextStyle(color: AppColors.orange),
                          ),
                        ),
                      ),
                    ]
                    // =============================
                    // SUCCESS STATE
                    // =============================
                    else ...[
                      // EMAIL ADDRESS
                      ContactActionTile(
                        title: 'Email address',
                        subtitle: emailSubtitle,
                        onTap: _openEmailScreen,
                      ),

                      const SizedBox(height: 15),

                      // PHONE NUMBER
                      ContactActionTile(
                        title: 'Phone number',
                        subtitle: phoneSubtitle,
                        onTap: _openPhoneScreen,
                      ),

                      const SizedBox(height: 15),

                      // EMERGENCY CONTACTS
                      ContactActionTile(
                        title: 'Emergency contacts',
                        subtitle: emergencySubtitle,
                        onTap: _openEmergencyContacts,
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
