import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/notification_service.dart';
import 'package:fyp/theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Services ke objects
  final ApiService api = ApiService();
  final SessionService session = SessionService();

  late final NotificationService notificationService;

  // Backend se received notifications
  List<Map<String, dynamic>> notifications = [];

  bool isLoading = false;
  String? errorMessage;

  // Purani notifications load karne ke liye
  int? nextBeforeId;

  // Current screen ki authenticated session
  String? screenSessionId;

  @override
  void initState() {
    super.initState();

    notificationService = NotificationService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );

    loadNotifications();
  }

  // Backend se notifications hasil karna
  Future<void> loadNotifications({bool loadMore = false}) async {
    // Duplicate request se bachna
    if (isLoading) return;

    // Agar purani notifications nahi hain
    if (loadMore && nextBeforeId == null) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Current authenticated session hasil karo
      final sessionId = await session.getSessionId();

      if (!mounted) return;

      if (sessionId == null) {
        throw SessionChangedException();
      }

      // Screen ko pehli session ke sath bind karo
      screenSessionId ??= sessionId;

      if (screenSessionId != sessionId) {
        throw SessionChangedException();
      }

      // Latest ya purani notifications hasil karo
      final data = await notificationService.getNotifications(
        beforeId: loadMore ? nextBeforeId : null,
      );

      // Request ke darmiyan account change check karo
      final currentSessionId = await session.getSessionId();

      if (!mounted) return;

      if (screenSessionId != currentSessionId) {
        throw SessionChangedException();
      }

      // JSON items ko Dart List mein convert karo
      final items = List<Map<String, dynamic>>.from(data['items']);

      final cursor = data['nextBeforeId'] as int?;

      setState(() {
        if (loadMore) {
          // Purani notifications list mein add karo
          notifications.addAll(items);
        } else {
          // Latest notifications se list replace karo
          notifications = items;
        }

        nextBeforeId = cursor;
      });
    } catch (e) {
      // Error ke waqt bhi session verify karo
      bool sameSession = false;

      try {
        sameSession =
            screenSessionId != null &&
            await session.getSessionId() == screenSessionId;
      } catch (_) {
        sameSession = false;
      }

      if (!mounted) return;

      final accessLost =
          !sameSession ||
          e is SessionChangedException ||
          (e is ApiResponseException && e.accessDenied);

      setState(() {
        if (accessLost) {
          // Purane account ka private data clear karo
          notifications = [];
          nextBeforeId = null;

          errorMessage = 'Session unavailable. Please reopen this screen.';
        } else {
          // Temporary error par existing data preserve karo
          errorMessage = 'Unable to load notifications. Please try again.';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Backend timestamp ko local time mein show karna
  String formatTime(dynamic value) {
    if (value is! String) return '';

    final parsedDate = DateTime.tryParse(value);

    if (parsedDate == null) return '';

    final date = parsedDate.toLocal();

    final localizations = MaterialLocalizations.of(context);

    final day = localizations.formatShortDate(date);

    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date));

    return '$day · $time';
  }

  // Aik notification ka card
  Widget buildNotificationCard(Map<String, dynamic> item) {
    // Notification read hai ya nahi
    final bool isRead = item['isRead'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),

        child: Stack(
          children: [
            // Unread notification ke liye orange line
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                color: isRead ? AppColors.border : AppColors.orange,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // Notification icon
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: isRead
                        ? const Color(0xFFF4F4F4)
                        : AppColors.cream,

                    child: Icon(
                      Icons.notifications_none,
                      color: isRead ? AppColors.grey : AppColors.orange,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Notification details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          item['title']?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.black,
                            fontWeight: isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          item['message']?.toString() ?? '',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.grey,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          formatTime(item['createdAt']),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Unread notification ka orange dot
                  if (!isRead)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(left: 8, top: 5),
                      decoration: const BoxDecoration(
                        color: AppColors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Notification list ka main UI
  Widget buildNotificationList() {
    // Pehli request ki loading
    if (isLoading && notifications.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }

    return RefreshIndicator(
      color: AppColors.orange,

      // Screen ko pull down karne par refresh
      onRefresh: () => loadNotifications(),

      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(16),

        // Last item loading ya load more ke liye
        itemCount: notifications.length + 1,

        itemBuilder: (context, index) {
          if (index == notifications.length) {
            // Empty list
            if (notifications.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 100),

                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_none,
                      size: 60,
                      color: AppColors.grey,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      errorMessage == null
                          ? 'No notifications yet'
                          : 'Notifications unavailable',
                      style: const TextStyle(color: AppColors.grey),
                    ),
                  ],
                ),
              );
            }

            // Purani notifications load ho rahi hain
            if (isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.orange),
              );
            }

            // Agli page available hai
            if (nextBeforeId != null) {
              return TextButton(
                onPressed: () {
                  loadNotifications(loadMore: true);
                },
                child: const Text(
                  'Load more',
                  style: TextStyle(color: AppColors.orange),
                ),
              );
            }

            return const SizedBox.shrink();
          }

          // Har notification ka card banao
          return buildNotificationCard(notifications[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.black,
        elevation: 0,
        centerTitle: true,

        title: const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Hum',
                style: TextStyle(
                  color: AppColors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: 'Rah',
                style: TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        actions: [
          IconButton(
            onPressed: isLoading ? null : () => loadNotifications(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 4),

              child: Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),

              child: Text(
                'Your latest notifications',
                style: TextStyle(fontSize: 14, color: AppColors.grey),
              ),
            ),

            // Error message aur retry button
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(16),

                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),

                    TextButton(
                      onPressed: isLoading ? null : () => loadNotifications(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 8),

            // Remaining space notification list ko do
            Expanded(child: buildNotificationList()),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }
}
