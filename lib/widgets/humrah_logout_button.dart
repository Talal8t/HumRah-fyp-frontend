import 'package:flutter/material.dart';

import '../services/humrah_api.dart';

class HumrahLogoutButton extends StatelessWidget {
  // Existing Login Screen tak navigation parent screen degi.
  final WidgetBuilder loginScreenBuilder;

  const HumrahLogoutButton({super.key, required this.loginScreenBuilder});

  Future<void> _handleLogout(BuildContext context) async {
    // Galti se logout na ho, pehle confirmation lo.
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    // Login session ka JWT token clear karo.
    HumrahApi.instance.logout();

    // Saari previous screens remove karke Login open karo.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: loginScreenBuilder),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.logout, color: Colors.red),
      title: const Text(
        'Logout',
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => _handleLogout(context),
    );
  }
}
