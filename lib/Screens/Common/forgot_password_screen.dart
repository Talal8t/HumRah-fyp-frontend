import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/auth_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // User ki entered values hasil karo
  final recoveryController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  // Services ke objects
  final api = ApiService();
  final session = SessionService();

  late final auth = AuthService(api: api, session: session);

  // Form ki validation key
  final formKey = GlobalKey<FormState>();

  bool isLoading = false;
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  // Password ki strength check karo
  bool isValidPassword(String password) {
    return password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        RegExp(r'[^a-zA-Z0-9\s]').hasMatch(password);
  }

  // Backend ke through password reset karo
  Future<void> resetPassword() async {
    // Multiple requests prevent karo
    if (isLoading) return;

    // Form ki tamam fields validate karo
    if (!formKey.currentState!.validate()) {
      return;
    }

    // Keyboard close karo
    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
    });

    // Backend ko recovery code aur naya password bhejo
    final error = await auth.resetPassword(
      recoveryController.text.trim(),
      passwordController.text,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    // Backend ne error return kiya
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    // Sensitive fields clear karo
    recoveryController.clear();
    passwordController.clear();
    confirmController.clear();

    // Purani local authentication information clear karo
    try {
      await session.clearSession();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password reset successful, but local session could not be cleared.',
          ),
        ),
      );

      return;
    }

    if (!mounted) return;

    // Success message show karo
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password reset successfully. Please log in.'),
      ),
    );

    // Previous LoginScreen par wapas jao
    Navigator.pop(context);
  }

  @override
  void dispose() {
    // Controllers ki memory release karo
    recoveryController.dispose();
    passwordController.dispose();
    confirmController.dispose();

    // HTTP client close karo
    api.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          backgroundColor: AppColors.cream,
          title: const Text('Reset Password'),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Form(
              key: formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  const Icon(
                    Icons.lock_reset,
                    size: 70,
                    color: AppColors.orange,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Reset Password',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Enter your saved recovery code '
                    'to reset your password.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 30),

                  // Recovery code field
                  TextFormField(
                    controller: recoveryController,
                    enabled: !isLoading,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,

                    decoration: const InputDecoration(
                      labelText: 'Recovery Code',
                      prefixIcon: Icon(Icons.key),
                      border: OutlineInputBorder(),
                    ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter your recovery code.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // New password field
                  TextFormField(
                    controller: passwordController,
                    enabled: !isLoading,
                    obscureText: hidePassword,

                    decoration: InputDecoration(
                      labelText: 'New Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),

                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            hidePassword = !hidePassword;
                          });
                        },

                        icon: Icon(
                          hidePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),

                    validator: (value) {
                      if (value == null || !isValidPassword(value)) {
                        return 'Enter a strong password.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // Confirm password field
                  TextFormField(
                    controller: confirmController,
                    enabled: !isLoading,
                    obscureText: hideConfirmPassword,

                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),

                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            hideConfirmPassword = !hideConfirmPassword;
                          });
                        },

                        icon: Icon(
                          hideConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),

                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Confirm your password.';
                      }

                      if (value != passwordController.text) {
                        return 'Passwords do not match.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Password must contain at least 8 characters, '
                    'uppercase and lowercase letters, '
                    'a number and a special character.',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),

                  const SizedBox(height: 24),

                  // Reset password button
                  ElevatedButton(
                    onPressed: isLoading ? null : resetPassword,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,

                      minimumSize: const Size(double.infinity, 48),
                    ),

                    child: Text(
                      isLoading ? 'Resetting Password...' : 'Reset Password',
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: isLoading ? null : () => Navigator.pop(context),

                    child: const Text('Back to Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
