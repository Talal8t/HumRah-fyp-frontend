import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/text_field.dart';
import 'profilesetup.dart';

class CreatePasswordScreen extends StatefulWidget {
  final String identifier;
  final bool useEmail;

  const CreatePasswordScreen({
    super.key,
    required this.identifier,
    required this.useEmail,
  });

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

  @override
  Widget build(BuildContext context) {
    final password = passwordController.text;
    final meetsPolicy =
        password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        RegExp(r'[^A-Za-z0-9\s]').hasMatch(password);

    bool passwordsMatch = passwordController.text == confirmController.text;

    bool canContinue = meetsPolicy && passwordsMatch;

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

                          const SizedBox(width: 8),

                          const Text(
                            'Verified',
                            style: TextStyle(
                              color: AppColors.orange,
                              fontSize: 12,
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
                      Text(
                        meetsPolicy ? '✓ Password meets all requirements' : 'Use at least 8 characters, an uppercase letter, a lowercase letter, a number, and a symbol.',
                        style: TextStyle(
                          fontSize: 12,
                          color: meetsPolicy ? Colors.green : AppColors.grey,
                        ),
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
              AppButton(
                title: 'Continue',
                height: 48,
                onPressed: canContinue
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileSetupScreen(
                              identifier: widget.identifier,
                              useEmail: widget.useEmail,
                              password: passwordController.text,
                              confirmPassword: confirmController.text,
                            ),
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
