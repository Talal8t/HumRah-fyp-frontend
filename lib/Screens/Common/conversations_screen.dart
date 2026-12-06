import 'package:flutter/material.dart';

import 'dart:async';

import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_message_service.dart';

import 'package:fyp/Screens/Common/ridechat.dart';
import 'package:fyp/theme/app_colors.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen>
    with WidgetsBindingObserver {
  // SignalR subscription remove karne ke liye
  VoidCallback? unsubscribeRealtime;

  // Backup polling timer
  Timer? refreshTimer;

  // Pending realtime refresh
  bool refreshPending = false;

  // Application foreground mein hai ya nahi
  bool foreground = true;
  // =====================================
  // SERVICES
  // =====================================

  final ApiService api = ApiService();

  final SessionService session = SessionService();

  late final RideMessageService messageService;

  // =====================================
  // STATE VARIABLES
  // =====================================

  // Backend se received conversations
  List<Map<String, dynamic>> conversations = [];

  bool isLoading = false;

  // Chat screen open ho rahi hai
  bool isOpeningChat = false;

  String? errorMessage;

  // Purani conversations ka cursor
  int? nextBeforeBookingId;

  // Current authenticated session
  String? screenSessionId;

  bool sessionLost = false;

  // Selected filter
  String selectedFilter = 'All';

  final List<String> filters = ['All', 'Unread', 'History'];

  // =====================================
  // INITIALIZATION
  // =====================================

  @override
  void initState() {
    super.initState();

    // Application lifecycle observe karo
    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    // Messaging service initialize karo
    messageService = RideMessageService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );

    // Automatic updates start karo
    if (foreground) {
      startAutomaticUpdates();
    }
  }

  // SignalR aur backup polling start karna
  void startAutomaticUpdates() {
    if (!mounted || !foreground || sessionLost) {
      return;
    }

    // Existing shared SignalR connection subscribe karo
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe((
      resources,
    ) {
      scheduleRefresh();
    }, resources: {'Messages', 'Lifecycle'});

    // Purana timer remove karo
    refreshTimer?.cancel();

    // Backup polling har 30 seconds baad
    refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      scheduleRefresh();
    });

    // Initial ya resumed conversation refresh
    scheduleRefresh();
  }

  // Realtime event receive hone par refresh manage karo
  void scheduleRefresh() {
    if (!mounted || sessionLost) return;

    // Application background mein hai
    // Ya doosri request already chal rahi hai
    if (!foreground || isLoading || isOpeningChat) {
      refreshPending = true;
      return;
    }

    // Backend se latest conversations hasil karo
    loadConversations();
  }

  // Automatic updates band karna
  void stopAutomaticUpdates() {
    // Timer stop karo
    refreshTimer?.cancel();

    refreshTimer = null;

    // SignalR subscription remove karo
    unsubscribeRealtime?.call();

    unsubscribeRealtime = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    final active = state == AppLifecycleState.resumed;

    if (active == foreground) return;

    foreground = active;

    if (foreground) {
      // Application dobara open hui
      startAutomaticUpdates();
    } else {
      // Application background mein chali gayi
      stopAutomaticUpdates();
    }
  }

  // =====================================
  // SESSION VERIFICATION
  // =====================================

  Future<void> verifySession() async {
    final sessionId = await session.getSessionId();

    if (sessionId == null) {
      throw SessionChangedException();
    }

    // Pehli session ko save karo
    screenSessionId ??= sessionId;

    // Account change nahi hona chahiye
    if (screenSessionId != sessionId) {
      throw SessionChangedException();
    }
  }

  // Purane account ka private data clear karo
  void clearPrivateData() {
    stopAutomaticUpdates();

    refreshPending = false;
    if (!mounted) return;

    setState(() {
      conversations = [];
      nextBeforeBookingId = null;
      sessionLost = true;

      errorMessage = 'Session unavailable. Please reopen this screen.';
    });
  }

  // =====================================
  // LOAD CONVERSATIONS
  // =====================================

  Future<void> loadConversations({bool loadMore = false}) async {
    // Duplicate requests se bachna
    if (!mounted || !foreground || isLoading || isOpeningChat || sessionLost) {
      return;
    }

    // Agli page available nahi hai
    if (loadMore && nextBeforeBookingId == null) {
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;

      // Latest refresh pending event ko handle karegi
      if (!loadMore) {
        refreshPending = false;
      }
    });

    try {
      // Current user ki session verify karo
      await verifySession();

      if (!mounted) return;

      // Backend se conversations hasil karo
      final data = await messageService.getConversations(
        beforeBookingId: loadMore ? nextBeforeBookingId : null,
      );

      // API response ke baad session verify karo
      await verifySession();

      if (!mounted) return;

      // Backend items ko Dart List mein convert karo
      final items = List<Map<String, dynamic>>.from(data['items']);

      final cursor = data['nextBeforeBookingId'] as int?;

      setState(() {
        if (loadMore) {
          // Duplicate bookings add nahi karni
          for (final item in items) {
            final exists = conversations.any(
              (conversation) => conversation['bookingId'] == item['bookingId'],
            );

            if (!exists) {
              conversations.add(item);
            }
          }
        } else {
          // Latest conversations list mein store karo
          conversations = items;
        }

        nextBeforeBookingId = cursor;
      });
    } on SessionChangedException {
      clearPrivateData();
    } on ConversationAccessException {
      clearPrivateData();
    } catch (_) {
      // Error ke waqt bhi current session verify karo
      bool sameSession = false;

      try {
        sameSession =
            screenSessionId != null &&
            await session.getSessionId() == screenSessionId;
      } catch (_) {
        sameSession = false;
      }

      if (!mounted) return;

      if (!sameSession) {
        clearPrivateData();
      } else {
        // Temporary error par existing data preserve karo
        setState(() {
          errorMessage = 'Unable to load conversations. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        // Request ke darmiyan realtime event aya tha
        if (refreshPending && foreground && !sessionLost && !isOpeningChat) {
          scheduleRefresh();
        }
      }
    }
  }

  // =====================================
  // FILTER CONVERSATIONS
  // =====================================

  List<Map<String, dynamic>> get filteredConversations {
    if (selectedFilter == 'Unread') {
      // Sirf unread conversations show karo
      return conversations.where((item) {
        final count = item['unreadCount'];

        return count is int && count > 0;
      }).toList();
    }

    if (selectedFilter == 'History') {
      // Closed conversations show karo
      return conversations.where((item) {
        return item['canSend'] == false;
      }).toList();
    }

    // All conversations
    return conversations;
  }

  // =====================================
  // OPEN CHAT
  // =====================================

  Future<void> openChat(Map<String, dynamic> conversation) async {
    if (!mounted ||
        isLoading ||
        isOpeningChat ||
        sessionLost ||
        errorMessage != null) {
      return;
    }

    // Conversation ki required IDs hasil karo
    final rideId = conversation['rideShareId'];

    final bookingId = conversation['bookingId'];

    if (rideId is! int || bookingId is! int || rideId <= 0 || bookingId <= 0) {
      return;
    }

    setState(() {
      isOpeningChat = true;
    });
    // Inbox polling temporarily band karo
    stopAutomaticUpdates();

    try {
      // Chat open karne se pehle session verify karo
      await verifySession();

      if (!mounted) return;

      // Existing private chat screen open karo
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RideChatScreen(
            rideId: rideId,
            bookingId: bookingId,

            // Name backend DTO mein available nahi hai
            participantName: 'Ride #$rideId',

            participantRole: 'Booking #$bookingId',
          ),
        ),
      );

      // Chat se wapas aane par session check karo
      await verifySession();
    } on SessionChangedException {
      clearPrivateData();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open conversation.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isOpeningChat = false;
        });
      }
    }

    if (!mounted || sessionLost) return;

    // Chat se wapas aane par automatic updates start karo
    if (foreground) {
      startAutomaticUpdates();
    }
  }

  // =====================================
  // FORMAT TIME
  // =====================================

  String formatTime(dynamic value) {
    if (value is! String) return '';

    final date = DateTime.tryParse(value)?.toLocal();

    if (date == null) return '';

    final now = DateTime.now();

    // Agar message aaj ka hai
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return TimeOfDay.fromDateTime(date).format(context);
    }

    // Purane message ki date show karo
    return MaterialLocalizations.of(context).formatShortDate(date);
  }

  // =====================================
  // FILTER BUTTONS
  // =====================================

  Widget buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          for (final filter in filters)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),

                  onTap: () {
                    setState(() {
                      selectedFilter = filter;
                    });
                  },

                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),

                    decoration: BoxDecoration(
                      color: selectedFilter == filter
                          ? AppColors.orange
                          : Colors.white,

                      borderRadius: BorderRadius.circular(10),

                      border: Border.all(
                        color: selectedFilter == filter
                            ? AppColors.orange
                            : AppColors.border,
                      ),
                    ),

                    child: Text(
                      filter,

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,

                        color: selectedFilter == filter
                            ? Colors.white
                            : AppColors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // =====================================
  // CONVERSATION CARD
  // =====================================

  Widget buildConversationCard(Map<String, dynamic> item) {
    final rideId = item['rideShareId'];

    final bookingId = item['bookingId'];

    final unreadCount = item['unreadCount'] is int
        ? item['unreadCount'] as int
        : 0;

    final canSend = item['canSend'] == true;

    final bookingStatus = item['bookingStatus']?.toString() ?? '';

    // Last message null bhi ho sakta hai
    final lastMessage = item['lastMessage'];

    String preview = 'No messages yet';

    String time = '';

    if (lastMessage is Map<String, dynamic>) {
      preview = lastMessage['messageText']?.toString() ?? '';

      // Apna message ho toh You show karo
      if (lastMessage['isMine'] == true) {
        preview = 'You: $preview';
      }

      time = formatTime(lastMessage['sentAt']);
    }

    return GestureDetector(
      onTap: isLoading || isOpeningChat || sessionLost || errorMessage != null
          ? null
          : () => openChat(item),

      child: Container(
        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(16),

          border: Border.all(color: AppColors.border),
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Participant ka generic icon
            const CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.cream,
              child: Icon(Icons.person_outline, color: AppColors.orange),
            ),

            const SizedBox(width: 12),

            // Conversation ki details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ride #$rideId',

                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Text(
                        time,

                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Booking #$bookingId',

                    style: const TextStyle(color: AppColors.grey, fontSize: 12),
                  ),

                  const SizedBox(height: 8),

                  // Last message preview
                  Text(
                    preview,

                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.black,
                      fontWeight: unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      // Booking status
                      Expanded(
                        child: Text(
                          canSend
                              ? bookingStatus
                              : '$bookingStatus · Read only',

                          style: TextStyle(
                            fontSize: 11,

                            color: canSend
                                ? const Color(0xFF278347)
                                : AppColors.grey,
                          ),
                        ),
                      ),

                      // Unread messages ka badge
                      if (unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),

                          decoration: BoxDecoration(
                            color: AppColors.orange,

                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: Text(
                            unreadCount > 99 ? '99+' : '$unreadCount',

                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // CONVERSATION LIST
  // =====================================

  Widget buildConversationList() {
    final items = filteredConversations;

    // Initial loading
    if (isLoading && conversations.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }

    return RefreshIndicator(
      color: AppColors.orange,

      onRefresh: () => loadConversations(),

      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(16),

        itemCount: items.length + 1,

        itemBuilder: (context, index) {
          if (index == items.length) {
            return Column(
              children: [
                // Empty state
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(30),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline,
                          size: 55,
                          color: AppColors.grey,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          errorMessage != null
                              ? 'Conversations unavailable'
                              : selectedFilter == 'Unread'
                              ? 'No unread conversations'
                                    ' in loaded results'
                              : selectedFilter == 'History'
                              ? 'No history in loaded results'
                              : 'No conversations yet',

                          textAlign: TextAlign.center,

                          style: const TextStyle(color: AppColors.grey),
                        ),

                        const SizedBox(height: 8),

                        if (conversations.isEmpty && errorMessage == null)
                          const Text(
                            'Your confirmed ride conversations '
                            'will appear here.',

                            textAlign: TextAlign.center,

                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),

                // Load more ki loading
                if (isLoading)
                  const CircularProgressIndicator(color: AppColors.orange)
                // Purani conversations available hain
                else if (nextBeforeBookingId != null)
                  TextButton(
                    onPressed: isOpeningChat || sessionLost
                        ? null
                        : () {
                            loadConversations(loadMore: true);
                          },

                    child: const Text(
                      'Load more',
                      style: TextStyle(color: AppColors.orange),
                    ),
                  ),
              ],
            );
          }

          return buildConversationCard(items[index]);
        },
      ),
    );
  }

  // =====================================
  // MAIN SCREEN
  // =====================================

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
            onPressed: isLoading || isOpeningChat || sessionLost
                ? null
                : () => loadConversations(),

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
                'Messages',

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
                'Your private ride conversations',

                style: TextStyle(fontSize: 14, color: AppColors.grey),
              ),
            ),

            // All, Unread aur History filters
            buildFilters(),

            if (isOpeningChat)
              const LinearProgressIndicator(color: AppColors.orange),

            // Connection error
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
                        onPressed: isLoading || isOpeningChat
                            ? null
                            : () => loadConversations(),

                        child: const Text('Retry'),
                      ),
                  ],
                ),
              ),

            // Remaining space conversation list ko do
            Expanded(child: buildConversationList()),
          ],
        ),
      ),
    );
  }

  // =====================================
  // RELEASE RESOURCES
  // =====================================

  @override
  void dispose() {
    // SignalR aur timer resources release karo
    stopAutomaticUpdates();

    // Application lifecycle observer remove karo
    WidgetsBinding.instance.removeObserver(this);

    // HTTP client close karo
    api.close();

    super.dispose();
  }
}
