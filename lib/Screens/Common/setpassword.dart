import 'package:flutter/material.dart';
import 'package:fyp/models/registration_draft.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/text_field.dart';
import 'profilesetup.dart';

class CreatePasswordScreen extends StatefulWidget {
  // Pichli screen se registration ki information hasil karo
  final RegistrationDraft draft;

  const CreatePasswordScreen({super.key, required this.draft});

  // Registration object se email ya phone hasil karo
  String get identifier => draft.identifier;

  // Registration method hasil karo
  bool get useEmail => draft.useEmail;

  @override
  State<CreatePasswordScreen> createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  @override
  void initState() {
    super.initState();

    passwordController.addListener(updateScreen);
    confirmController.addListener(updateScreen);
  }

  void updateScreen() {
    setState(() {});
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  // Password ki har requirement ka status dikhane ke liye
  Widget buildRequirement(String title, bool isValid) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          // Condition true ho to green tick dikhao
          Icon(
            isValid ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: isValid ? Colors.green : AppColors.grey,
          ),

          const SizedBox(width: 8),

          // Requirement ka text dikhao
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isValid ? Colors.green : AppColors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // User ka entered password hasil karo
    final password = passwordController.text;

    // Check karo password kam az kam 8 characters ka hai
    final bool hasEightCharacters = password.length >= 8;

    // Kam az kam aik capital letter check karo
    final bool hasUppercase = RegExp(r'[A-Z]').hasMatch(password);

    // Kam az kam aik small letter check karo
    final bool hasLowercase = RegExp(r'[a-z]').hasMatch(password);

    // Kam az kam aik number check karo
    final bool hasNumber = RegExp(r'[0-9]').hasMatch(password);

    // Kam az kam aik non-alphanumeric character check karo
    final bool hasSpecialCharacter = RegExp(r'[^a-zA-Z0-9]').hasMatch(password);

    // Dono passwords same honay chahiye
    final bool passwordsMatch = password == confirmController.text;

    // Tamam conditions true hon to Continue enable karo
    final bool canContinue =
        hasEightCharacters &&
        hasUppercase &&
        hasLowercase &&
        hasNumber &&
        hasSpecialCharacter &&
        passwordsMatch;

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back button
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back),
                      ),

                      const SizedBox(height: 20),

                      // HumRah Logo
                      Row(
                        children: [
                          const Icon(
                            Icons.handshake_outlined,
                            color: AppColors.orange,
                            size: 64,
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

                      const SizedBox(height: 40),

                      // Heading
                      const Text(
                        'Create your password',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Choose a secure password for your HumRah account.',
                        style: TextStyle(fontSize: 14, color: AppColors.grey),
                      ),

                      const SizedBox(height: 24),

                      // Passed email or phone
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0E5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFF1C8AE),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    widget.useEmail
                                        ? Icons.email_outlined
                                        : Icons.phone_outlined,
                                    color: AppColors.orange,
                                    size: 20,
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: Text(
                                      widget.identifier,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.black,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Password
                      AppTextField(
                        label: 'Password',
                        hint: 'Enter password',
                        controller: passwordController,
                        isPassword: true,
                      ),

                      const SizedBox(height: 10),

                      // Password requirement
                      // Password ki tamam requirements user ko dikhao
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildRequirement(
                            'At least 8 characters',
                            hasEightCharacters,
                          ),

                          buildRequirement(
                            'At least one uppercase letter',
                            hasUppercase,
                          ),

                          buildRequirement(
                            'At least one lowercase letter',
                            hasLowercase,
                          ),

                          buildRequirement('At least one number', hasNumber),

                          buildRequirement(
                            'At least one special character',
                            hasSpecialCharacter,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Confirm Password
                      AppTextField(
                        label: 'Confirm Password',
                        hint: 'Re-enter password',
                        controller: confirmController,
                        isPassword: true,
                      ),

                      const SizedBox(height: 8),

                      // Password mismatch warning
                      if (confirmController.text.isNotEmpty && !passwordsMatch)
                        const Text(
                          'Passwords do not match',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ),

              // Bottom Continue button
              // Profile Setup screen par janay ke liye Continue button
              AppButton(
                title: 'Continue',
                height: 48,
                onPressed: canContinue
                    ? () {
                        // Pichli registration information preserve karo
                        // Aur naye passwords registration object mein add karo
                        final updatedDraft = RegistrationDraft(
                          useEmail: widget.draft.useEmail,
                          identifier: widget.draft.identifier,

                          // Current screen se password hasil karo
                          password: passwordController.text,
                          confirmPassword: confirmController.text,

                          // Existing profile information preserve karo
                          fullName: widget.draft.fullName,
                          gender: widget.draft.gender,
                          otherContact: widget.draft.otherContact,
                          emergencyContacts: widget.draft.emergencyContacts,
                        );

                        // Keyboard band karo
                        FocusScope.of(context).unfocus();

                        // Complete registration information agli screen ko bhejo
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProfileSetupScreen(draft: updatedDraft),
                          ),
                        );
                      }
                    : null,
              ),
              const SizedBox(height: 20),

              // Bottom Login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account?',
                    style: TextStyle(color: AppColors.grey, fontSize: 13),
                  ),

                  TextButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text(
                      'Log in',
                      style: TextStyle(
                        color: AppColors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
