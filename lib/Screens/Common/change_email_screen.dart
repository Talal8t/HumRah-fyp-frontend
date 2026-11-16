import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class ChangeEmailScreen extends StatefulWidget {
  final String currentEmail;
  final bool isEmailVerified;

  const ChangeEmailScreen({
    super.key,
    required this.currentEmail,
    this.isEmailVerified = false,
  });

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  // Form ki validation ke liye
  final _formKey = GlobalKey<FormState>();

  // New email field ka text read karne ke liye
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    // Screen close hone par controller clean karo
    _emailController.dispose();
    super.dispose();
  }

  // Email ko validate karne ka function
  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    // Empty email allowed nahi hai
    if (email.isEmpty) {
      return 'Please enter your email address';
    }

    // Basic email format check karo
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailPattern.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    // Existing email dobara enter nahi kar sakte
    if (email.toLowerCase() == widget.currentEmail.trim().toLowerCase()) {
      return 'New email must be different from current email';
    }

    return null;
  }

  // Verification link button ka function
  void _sendVerificationLink() {
    // Pehle form validate karo
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newEmail = _emailController.text.trim();

    // Abhi backend connect nahi hai
    // Isliye actual verification email send nahi hogi
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Valid email: $newEmail. Verification sending is not connected yet.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Reusable input decoration
  InputDecoration _emailInputDecoration() {
    return InputDecoration(
      hintText: 'you@example.com',
      hintStyle: const TextStyle(color: Color(0xFF9D9690), fontSize: 14),

      filled: true,
      fillColor: Colors.white,
      isDense: true,

      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current email missing ho to placeholder show karo
    final currentEmail = widget.currentEmail.trim();

    final displayCurrentEmail = currentEmail.isEmpty
        ? 'Not added'
        : currentEmail;

    return Scaffold(
      backgroundColor: AppColors.cream,

      // ==========================================
      // MAIN BODY
      // ==========================================
      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah reusable top bar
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

            // Main content scroll ho sakta hai
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // ==========================================
                      // SCREEN TITLE
                      // ==========================================
                      const Text(
                        'Change Email',
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'We will verify a new email before updating your account.',
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ==========================================
                      // EMAIL DETAILS CARD
                      // ==========================================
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
                            // CURRENT EMAIL LABEL
                            const Text(
                              'CURRENT EMAIL',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 5),

                            // Current email dynamic hai
                            Text(
                              displayCurrentEmail,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 5),

                            // Current email verification status
                            Text(
                              currentEmail.isNotEmpty && widget.isEmailVerified
                                  ? 'Verified'
                                  : 'Not verified',
                              style: const TextStyle(
                                color: AppColors.orange,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(height: 12),

                            const Divider(
                              color: AppColors.border,
                              thickness: 1,
                              height: 1,
                            ),

                            const SizedBox(height: 12),

                            // NEW EMAIL LABEL
                            const Text(
                              'New email address',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 7),

                            // ==========================================
                            // NEW EMAIL INPUT
                            // ==========================================
                            TextFormField(
                              controller: _emailController,

                              keyboardType: TextInputType.emailAddress,
                              textCapitalization: TextCapitalization.none,
                              textInputAction: TextInputAction.done,

                              autocorrect: false,
                              enableSuggestions: false,

                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,

                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.black,
                              ),

                              decoration: _emailInputDecoration(),

                              // Validation function reuse karo
                              validator: _validateEmail,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ==========================================
                      // VERIFICATION INFORMATION CARD
                      // ==========================================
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
                              'Verification required',
                              style: TextStyle(
                                fontSize: 15,
                                color: AppColors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              'Your current email remains verified until the new email is confirmed.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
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
            ),
          ],
        ),
      ),

      // ==========================================
      // STICKY BOTTOM BUTTONS
      // ==========================================
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              // CANCEL BUTTON
              SizedBox(
                width: double.infinity,
                height: 44,

                child: TextButton(
                  onPressed: () {
                    // Koi change save kiye baghair back jao
                    Navigator.pop(context);
                  },

                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // SEND VERIFICATION LINK BUTTON
              SizedBox(
                width: double.infinity,
                height: 54,

                child: ElevatedButton(
                  onPressed: _sendVerificationLink,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: const Text(
                    'Send Verification Link',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
