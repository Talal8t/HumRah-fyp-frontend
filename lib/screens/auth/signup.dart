import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/text_field.dart';
import 'package:fyp/screens/auth/setpassword.dart';

class SignUpScreen extends StatefulWidget {
  final bool useEmail;

  const SignUpScreen({super.key, this.useEmail = true});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final inputController = TextEditingController();

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                      // Back Button
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back),
                      ),

                      const SizedBox(height: 20),

                      // HumRah Brand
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

                      const SizedBox(height: 50),

                      // Heading
                      Text(
                        widget.useEmail
                            ? 'Sign up with Email'
                            : 'Sign up with Phone',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        widget.useEmail
                            ? 'Enter your email address to continue.'
                            : 'Enter your phone number to continue.',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.grey,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Custom Text Field
                      AppTextField(
                        label: widget.useEmail
                            ? 'Email Address'
                            : 'Phone Number',
                        hint: widget.useEmail
                            ? 'Enter your email address'
                            : 'Enter your phone number',
                        controller: inputController,
                        keyboardType: widget.useEmail
                            ? TextInputType.emailAddress
                            : TextInputType.phone,
                      ),

                      const SizedBox(height: 24),

                      // Custom Button
                      AppButton(
                        title: 'Continue',
                        height: 52,
                        onPressed: () {
                          String enteredValue = inputController.text.trim();

                          if (enteredValue.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter your details'),
                              ),
                            );
                            return;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreatePasswordScreen(
                                identifier: enteredValue,
                                useEmail: widget.useEmail,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Always at bottom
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
