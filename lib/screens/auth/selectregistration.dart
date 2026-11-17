import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';

import 'package:fyp/screens/auth/signup.dart';

class RegistrationAccountScreen extends StatelessWidget {
  const RegistrationAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HUMRAH LOGO AND NAME
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEAE4DC)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromARGB(47, 0, 0, 0),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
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
                              fontSize: 11,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 64),

                // REGISTRATION HEADING
                const Text(
                  'Create your account',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Choose how you'd like to sign up for HumRah.",
                  style: TextStyle(fontSize: 14, color: AppColors.grey),
                ),

                const SizedBox(height: 64),

                // EMAIL SIGN UP BUTTON
                AppButton(
                  title: 'Continue with Email',
                  icon: Icons.mail_outline,
                  height: 52,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SignUpScreen(useEmail: true),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                Align(
                  child: const Text(
                    'OR',
                    style: TextStyle(color: AppColors.orange, fontSize: 11),
                  ),
                ),

                const SizedBox(height: 20),

                // PHONE SIGN UP BUTTON
                AppButton(
                  title: 'Continue with Phone Number',
                  icon: Icons.phone_outlined,
                  height: 52,
                  variant: AppButtonVariant.outlined,
                  textColor: AppColors.black,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SignUpScreen(useEmail: false),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 220),

                // ALREADY HAVE ACCOUNT
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account?',
                      style: TextStyle(fontSize: 14, color: AppColors.grey),
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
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
      ),
    );
  }
}
