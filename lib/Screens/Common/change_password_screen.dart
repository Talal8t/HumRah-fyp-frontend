import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

import 'loginscreen.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  // Form validation ke liye
  final _formKey = GlobalKey<FormState>();
  // Backend communication services
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Password update ki loading state
  bool _isSaving = false;
  // Teen password fields ke controllers
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Password show/hide karne ke liye
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  @override
  void dispose() {
    // Controllers release karo
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    // HTTP client close karo
    api.close();

    super.dispose();
  }
  // =====================================
  // PASSWORD VALIDATION
  // =====================================

  String? _validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your current password';
    }

    return null;
  }

  String? _validateNewPassword(String? value) {
    final password = value ?? '';

    if (password.isEmpty) {
      return 'Please enter a new password';
    }

    // Minimum 8 characters
    if (password.length < 8) {
      return 'Password must have at least 8 characters';
    }

    // Uppercase letter required
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Use at least one uppercase letter';
    }

    // Lowercase letter required
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Use at least one lowercase letter';
    }

    // Number required
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Use at least one number';
    }

    // Special character required
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      return 'Use at least one special character';
    }

    // Naya password purane password jaisa na ho
    if (password == _currentPasswordController.text) {
      return 'New password must be different';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  // =====================================
  // UPDATE PASSWORD
  // =====================================

  // Actual password update karo
  Future<void> _updatePassword() async {
    // Multiple requests prevent karo
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    // Form validation
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Password values hasil karo
    final currentPassword = _currentPasswordController.text;

    final newPassword = _newPasswordController.text;

    final confirmPassword = _confirmPasswordController.text;

    setState(() {
      _isSaving = true;
    });

    String? error;

    try {
      // Backend API call
      error = await profileService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
    } catch (e) {
      error =
          'Unable to confirm password update. '
          'Please check your login before trying again.';
    }

    if (!mounted) return;

    // Backend error aaye to screen close mat karo
    if (error != null) {
      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    // HTTP 204 receive hua: password successfully changed
    // Purani local session remove karo
    bool sessionCleared = true;

    try {
      await session.clearSession();
    } catch (e) {
      sessionCleared = false;
    }

    if (!mounted) return;

    // Password controllers empty karo
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

    // Successful update ka message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sessionCleared
              ? 'Password updated. Please log in again.'
              : 'Password updated, but local session cleanup '
                    'failed. Please log in again.',
        ),
      ),
    );

    // Previous authenticated screens remove karo
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const Loginscreen()),
      (route) => false,
    );
  }

  // =====================================
  // REUSABLE PASSWORD INPUT DECORATION
  // =====================================

  InputDecoration _passwordDecoration({
    required String hint,
    required bool isVisible,
    required VoidCallback onVisibilityTap,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(fontSize: 14, color: AppColors.grey),

      filled: true,
      fillColor: Colors.white,
      isDense: true,

      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),

      // Eye icon show/hide password
      suffixIcon: IconButton(
        onPressed: _isSaving ? null : onVisibilityTap,
        icon: Icon(
          isVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.grey,
          size: 20,
        ),
      ),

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

      errorMaxLines: 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        backgroundColor: AppColors.cream,

        // =====================================
        // MAIN BODY
        // =====================================
        body: SafeArea(
          child: Column(
            children: [
              // Existing HumRah topbar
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
                      content: Text('Safety tools will be connected later'),
                    ),
                  );
                },
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // SCREEN TITLE
                        const Text(
                          'Change password',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Password must contain at least 8 characters, '
                          'an uppercase letter, a lowercase letter, '
                          'a number and a special character.\n\n'
                          'You will need to sign in again after '
                          'changing your password.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 15),

                        // =====================================
                        // PASSWORD FORM CARD
                        // =====================================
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
                              // CURRENT PASSWORD
                              const Text(
                                'Current password',
                                style: TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 6),

                              TextFormField(
                                enabled: !_isSaving,
                                controller: _currentPasswordController,

                                obscureText: !_showCurrentPassword,

                                autocorrect: false,
                                enableSuggestions: false,

                                decoration: _passwordDecoration(
                                  hint: 'Enter current password',
                                  isVisible: _showCurrentPassword,

                                  onVisibilityTap: () {
                                    setState(() {
                                      _showCurrentPassword =
                                          !_showCurrentPassword;
                                    });
                                  },
                                ),

                                validator: _validateCurrentPassword,
                              ),

                              const SizedBox(height: 14),

                              // NEW PASSWORD
                              const Text(
                                'New password',
                                style: TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 6),

                              TextFormField(
                                enabled: !_isSaving,
                                controller: _newPasswordController,

                                obscureText: !_showNewPassword,

                                autocorrect: false,
                                enableSuggestions: false,

                                decoration: _passwordDecoration(
                                  hint: 'Enter new password',
                                  isVisible: _showNewPassword,

                                  onVisibilityTap: () {
                                    setState(() {
                                      _showNewPassword = !_showNewPassword;
                                    });
                                  },
                                ),

                                validator: _validateNewPassword,
                              ),

                              const SizedBox(height: 14),

                              // CONFIRM PASSWORD
                              const Text(
                                'Confirm password',
                                style: TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 6),

                              TextFormField(
                                enabled: !_isSaving,
                                controller: _confirmPasswordController,

                                obscureText: !_showConfirmPassword,

                                autocorrect: false,
                                enableSuggestions: false,

                                decoration: _passwordDecoration(
                                  hint: 'Re-enter new password',
                                  isVisible: _showConfirmPassword,

                                  onVisibilityTap: () {
                                    setState(() {
                                      _showConfirmPassword =
                                          !_showConfirmPassword;
                                    });
                                  },
                                ),

                                validator: _validateConfirmPassword,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15),

                        // FIGMA INFORMATION TEXT
                        const Text(
                          'Require current password, validate the '
                          'new password, and disable multiple '
                          'submissions while saving.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                            height: 1.5,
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

        // =====================================
        // FIXED BOTTOM BUTTONS
        // =====================================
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
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // UPDATE PASSWORD BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,

                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _updatePassword,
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
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Update Password',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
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
