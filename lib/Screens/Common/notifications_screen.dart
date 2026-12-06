import 'dart:async';
import 'dart:convert';

import 'package:fyp/Screens/Common/ridechat.dart';
import 'package:fyp/Screens/Driver/driverliveresponses.dart';
import 'package:fyp/Screens/Driver/driverjourney.dart';
import 'package:fyp/Screens/Rider/ridermytrips.dart';
import 'package:fyp/Screens/Rider/riderjourney.dart';
import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/notification_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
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

  // Loading aur update states
  bool isLoading = false;
  bool isUpdating = false;

  // Error message
  String? errorMessage;

  // Purani notifications load karne ke liye
  int? nextBeforeId;

  // Current authenticated session
  String? screenSessionId;

  // Session access khatam ho gayi hai
  bool sessionLost = false;

  // SignalR subscription cancel karne ke liye
  VoidCallback? unsubscribe;

  // Backup refresh timer
  Timer? refreshTimer;

  // Pending realtime update
  bool refreshPending = false;

  @override
  void initState() {
    super.initState();

    // Notification service initialize karo
    notificationService = NotificationService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );

    // SignalR notification events ke liye subscribe karo
    unsubscribe = SharedRealtimeService.instance.subscribe((resources) {
      scheduleRefresh();
    }, resources: {'Notifications'});

    // Backup refresh har 30 seconds baad
    refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        scheduleRefresh();
      }
    });

    // Initial notifications load karo
    loadNotifications();
  }

  // SignalR event receive hone par refresh karo
  void scheduleRefresh() {
    if (!mounted || sessionLost) return;

    // Agar request already chal rahi hai
    if (isLoading || isUpdating) {
      refreshPending = true;
      return;
    }

    loadNotifications();
  }

  // Check karo ke related ride current driver ki hai ya nahi
  Future<bool> isDriverOfRide(int rideId) async {
    final protectedApi = notificationService.protectedApi;

    // Current authenticated user hasil karo
    final userResponse = await protectedApi.get('/api/Auth/me');

    if (userResponse.statusCode != 200) {
      throw ApiResponseException(
        userResponse.statusCode,
        'Unable to verify user.',
      );
    }

    final user = jsonDecode(userResponse.body);

    final userId = int.tryParse(user['userId'].toString());

    if (userId == null || userId <= 0) {
      throw StateError('Invalid user ID.');
    }

    // Related driver ride ki details hasil karo
    final rideResponse = await protectedApi.get('/api/driver/rides/$rideId');

    // Driver ride accessible nahi hai
    if (rideResponse.statusCode == 404 || rideResponse.statusCode == 403) {
      return false;
    }

    if (rideResponse.statusCode != 200) {
      throw ApiResponseException(
        rideResponse.statusCode,
        'Unable to verify ride.',
      );
    }

    final ride = jsonDecode(rideResponse.body);

    final driverId = int.tryParse(ride['driverUserId'].toString());

    if (driverId == null || driverId <= 0) {
      throw StateError('Invalid driver ID.');
    }

    // Current user aur ride driver compare karo
    return driverId == userId;
  }

  // Notification type ke mutabiq related screen select karo
  Future<Widget?> getRelatedScreen(Map<String, dynamic> notification) async {
    final type = notification['notificationType'];

    final rideId = notification['rideShareId'];

    final bookingId = notification['bookingId'];

    // Notification type check karo
    switch (type) {
      // Driver ko new rider request receive hui
      case 'RideRequestReceived':
        if (rideId is! int || rideId <= 0) return null;

        return DriverLiveResponsesScreen(rideId: rideId);

      // Rider ki received invitations aur expired requests
      case 'RideInvitationReceived':
      case 'RideRequestExpired':
        return const RiderMyTripsScreen(initialTab: 1);

      // Request driver ya rider dono ki ho sakti hai
      case 'RideRequestRejected':
      case 'RideRequestCancelled':
        if (rideId is! int || rideId <= 0) return null;

        final isDriver = await isDriverOfRide(rideId);

        if (isDriver) {
          return DriverLiveResponsesScreen(rideId: rideId);
        }

        return const RiderMyTripsScreen(initialTab: 1);

      // Driver aur rider dono ko milne wali notifications
      case 'BookingConfirmed':
      case 'BookingCancelled':
      case 'PassengerNoShow':
      case 'RideCompleted':
        if (rideId is! int || rideId <= 0) return null;

        final isDriver = await isDriverOfRide(rideId);

        if (isDriver) {
          return DriverJourneyScreen(rideId: rideId);
        }

        // Role-specific access existing My Trips API verify karegi
        return const RiderMyTripsScreen(initialTab: 2);

      // Sirf rider ko milne wali journey notifications
      case 'DriverArrived':
      case 'DriverApproaching':
      case 'PickupDelayed':
      case 'PassengerPickedUp':
      case 'PassengerDroppedOff':
      case 'FareFinalized':

        // Journey open karne ke liye dono IDs chahiye
        if (rideId is int && rideId > 0 && bookingId is int && bookingId > 0) {
          return RiderJourneyScreen(rideId: rideId, bookingId: bookingId);
        }

        // IDs available na hon toh bookings list kholo
        return const RiderMyTripsScreen(initialTab: 2);

      // Whole ride event mein booking ID available nahi hoti
      case 'RideStarted':
        return const RiderMyTripsScreen(initialTab: 2);

      // Driver ki cancelled ride
      case 'RideCancelled':
        if (rideId is! int || rideId <= 0) return null;

        return DriverJourneyScreen(rideId: rideId);
      // New message notification se private chat open karo
      case 'NewMessage':

        // Ride aur booking IDs verify karo
        if (rideId is! int ||
            bookingId is! int ||
            rideId <= 0 ||
            bookingId <= 0) {
          return null;
        }

        // Existing private chat screen return karo
        return RideChatScreen(
          rideId: rideId,
          bookingId: bookingId,
          participantName: 'Ride #$rideId',
          participantRole: 'Booking #$bookingId',
        );
      default:

        // Unknown notification ka sirf message show karo
        return null;
    }
  }

  // Related notification screen open karna
  Future<void> openRelatedScreen(Map<String, dynamic> notification) async {
    try {
      // Current session verify karo
      final sameSession = await hasSameSession();

      if (!mounted) return;

      if (!sameSession) {
        clearPrivateData();
        return;
      }

      // Notification ki destination hasil karo
      final screen = await getRelatedScreen(notification);

      // API request ke baad session dobara verify karo
      final validSession = await hasSameSession();

      if (!mounted) return;

      if (!validSession) {
        clearPrivateData();
        return;
      }

      // Related screen available nahi hai
      if (screen == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Related details are unavailable.')),
        );

        return;
      }

      // Related screen open karo
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => screen),
      );
    } on SessionChangedException {
      clearPrivateData();
    } catch (e) {
      bool sameSession = false;

      try {
        sameSession = await hasSameSession();
      } catch (_) {
        sameSession = false;
      }

      if (!mounted) return;

      if (!sameSession || (e is ApiResponseException && e.statusCode == 401)) {
        clearPrivateData();
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open related details.')),
      );
    }
  }

  // Confirm karo ke current session change nahi hui
  Future<bool> hasSameSession() async {
    final currentSessionId = await session.getSessionId();

    return screenSessionId != null && screenSessionId == currentSessionId;
  }

  // Session expire ya change ho jaye toh private data clear karo
  void clearPrivateData() {
    if (!mounted) return;

    setState(() {
      notifications = [];
      nextBeforeId = null;
      refreshPending = false;
      sessionLost = true;

      errorMessage = 'Session unavailable. Please reopen this screen.';
    });
  }

  // Backend se notifications hasil karna
  Future<void> loadNotifications({bool loadMore = false}) async {
    // Duplicate requests se bachna
    if (!mounted || sessionLost || isLoading || isUpdating) {
      return;
    }

    // Agar purani notifications available nahi hain
    if (loadMore && nextBeforeId == null) return;

    setState(() {
      isLoading = true;
      errorMessage = null;

      // Latest refresh pending event ko handle karegi
      if (!loadMore) {
        refreshPending = false;
      }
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

      // Agli page ka cursor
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

      // Successfully received notification records confirm karo
      await acknowledgeReceivedNotifications(items);
    } catch (e) {
      // Error ke waqt bhi session verify karo
      bool sameSession = false;

      try {
        sameSession = await hasSameSession();
      } catch (_) {
        sameSession = false;
      }

      if (!mounted) return;

      final accessLost =
          !sameSession ||
          e is SessionChangedException ||
          (e is ApiResponseException && e.accessDenied);

      if (accessLost) {
        // Purane account ka data clear karo
        clearPrivateData();
      } else {
        // Temporary error par existing data preserve karo
        setState(() {
          errorMessage = 'Unable to load notifications. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        // Request ke darmiyan realtime event aya tha
        if (refreshPending && !sessionLost) {
          refreshPending = false;

          scheduleRefresh();
        }
      }
    }
  }

  // Successfully received notifications ki receipt confirm karna
  Future<void> acknowledgeReceivedNotifications(
    List<Map<String, dynamic>> items,
  ) async {
    for (final item in items) {
      // Widget remove ho gaya toh stop karo
      if (!mounted) return;

      final sameSession = await hasSameSession();

      if (!mounted) return;

      if (!sameSession) {
        throw SessionChangedException();
      }

      // Already acknowledged notification skip karo
      if (item['deliveryStatus'] == 'Acknowledged' ||
          item['acknowledgedAt'] != null) {
        continue;
      }

      // Notification ID hasil karo
      final notificationId = item['notificationId'];

      if (notificationId is! int) continue;

      try {
        // Backend ko receipt confirmation bhejo
        await notificationService.acknowledgeNotification(notificationId);

        final validSession = await hasSameSession();

        if (!mounted) return;

        if (!validSession) {
          throw SessionChangedException();
        }

        // Successful ACK ke baad local status update karo
        setState(() {
          item['deliveryStatus'] = 'Acknowledged';
        });
      } on SessionChangedException {
        rethrow;
      } on ApiResponseException catch (e) {
        // Authorization issue ko ignore mat karo
        if (e.statusCode == 401 || e.statusCode == 403) {
          rethrow;
        }

        // Notification delete ya unavailable ho gayi
        if (e.statusCode == 404) {
          continue;
        }

        // Temporary error par agli refresh mein retry hoga
        break;
      } catch (_) {
        // Failed ACK ko successful assume nahi karna
        break;
      }
    }
  }

  // Aik ya tamam notifications ko read mark karna
  Future<void> updateReadStatus({
    int? notificationId,
    bool alreadyRead = false,
  }) async {
    // Duplicate update aur stale data se bachna
    if (!mounted ||
        sessionLost ||
        isLoading ||
        isUpdating ||
        errorMessage != null) {
      return;
    }

    setState(() {
      isUpdating = true;
    });

    try {
      // Current authenticated session verify karo
      final sameSession = await hasSameSession();

      if (!mounted) return;

      if (!sameSession) {
        throw SessionChangedException();
      }

      if (notificationId == null) {
        // Tamam notifications read karo
        await notificationService.markAllAsRead();
      } else {
        // Sirf unread notification ko read mark karo
        if (!alreadyRead) {
          await notificationService.markAsRead(notificationId);
        }

        if (!mounted) return;

        final validSession = await hasSameSession();

        if (!mounted) return;

        if (!validSession) {
          throw SessionChangedException();
        }

        // Selected notification ki latest details hasil karo
        final notification = await notificationService.getNotificationById(
          notificationId,
        );

        // Details show karne se pehle session verify karo
        final currentSessionValid = await hasSameSession();

        if (!mounted) return;

        if (!currentSessionValid) {
          throw SessionChangedException();
        }

        // Selected notification ko local list mein update karo
        setState(() {
          final index = notifications.indexWhere(
            (item) => item['notificationId'] == notificationId,
          );

          if (index != -1) {
            notifications[index] = notification;
          }
        });

        // Notification details dialog show karo
        await showNotificationDetails(notification);
      }
    } catch (e) {
      bool sameSession = false;

      try {
        sameSession = await hasSameSession();
      } catch (_) {
        sameSession = false;
      }

      if (!mounted) return;

      final accessLost =
          !sameSession ||
          e is SessionChangedException ||
          (e is ApiResponseException &&
              (e.statusCode == 401 || e.statusCode == 403));

      if (accessLost) {
        clearPrivateData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to confirm operation. Refreshing notifications.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }

    if (!mounted || sessionLost) return;

    // Backend se latest authoritative data hasil karo
    await loadNotifications();
  }

  // Notification card open karna
  Future<void> openNotification(Map<String, dynamic> item) async {
    final notificationId = item['notificationId'];

    if (notificationId is! int) return;

    await updateReadStatus(
      notificationId: notificationId,
      alreadyRead: item['isRead'] == true,
    );
  }

  // Notification details dialog

  // Notification details dialog
  Future<void> showNotificationDetails(
    Map<String, dynamic> notification,
  ) async {
    if (!mounted) return;

    // Supported notification types
    final supportedTypes = [
      'RideRequestReceived',
      'RideInvitationReceived',
      'RideRequestRejected',
      'RideRequestCancelled',
      'RideRequestExpired',
      'BookingConfirmed',
      'BookingCancelled',
      'DriverArrived',
      'DriverApproaching',
      'PickupDelayed',
      'PassengerPickedUp',
      'PassengerDroppedOff',
      'PassengerNoShow',
      'RideStarted',
      'RideCompleted',
      'FareFinalized',
      'RideCancelled',
      'NewMessage',
    ];

    final canOpenDetails = supportedTypes.contains(
      notification['notificationType'],
    );

    // Dialog se user ka selected action hasil karo
    final bool? viewDetails = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          title: Text(
            notification['title']?.toString() ?? '',
            style: const TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  notification['message']?.toString() ?? '',
                  style: const TextStyle(color: AppColors.grey),
                ),

                const SizedBox(height: 12),

                Text(
                  formatTime(notification['createdAt']),
                  style: const TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          actions: [
            // Sirf dialog close karo
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.grey),
              ),
            ),

            // Related screen available ho to button show karo
            if (canOpenDetails)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                ),

                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },

                child: Text(
                  notification['notificationType'] == 'NewMessage'
                      ? 'Open Chat'
                      : 'View Details',
                ),
              ),
          ],
        );
      },
    );

    if (!mounted) return;

    // User ne View Details press kiya hai
    if (viewDetails == true) {
      await openRelatedScreen(notification);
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

    return GestureDetector(
      onTap: isLoading || isUpdating || errorMessage != null
          ? null
          : () {
              openNotification(item);
            },

      child: Container(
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
                        item['notificationType'] == 'NewMessage'
                            ? Icons.chat_bubble_outline
                            : Icons.notifications_none,

                        color: isRead ? AppColors.grey : AppColors.orange,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Notification details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // Notification title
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

                          // Notification message
                          Text(
                            item['message']?.toString() ?? '',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.grey,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Notification date aur time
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
            // Empty notification list
            if (notifications.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 100),

                child: Column(
                  children: [
                    const Icon(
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
                onPressed: isUpdating || sessionLost
                    ? null
                    : () {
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
          // Manual refresh button
          IconButton(
            onPressed: isLoading || isUpdating || sessionLost
                ? null
                : () => loadNotifications(),

            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Screen heading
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

            // Mark all as read button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,

                children: [
                  TextButton(
                    onPressed:
                        isLoading ||
                            isUpdating ||
                            sessionLost ||
                            errorMessage != null ||
                            screenSessionId == null
                        ? null
                        : () {
                            updateReadStatus();
                          },

                    child: const Text(
                      'Mark all as read',
                      style: TextStyle(color: AppColors.orange),
                    ),
                  ),
                ],
              ),
            ),

            // Update ki loading show karo
            if (isUpdating)
              const LinearProgressIndicator(
                color: AppColors.orange,
                backgroundColor: AppColors.cream,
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

                    if (!sessionLost)
                      TextButton(
                        onPressed: isLoading || isUpdating
                            ? null
                            : () => loadNotifications(),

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
    // SignalR subscription remove karo
    unsubscribe?.call();

    // Backup refresh timer stop karo
    refreshTimer?.cancel();

    // HTTP client resources release karo
    api.close();

    super.dispose();
  }
}
