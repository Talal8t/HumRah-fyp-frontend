import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/auth_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

class RecoveryCodeDialog extends StatefulWidget {
  const RecoveryCodeDialog({super.key});

  @override
  State<RecoveryCodeDialog> createState() => _RecoveryCodeDialogState();
}

class _RecoveryCodeDialogState extends State<RecoveryCodeDialog> {
  // Current password hasil karne ke liye controller
  final passwordController = TextEditingController();

  // Services ke objects
  final api = ApiService();
  final session = SessionService();

  late final auth = AuthService(api: api, session: session);

  // Dialog ki states
  bool isLoading = false;
  String? recoveryCode;
  String? errorMessage;

  // Recovery code generate karne ka function
  Future<void> generateCode() async {
    if (isLoading) return;

    final password = passwordController.text;

    // Empty password check karo
    if (password.isEmpty) {
      setState(() {
        errorMessage = 'Please enter your current password.';
      });

      return;
    }

    // Loading start karo
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    // Backend se recovery code hasil karo
    final result = await auth.generateRecoveryCode(password);

    if (!mounted) return;

    // Loading stop karo
    setState(() {
      isLoading = false;

      if (result.recoveryCode != null) {
        recoveryCode = result.recoveryCode;

        // Password field clear karo
        passwordController.clear();
      } else {
        errorMessage = result.message;
      }
    });
  }

  @override
  void dispose() {
    // Resources release karo
    passwordController.dispose();
    api.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading && recoveryCode == null,

      child: AlertDialog(
        title: Text(
          recoveryCode == null
              ? 'Generate Recovery Code'
              : 'Your Recovery Code',
        ),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Code generate nahi hua
              if (recoveryCode == null) ...[
                const Text(
                  'Generating a new code will invalidate '
                  'your previous recovery code.',
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: passwordController,
                  obscureText: true,
                  enabled: !isLoading,

                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),

                if (errorMessage != null) ...[
                  const SizedBox(height: 12),

                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ] else ...[
                // Code successfully generate hua
                const Icon(Icons.check_circle, color: Colors.green, size: 48),

                const SizedBox(height: 16),

                SelectableText(
                  recoveryCode!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Save this code somewhere safe. '
                  'It will not be shown again.',
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),

        actions: [
          if (recoveryCode == null)
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),

              child: const Text('Cancel'),
            ),

          TextButton(
            onPressed: isLoading
                ? null
                : recoveryCode == null
                ? generateCode
                : () => Navigator.pop(context),

            child: Text(
              isLoading
                  ? 'Generating...'
                  : recoveryCode == null
                  ? 'Generate Code'
                  : 'Done',

              style: const TextStyle(color: AppColors.orange),
            ),
          ),
        ],
      ),
    );
  }
}
