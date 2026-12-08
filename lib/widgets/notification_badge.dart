import 'dart:async';

import 'package:fyp/Screens/Common/notifications_screen.dart';

import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/notification_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/theme/app_colors.dart';

class NotificationBadge extends StatefulWidget {
  final bool showBell;
  const NotificationBadge({super.key, this.showBell = false});

  @override
  State<NotificationBadge> createState() => _NotificationBadgeState();
}

class _NotificationBadgeState extends State<NotificationBadge>
    with WidgetsBindingObserver {
  // Services ke objects
  final ApiService api = ApiService();
  final SessionService session = SessionService();

  late final NotificationService notificationService;

  // Unread notifications ki tadaad
  int? unreadCount;

  // SignalR subscription cancel karne ke liye
  VoidCallback? unsubscribe;

  // Backup refresh timer
  Timer? refreshTimer;

  // Duplicate API requests se bachna
  bool isLoading = false;

  // Request ke darmiyan event receive ho toh yaad rakho
  bool refreshPending = false;

  // Current authenticated session
  String? badgeSessionId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SessionService.sessionChanges.addListener(sessionChanged);
    NotificationService.readChanges.addListener(loadUnreadCount);

    notificationService = NotificationService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );

    // SignalR notification events receive karo
    unsubscribe = SharedRealtimeService.instance.subscribe((resources) {
      loadUnreadCount();
    }, resources: {'Notifications'});

    // Backup refresh har 30 seconds baad
    refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        loadUnreadCount();
      }
    });

    // Initial unread count hasil karo
    loadUnreadCount();
  }

  // Backend se unread notifications ki tadaad hasil karna
  Future<void> loadUnreadCount() async {
    if (!mounted) return;

    // Agar request pehle se chal rahi hai
    if (isLoading) {
      refreshPending = true;
      return;
    }

    isLoading = true;
    refreshPending = false;

    try {
      // Current session hasil karo
      final sessionId = await session.getSessionId();

      if (!mounted) return;

      if (sessionId == null) {
        throw SessionChangedException();
      }

      // Badge ko current session ke sath bind karo
      badgeSessionId = sessionId;

      if (badgeSessionId != sessionId) {
        throw SessionChangedException();
      }

      // Backend se unread count hasil karo
      final count = await notificationService.getUnreadCount();

      // Request ke darmiyan session change check karo
      final currentSessionId = await session.getSessionId();

      if (!mounted) return;

      if (currentSessionId != sessionId || badgeSessionId != sessionId) {
        throw SessionChangedException();
      }

      // Latest count UI mein show karo
      setState(() {
        unreadCount = count;
      });
    } catch (_) {
      if (!mounted) return;

      // Unknown ya unauthorized count display mat karo
      setState(() {
        unreadCount = null;
      });
    } finally {
      isLoading = false;

      // Request ke darmiyan event aya tha
      if (mounted && refreshPending) {
        refreshPending = false;

        loadUnreadCount();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.showBell) {
      return Material(
        color: Colors.transparent,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: 'Notifications',
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () async {
                final id = await session.getSessionId();
                if (!context.mounted || id == null) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
                if (mounted) loadUnreadCount();
              },
            ),
            if (unreadCount != null && unreadCount! > 0)
              Positioned(
                right: 0,
                top: 0,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      unreadCount! > 99 ? '99+' : '$unreadCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    // Zero ya unavailable count par badge hide karo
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

  void sessionChanged() {
    if (!mounted) return;
    // Purane user ki tadaad logout ya account tabdeeli par foran hata dein.
    setState(() {
      unreadCount = null;
      badgeSessionId = null;
    });
    loadUnreadCount();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) loadUnreadCount();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SessionService.sessionChanges.removeListener(sessionChanged);
    NotificationService.readChanges.removeListener(loadUnreadCount);
    // SignalR subscription remove karo
    unsubscribe?.call();

    // Backup timer band karo
    refreshTimer?.cancel();

    // HTTP client close karo
    api.close();

    super.dispose();
  }
}
