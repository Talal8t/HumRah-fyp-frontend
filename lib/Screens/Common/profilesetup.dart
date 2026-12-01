import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/choosemode.dart';
import 'package:fyp/Screens/Common/loginscreen.dart';
import 'package:fyp/models/registration_draft.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/auth_service.dart';
import 'package:fyp/services/session_service.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/text_field.dart';

// Stores one emergency contact
class EmergencyContact {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  String? relationship;

  void dispose() {
    nameController.dispose();
    phoneController.dispose();
  }
}

class ProfileSetupScreen extends StatefulWidget {
  // Pichli screens se registration ki information hasil karo
  final RegistrationDraft draft;

  const ProfileSetupScreen({super.key, required this.draft});

  // Registration object se email ya phone hasil karo
  String get identifier => draft.identifier;

  // Registration ka selected method hasil karo
  bool get useEmail => draft.useEmail;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final formKey = GlobalKey<FormState>();
  // Backend ko HTTP request bhejne ke liye
  final api = ApiService();

  // Authentication information manage karne ke liye
  final session = SessionService();

  // Signup API call karne ke liye
  late final auth = AuthService(api: api, session: session);

  // Signup request ki loading state
  bool isLoading = false;

  // Signup ka result confirm na ho to dobara request na bhejo
  bool signupUncertain = false;
  final nameController = TextEditingController();
  final otherContactController = TextEditingController();

  String? gender;
  // Email address ka basic format check karo
  bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  // Phone number ka basic format check karo
  // Pakistani phone number ko aik standard format mein convert karo
  String? normalizePhone(String phone) {
    // Spaces aur dashes remove karo
    final cleanPhone = phone.trim().replaceAll(' ', '').replaceAll('-', '');

    // Local Pakistani number check karo
    if (RegExp(r'^03[0-9]{9}$').hasMatch(cleanPhone)) {
      return '+92${cleanPhone.substring(1)}';
    }

    // International Pakistani number check karo
    if (RegExp(r'^\+923[0-9]{9}$').hasMatch(cleanPhone)) {
      return cleanPhone;
    }

    // Number valid nahi hai
    return null;
  }

  // Phone number valid hai ya nahi check karo
  bool isValidPhone(String phone) {
    return normalizePhone(phone) != null;
  }

