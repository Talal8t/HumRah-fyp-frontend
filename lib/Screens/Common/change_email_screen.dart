import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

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
  // Current password input ka controller
  final TextEditingController _passwordController = TextEditingController();

  // Password hide ya show karne ke liye
  bool _obscurePassword = true;

  // Save request ki loading state
  bool _isSaving = false;

  // Backend communication services
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    // HTTP client close karo
    api.close();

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
  // Email backend mein save karo
  Future<void> _saveEmail() async {
    // Duplicate requests prevent karo
    if (_isSaving) return;

    // Email aur password validate karo
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final newEmail = _emailController.text.trim();

    // Password ko trim nahi karna
    final currentPassword = _passwordController.text;

    // Check karo user ka email already available hai
    final hasExistingEmail = widget.currentEmail.trim().isNotEmpty;

    setState(() {
      _isSaving = true;
    });

    String? error;

    try {
      // Actual backend request
      error = await profileService.saveEmail(
        newEmail: newEmail,
        currentPassword: currentPassword,
        hasExistingEmail: hasExistingEmail,
      );
    } catch (e) {
      error =
          'Unable to confirm the update. '
          'Check your profile before trying again.';
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    // Error aaye to screen close mat karo
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    // Password controller clear karo
    _passwordController.clear();

    // Sirf successful backend response par wapas jao
    Navigator.pop(context, <String, dynamic>{'email': newEmail});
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
        : widget.isEmailVerified
        ? 'Verified (offline)'
        : 'Not verified';

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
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
                  if (!_isSaving) {
                    Navigator.pop(context);
                  }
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
                        Text(
                          currentEmail.isEmpty ? 'Add Email' : 'Change Email',
                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Enter your new email and current password.',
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
                                currentEmail.isNotEmpty &&
                                        widget.isEmailVerified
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
                                enabled: !_isSaving,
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
                              const SizedBox(height: 16),

                              // CURRENT PASSWORD LABEL
                              const Text(
                                'Current password',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 7),

                              // CURRENT PASSWORD INPUT
                              TextFormField(
                                controller: _passwordController,

                                // Password hide ya show karo
                                obscureText: _obscurePassword,

                                enabled: !_isSaving,
                                autocorrect: false,
                                enableSuggestions: false,

                                decoration: _emailInputDecoration().copyWith(
                                  hintText: 'Enter your current password',

                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: AppColors.grey,
                                    ),

                                    onPressed: _isSaving
                                        ? null
                                        : () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                  ),
                                ),

                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Current password is required';
                                  }

                                  return null;
                                },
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
                                'Password required',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: AppColors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              SizedBox(height: 8),

                              Text(
                                'Confirm your current password to update your email. '
                                'Email confirmation is handled in offline demo mode.',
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
                    onPressed: _isSaving
                        ? null
                        : () {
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
                    onPressed: _isSaving ? null : _saveEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            currentEmail.isEmpty ? 'Add Email' : 'Save Email',

                            style: const TextStyle(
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
      ),
    );
  }
}
