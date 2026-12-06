import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/notification_service.dart';
import 'package:fyp/theme/app_colors.dart';

class NotificationBadge extends StatefulWidget {
  const NotificationBadge({super.key});

  @override
  State<NotificationBadge> createState() => _NotificationBadgeState();
}

class _NotificationBadgeState extends State<NotificationBadge> {
  // Backend se communication ke liye
  final ApiService api = ApiService();

  // Current user ki session ke liye
  final SessionService session = SessionService();

  // Notification service ka object
  late final NotificationService notificationService;

  // Null ka matlab count abhi receive nahi hua
  int? unreadCount;

  @override
  void initState() {
    super.initState();

    notificationService = NotificationService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );

    loadUnreadCount();
  }

  // Backend se unread notifications ki tadaad hasil karna
  Future<void> loadUnreadCount() async {
    try {
      // Request se pehle current session hasil karo
      final sessionId = await session.getSessionId();

      if (!mounted || sessionId == null) return;

      // Notification count backend se hasil karo
      final count = await notificationService.getUnreadCount();

      // Confirm karo ke account change nahi hua
      final currentSessionId = await session.getSessionId();

      if (!mounted) return;

      if (sessionId != currentSessionId) {
        setState(() {
          unreadCount = null;
        });
        return;
      }

      // UI mein latest count show karo
      setState(() {
        unreadCount = count;
      });
    } catch (_) {
      if (!mounted) return;

      // Error par unknown count ko display mat karo
      setState(() {
        unreadCount = null;
      });
    }
  }

  @override
  void dispose() {
    // HTTP client ke resources release karo
    api.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Count available na ho ya zero ho to badge hide karo
    if (unreadCount == null || unreadCount! <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        unreadCount! > 99 ? '99+' : '$unreadCount',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