  // User ko error message dikhane ke liye
  void showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Successful signup ke baad Choose Mode kholo
  void openChooseMode() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ChooseModeScreen()),
      (route) => false,
    );
  }

  // User ko Login screen par bhejo
  void openLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const Loginscreen()),
      (route) => false,
    );
  }

  // Duplicate emergency contact numbers check karo
  bool hasDuplicateContacts() {
    // Phone numbers store karne ke liye khali list
    final List<String> phoneNumbers = [];

    // Har emergency contact ko check karo
    for (final contact in contacts) {
      // Phone number ko standard format mein convert karo
      final phone = normalizePhone(contact.phoneController.text);

      // Invalid phone ko skip karo
      // Iski validation form already karta hai
      if (phone == null) {
        continue;
      }

      // Check karo number pehle se list mein mojood hai
      if (phoneNumbers.contains(phone)) {
        return true;
      }

      // Phone number list mein add karo
      phoneNumbers.add(phone);
    }

    // Koi duplicate number nahi mila
    return false;
  }

  // Start with one mandatory emergency contact
  final List<EmergencyContact> contacts = [EmergencyContact()];

  void addContact() {
    if (contacts.length < 3) {
      setState(() {
        contacts.add(EmergencyContact());
      });
    }
  }

  void removeContact(int index) {
    if (index == 0) return;

    final removedContact = contacts[index];

    setState(() {
      contacts.removeAt(index);
    });

    removedContact.dispose();
  }

  // Tamam entered information ka registration object banao
  RegistrationDraft buildSignupDraft() {
    // Emergency contacts store karne ke liye khali list
    final List<EmergencyContactDraft> emergencyContacts = [];

    // Har emergency contact ki information hasil karo
    for (final contact in contacts) {
      emergencyContacts.add(
        EmergencyContactDraft(
          contactName: contact.nameController.text.trim(),
          phoneNumber: contact.phoneController.text.trim(),
          relationship: contact.relationship!,
        ),
      );
    }

    // Doosri contact detail hasil karo
    final otherContact = otherContactController.text.trim();

    // Pichli aur current screen ki information combine karo
    return RegistrationDraft(
      useEmail: widget.draft.useEmail,
      identifier: widget.draft.identifier,
      password: widget.draft.password,
      confirmPassword: widget.draft.confirmPassword,

      fullName: nameController.text.trim(),
      gender: gender,

      // Khali additional contact ki jagah null rakho
      otherContact: otherContact.isEmpty ? null : otherContact,

      emergencyContacts: emergencyContacts,
    );
  }

  // Profile validate karke backend par account create karo
  Future<void> completeProfile() async {
    // Dobara request bhejne se roko
    if (isLoading) return;

    // Pichli signup request ka result uncertain tha
    if (signupUncertain) {
      openLogin();
      return;
    }

    // Tamam form fields validate karo
    if (formKey.currentState?.validate() != true) {
      return;
    }

    // Kam az kam aik emergency contact zaroori hai
    if (contacts.isEmpty) {
      showError('Add at least one emergency contact.');
      return;
    }

    // Maximum 3 emergency contacts allow karo
    if (contacts.length > 3) {
      showError('You can add a maximum of 3 emergency contacts.');
      return;
    }

    // Duplicate emergency contact numbers check karo
    if (hasDuplicateContacts()) {
      showError('Emergency contact numbers must be different.');
      return;
    }

    // Registration ki tamam information combine karo
    final completedDraft = buildSignupDraft();

    // Password information check karo
    if (completedDraft.password == null ||
        completedDraft.password!.isEmpty ||
        completedDraft.confirmPassword != completedDraft.password) {
      showError('Please return and complete your password.');
      return;
    }

    // Keyboard band karo
    FocusScope.of(context).unfocus();

    // Loading start karo
    setState(() {
      isLoading = true;
    });

    try {
      // Backend par actual signup request bhejo
      final result = await auth.signup(completedDraft);

      // Check karo screen abhi mojood hai
      if (!mounted) return;

      // Account create hua aur session receive hui
      if (result.status == SignupStatus.sessionReceived) {
        // Backend ki session information securely save karo
        await session.saveSession(result.sessionData!);

        if (!mounted) return;

        // Success message dikhao
        showError('Account created successfully.');

        // Choose Mode screen kholo
        openChooseMode();

        return;
      }

      // Account create hua lekin login zaroori hai
      if (result.status == SignupStatus.loginRequired) {
        showError(result.message);

        openLogin();

        return;
      }

      // Signup ka result confirm nahi ho saka
      if (result.status == SignupStatus.uncertain) {
        setState(() {
          signupUncertain = true;
        });

        showError(result.message);

        return;
      }

      // Backend ne signup request reject kar di
      showError(result.message);
    } catch (e) {
      if (!mounted) return;

      // Account create hua ho sakta hai
      // Is liye signup dobara submit na karo
      setState(() {
        signupUncertain = true;
      });

      showError('Unable to complete session setup. Please try logging in.');
    } finally {
      // Screen mojood ho to loading band karo
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    // Text controllers ke resources release karo
    nameController.dispose();
    otherContactController.dispose();

    // Emergency contact controllers dispose karo
    for (var contact in contacts) {
      contact.dispose();
    }

    // HTTP client ke resources release karo
    api.close();

    super.dispose();
  }

  // One emergency contact section
  Widget buildEmergencyContact(int index) {
    final contact = contacts[index];

    return Container(
      key: ObjectKey(contact),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Contact heading and Remove button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                index == 0 ? 'Contact 1 (Required)' : 'Contact ${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.black,
                ),
              ),

              if (index > 0)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    removeContact(index);
                  },
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Contact Name
          AppTextField(
            label: 'Contact Name *',
            hint: 'Enter contact name',
            controller: contact.nameController,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter contact name';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Relationship
          const Text(
            'Relationship *',
            style: TextStyle(
              color: AppColors.grey,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            initialValue: contact.relationship,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            hint: const Text('Select relationship'),

            items:
                [
                  'Parent',
                  'Spouse',
                  'Sibling',
                  'Friend',
                  'Relative',
                  'Other',
                ].map((item) {
                  return DropdownMenuItem(value: item, child: Text(item));
                }).toList(),

            onChanged: (value) {
              setState(() {
                contact.relationship = value;
              });
            },

            validator: (value) {
              if (value == null) {
                return 'Select relationship';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Emergency Phone Number
          AppTextField(
            label: 'Phone Number *',
            hint: '03XXXXXXXXX or +92...',
            controller: contact.phoneController,
            keyboardType: TextInputType.phone,
            validator: (value) {
              // Emergency contact ka phone number zaroori hai
              if (value == null || value.trim().isEmpty) {
                return 'Enter phone number';
              }

              // Phone number ka format check karo
              if (!isValidPhone(value.trim())) {
                return 'Enter a valid phone number';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // ============================
            // FIXED HEADER
            // ============================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                  ),

                  Row(
                    children: [
                      const Icon(
                        Icons.handshake_outlined,
                        size: 64,
                        color: AppColors.orange,
                      ),

                      const SizedBox(width: 12),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Hum',
                                  style: TextStyle(color: AppColors.black),
                                ),
                                TextSpan(
                                  text: 'Rah',
                                  style: TextStyle(color: AppColors.orange),
                                ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Text(
                            'Different people. One shared journey.',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Tell us about yourself',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Complete your profile',
                    style: TextStyle(color: AppColors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            Expanded(
              child: Form(
                key: formKey,

                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full Legal Name
                      AppTextField(
                        label: 'Full Legal Name *',
                        hint: 'Enter your full legal name',
                        controller: nameController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your full name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Gender
                      const Text(
                        'Gender *',
                        style: TextStyle(fontSize: 13, color: AppColors.grey),
                      ),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<String>(
                        initialValue: gender,
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        hint: const Text('Select your gender'),

                        items: ['Male', 'Female', 'Prefer not to say'].map((
                          item,
                        ) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),

                        onChanged: (value) {
                          setState(() {
                            gender = value;
                          });
                        },
                        // Gender select karna zaroori hai
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select your gender';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Other contact detail
                      // Email signup -> ask for phone
                      // Phone signup -> ask for email
                      // Registration method ke mutabiq doosri contact detail lo
                      AppTextField(
                        label: widget.useEmail
                            ? 'Phone Number (Optional)'
                            : 'Email Address (Optional)',

                        hint: widget.useEmail
                            ? 'Enter your phone number'
                            : 'Enter your email address',

                        controller: otherContactController,

                        keyboardType: widget.useEmail
                            ? TextInputType.phone
                            : TextInputType.emailAddress,

                        validator: (value) {
                          final enteredValue = value?.trim() ?? '';

                          // Doosri contact detail optional hai
                          if (enteredValue.isEmpty) {
                            return null;
                          }

                          // Email registration par phone validate karo
                          if (widget.useEmail && !isValidPhone(enteredValue)) {
                            return 'Enter a valid phone number';
                          }

                          // Phone registration par email validate karo
                          if (!widget.useEmail && !isValidEmail(enteredValue)) {
                            return 'Enter a valid email address';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 30),

                      // Emergency Contacts Heading
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Emergency Contacts',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.black,
                            ),
                          ),

                          Text(
                            '${contacts.length}/3',
                            style: const TextStyle(
                              color: AppColors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Add at least one trusted person '
                        'we can contact in an emergency.',
                        style: TextStyle(fontSize: 13, color: AppColors.grey),
                      ),

                      const SizedBox(height: 20),

                      // Dynamic Emergency Contacts
                      for (int i = 0; i < contacts.length; i++)
                        buildEmergencyContact(i),

                      // Add Contact Button
                      AppButton(
                        title: 'Add Emergency Contact',
                        icon: Icons.add,
                        variant: AppButtonVariant.outlined,
                        height: 48,
                        onPressed: contacts.length < 3 ? addContact : null,
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),

            // ============================
            // STICKY BOTTOM BUTTON
            // ============================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: const BoxDecoration(
                color: AppColors.cream,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: signupUncertain ? 'Go to Login' : 'Complete Profile',

                height: 48,

                // API request ke waqt loading show karo
                isLoading: isLoading,

                loadingText: 'Creating account...',

                // Loading ke waqt button disable karo
                onPressed: isLoading ? null : completeProfile,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
