import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'change_email_screen.dart';
import 'add_change_phone_screen.dart';
import 'emergency_contacts_screen.dart';

class ContactInformationScreen extends StatefulWidget {
  final String email;
  final ValueChanged<Map<String, dynamic>>? onChanged;
  final bool isPhoneVerified;
  final String? phoneNumber;
  final bool isEmailVerified;

  // Existing calls ki compatibility ke liye
  final int emergencyContactsCount;
  final bool hasPrimaryContact;

  // Model ke baghair initial list
  final List<Map<String, dynamic>> initialEmergencyContacts;

  const ContactInformationScreen({
    super.key,
    required this.email,
    this.onChanged,
    this.isPhoneVerified = false,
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
  late List<Map<String, dynamic>> _emergencyContacts;
  late String? _phoneNumber;
  late bool _isPhoneVerified;
  late String _email;
  late bool _isEmailVerified;
  @override
  void initState() {
    super.initState();
    // Parent se initial phone information lo
    _phoneNumber = widget.phoneNumber;

    // Abhi parent se phone verification flag nahi aa raha
    _isPhoneVerified = widget.isPhoneVerified;
    _email = widget.email;
    _isEmailVerified = widget.isEmailVerified;
    // Parent ki list ki copy rakho
    _emergencyContacts = widget.initialEmergencyContacts
        .map((c) => Map<String, dynamic>.from(c))
        .toList();
  }

  Future<void> _openPhoneScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddChangePhoneScreen(currentPhoneNumber: _phoneNumber),
      ),
    );

    // Cancel hone par result null hoga
    if (!mounted || result == null) return;

    setState(() {
      // Phone aur verified status update karo
      _phoneNumber = result['phoneNumber'] as String?;
      _isPhoneVerified = result['isPhoneVerified'] == true;
    });
    _notifyParent();
  }

  void _openEmergencyContacts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmergencyContactsScreen(
          initialContacts: _emergencyContacts,

          // Child screen mein change aate hi summary update karo
          onChanged: (updatedContacts) {
            if (!mounted) return;

            setState(() {
              _emergencyContacts = updatedContacts;
            });
            _notifyParent();
          },
        ),
      ),
    );
  }

  void _notifyParent() {
    widget.onChanged?.call({
      'email': _email,
      'phoneNumber': _phoneNumber,
      'isEmailVerified': _isEmailVerified,
      'isPhoneVerified': _isPhoneVerified,
      'emergencyContacts': _emergencyContacts,
    });
  }

  Future<void> _openEmailScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeEmailScreen(
          currentEmail: _email,
          isEmailVerified: _isEmailVerified,
        ),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _email = result['email'] as String? ?? _email;
      _isEmailVerified = result['isEmailVerified'] == true;
    });
    _notifyParent();
  }

  @override
  Widget build(BuildContext context) {
    final emailSubtitle = _email.trim().isEmpty
        ? 'Not added · Add email address'
        : '$_email · '
              '${_isEmailVerified ? "Verified (offline)" : "Not verified"}';

    final count = _emergencyContacts.length;

    final hasPrimary = _emergencyContacts.any(
      (contact) => contact['isPrimary'] == true,
    );

    final emergencySubtitle = count == 0
        ? 'No contacts added · Add required contact'
        : '$count ${count == 1 ? "contact" : "contacts"} · '
              '${hasPrimary ? "Primary contact added" : "No primary contact"}';

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,
              onMenuTap: () => Navigator.pop(context),
              onSafetyTap: () {},
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Contact Information',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Manage email, phone and your emergency contacts.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // EMAIL
                    ContactActionTile(
                      title: 'Email address',
                      subtitle: emailSubtitle,
                      onTap: _openEmailScreen,
                    ),

                    const SizedBox(height: 15),

                    // PHONE
                    ContactActionTile(
                      title: 'Phone number',

                      subtitle: _phoneNumber == null
                          ? 'Not added · Add phone number'
                          : '$_phoneNumber · '
                                '${_isPhoneVerified ? "Verified (offline)" : "Not verified"}',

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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
