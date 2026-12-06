import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_message_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';

// Driver aur rider dono isi private booking chat ko use karte hain.
class RideChatScreen extends StatefulWidget {
  final int rideId;
  final int bookingId;
  final String participantName;
  final String participantRole;
  final RideMessageService? messageService;

  const RideChatScreen({
    super.key,
    required this.rideId,
    required this.bookingId,
    required this.participantName,
    required this.participantRole,
    this.messageService,
  });

  @override
  State<RideChatScreen> createState() => _RideChatScreenState();
}

class _RideChatScreenState extends State<RideChatScreen>
    with WidgetsBindingObserver {
  // =====================================
  // COLORS
  // =====================================

  static const accent = Color(0xFFE86A2A);
  static const page = Color(0xFFF6F4F0);
  static const border = Color(0xFFDED8D0);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);

  // =====================================
  // SERVICES
  // =====================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final messagesService =
      widget.messageService ?? RideMessageService(protectedApi: protectedApi);

  final input = TextEditingController();

  final scroll = ScrollController();
  // Read receipt ki request chal rahi hai ya nahi
  bool markingRead = false;

  // Aakhri successfully confirmed read message ki ID
  int lastReadThrough = 0;
  // =====================================
  // STATE MANAGEMENT
  // =====================================

  Timer? timer;
  Timer? eventTimer;

  bool refreshQueued = false;

  VoidCallback? unsubscribeRealtime;

  bool foreground = true;
  bool loading = false;
  bool sending = false;
  bool canSend = false;
  bool loaded = false;
  String? loadedSessionId;
  bool accessDenied = false;

  int generation = 0;

  int? beforeId;

  String? error;
  String? pendingId;
  String? pendingText;

  List<Map<String, dynamic>> messages = [];

  @override
  void initState() {
    super.initState();
    // User scroll kare toh read receipt check karo
    scroll.addListener(scheduleReadReceipt);
    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    if (foreground) {
      startPolling();
    }
  }

  // Latest unread incoming message ki ID hasil karo
  int getLatestUnreadMessageId() {
    int latestId = 0;

    for (final message in messages) {
      final messageId = message['messageId'];

      // Sirf received aur unread messages check karo
      if (message['isMine'] == false &&
          message['readAt'] == null &&
          messageId is int) {
        // Sab se bari message ID save karo
        if (messageId > latestId) {
          latestId = messageId;
        }
      }
    }

    return latestId;
  }

  // Received messages ko read mark karna
  Future<void> markIncomingMessagesAsRead() async {
    // Screen active aur data successfully loaded hona chahiye
    if (!mounted ||
        !foreground ||
        !loaded ||
        loading ||
        sending ||
        markingRead ||
        accessDenied ||
        error != null) {
      return;
    }

    // Chat kisi doosri screen ke peechay open na ho
    if (ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    // User latest messages ke paas hona chahiye
    if (!scroll.hasClients || scroll.position.extentAfter > 8) {
      return;
    }

    // Latest unread incoming message ki ID
    final throughId = getLatestUnreadMessageId();

    // Koi naya unread message available nahi hai
    if (throughId <= lastReadThrough) {
      return;
    }

    // Current lifecycle generation save karo
    final epoch = generation;

    setState(() {
      markingRead = true;
    });

    try {
      // Current authenticated session verify karo
      await verifyChatSession();

      if (!mounted ||
          !foreground ||
          epoch != generation ||
          ModalRoute.of(context)?.isCurrent != true ||
          !scroll.hasClients ||
          scroll.position.extentAfter > 8) {
        return;
      }

      // Backend ko read confirmation bhejo
      await messagesService.markMessagesAsRead(
        widget.rideId,
        widget.bookingId,
        throughId,
      );

      // API request ke baad session verify karo
      await verifyChatSession();

      if (!mounted || epoch != generation) {
        return;
      }

      // Successful read receipt confirm ho gayi
      lastReadThrough = throughId;

      // Backend se updated readAt values retrieve karni hain
      refreshQueued = true;
    } on SessionChangedException {
      if (mounted) {
        setState(denyAccess);
      }
    } on ConversationAccessException {
      if (mounted && epoch == generation) {
        setState(denyAccess);
      }
    } catch (_) {
      // Temporary failure par read status change mat karo
      // Agli polling request par dobara try ho sakta hai
    } finally {
      if (mounted) {
        setState(() {
          markingRead = false;
        });

        if (foreground && !accessDenied) {
          if (epoch != generation) {
            scheduleRefresh();
          } else {
            flushRefresh();
          }
        }
      }
    }
  }

  // UI render hone ke baad read receipt check karo
  void scheduleReadReceipt() {
    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      markIncomingMessagesAsRead();
    });
  }
  // =====================================
  // AUTOMATIC UPDATES
  // =====================================

  void startPolling() {
    timer?.cancel();

    loadMessages();

    // Shared SignalR connection subscribe karna.
    unsubscribeRealtime ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'Messages', 'Lifecycle'},
    );

    // SignalR fail ho to bhi har 5 seconds mein messages check karo.
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (accessDenied) return;

      scheduleRefresh();
    });
  }

  // Multiple realtime events aik hi refresh mein combine karo.
  void scheduleRefresh() {
    if (!mounted || !foreground || accessDenied) return;

    refreshQueued = true;

    eventTimer?.cancel();

    eventTimer = Timer(const Duration(milliseconds: 300), flushRefresh);
  }

  // Agar already request chal rahi hai to duplicate request na bhejo.
  // Duplicate refresh requests prevent karna
  void flushRefresh() {
    if (!mounted ||
        !foreground ||
        accessDenied ||
        !refreshQueued ||
        loading ||
        sending ||
        markingRead) {
      return;
    }

    refreshQueued = false;

    loadMessages();
  }

  // =====================================
  // APP LIFECYCLE
  // =====================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    final active = state == AppLifecycleState.resumed;

    if (active == foreground) return;

    foreground = active;

    generation++;

    timer?.cancel();

    eventTimer?.cancel();

    refreshQueued = false;

    if (active) {
      startPolling();
    } else {
      unsubscribeRealtime?.call();

      unsubscribeRealtime = null;

      setState(() {
        canSend = false;
        messages = [];
        loaded = false;
        beforeId = null;
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();

    eventTimer?.cancel();

    unsubscribeRealtime?.call();

    unsubscribeRealtime = null;

    WidgetsBinding.instance.removeObserver(this);

    input.dispose();
    // Scroll listener remove karo
    scroll.removeListener(scheduleReadReceipt);

    scroll.dispose();

    api.close();

    super.dispose();
  }

  // =====================================
  // MERGE MESSAGES
  // =====================================

  // Server ke message IDs se duplicate bubbles prevent karo.
  void mergeMessages(List raw) {
    final byId = <int, Map<String, dynamic>>{};

    for (final item in [...messages, ...raw]) {
      if (item is Map<String, dynamic> &&
          item['messageId'] is int &&
          item['rideShareId'] == widget.rideId &&
          item['bookingId'] == widget.bookingId) {
        byId[item['messageId'] as int] = item;
      }
    }

    messages = byId.values.toList()
      ..sort(
        (a, b) => (a['messageId'] as int).compareTo(b['messageId'] as int),
      );
  }

  // Pending message agar backend par save ho gaya hai
  // to dobara send karne ki zaroorat nahi.
  void clearIfCommitted() {
    if (pendingId != null &&
        messages.any(
          (m) =>
              m['isMine'] == true &&
              m['clientMessageId']?.toString().toLowerCase() ==
                  pendingId!.toLowerCase(),
        )) {
      pendingId = null;

      pendingText = null;

      input.clear();
    }
  }

  void denyAccess() {
    messages = [];
    pendingId = null;
    pendingText = null;
    input.clear();
    timer?.cancel();
    eventTimer?.cancel();
    canSend = false;
    lastReadThrough = 0;
    refreshQueued = false;
    accessDenied = true;

    unsubscribeRealtime?.call();

    unsubscribeRealtime = null;

    beforeId = null;

    error = 'Conversation unavailable. Check your session or booking.';
  }

  // =====================================
  // LOAD MESSAGES
  // =====================================

  Future<void> verifyChatSession() async {
    final id = await session.getSessionId();
    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      throw SessionChangedException();
    }
    loadedSessionId = id;
  }

  Future<void> loadMessages({bool older = false}) async {
    if (!mounted ||
        !foreground ||
        loading ||
        sending ||
        markingRead ||
        accessDenied) {
      return;
    }

    if (older && beforeId == null) return;

    final epoch = generation;

    final first = !loaded;

    final nearBottom = !scroll.hasClients || scroll.position.extentAfter < 80;

    setState(() {
      loading = true;
    });

    try {
      await verifyChatSession();
      if (!mounted || epoch != generation) return;
      final data = await messagesService.getMessages(
        widget.rideId,
        widget.bookingId,
        beforeId: older ? beforeId : null,
      );

      await verifyChatSession();
      if (!mounted || epoch != generation) return;

      setState(() {
        mergeMessages(data['items'] as List);

        if (older || first) {
          beforeId = data['hasMore'] == true && data['nextBeforeId'] is int
              ? data['nextBeforeId'] as int
              : null;
        }

        canSend = data['canSend'] == true;

        loaded = true;

        error = null;

        clearIfCommitted();
      });

      if (!older && (first || nearBottom)) {
        scrollToBottom();
      }
    } on SessionChangedException {
      if (mounted && epoch == generation) setState(denyAccess);
    } on ConversationAccessException {
      if (mounted && epoch == generation) {
        setState(denyAccess);
      }
    } catch (_) {
      if (mounted && epoch == generation) {
        setState(() {
          canSend = false;

          error = 'Connection interrupted. Reconnecting automatically…';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });

        if (foreground && epoch != generation) {
          loadMessages();
        } else {
          flushRefresh();
        }

        // Messages render hone ke baad read receipt check karo
        scheduleReadReceipt();
      }
    }
  }

  // Latest message par scroll karna.
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
      }
    });
  }

  // =====================================
  // SEND MESSAGE
  // =====================================

  Future<void> send() async {
    if (!foreground ||
        sending ||
        loading ||
        markingRead ||
        accessDenied ||
        (!canSend && pendingId == null)) {
      return;
    }

    final text = pendingText ?? input.text.trim();

    if (text.isEmpty || text.length > 500) return;

    final epoch = generation;

    // Timeout par text aur UUID change nahi karna.
    try {
      pendingId ??= messagesService.newMessageId();
    } catch (_) {
      setState(() {
        error = 'Unable to create message identifier.';
      });

      return;
    }

    pendingText = text;

    setState(() {
      sending = true;

      error = null;
    });

    try {
      await verifyChatSession();
      if (!mounted || epoch != generation) return;
      final result = await messagesService.sendMessage(
        widget.rideId,
        widget.bookingId,
        pendingId!,
        text,
      );

      await verifyChatSession();
      if (!mounted) return;

      if (epoch == generation) {
        setState(() {
          mergeMessages([result]);

          pendingId = null;

          pendingText = null;

          input.clear();
        });

        scrollToBottom();
      } else {
        // Resume par GET se committed message verify hoga.
        pendingId = null;

        pendingText = null;

        input.clear();
      }
    } on SessionChangedException {
      if (mounted) {
        setState(denyAccess);
      }
    } on ConversationAccessException {
      if (mounted && epoch == generation) {
        setState(denyAccess);
      }
    } catch (_) {
      if (mounted && epoch == generation) {
        setState(() {
          error = 'Delivery not confirmed. Retry to send the same message.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          sending = false;
        });

        if (foreground && !accessDenied) {
          await loadMessages();
        }
      }
    }
  }

  // =====================================
  // FORMAT TIME
  // =====================================

  String timeLabel(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();

    if (date == null) return '';

    return '${date.day}/${date.month} · '
        '${TimeOfDay.fromDateTime(date).format(context)}';
  }

  // =====================================
  // MESSAGE BUBBLE
  // =====================================

  Widget bubble(Map<String, dynamic> message) {
    final mine = message['isMine'] == true;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .78,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: mine ? accent : Colors.white,
            border: Border.all(color: mine ? accent : border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message['messageText']?.toString() ?? '',
                style: TextStyle(
                  color: mine ? Colors.white : ink,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 6),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      timeLabel(message['sentAt']),
                      style: TextStyle(
                        fontSize: 11,
                        color: mine ? Colors.white : muted,
                      ),
                    ),
                  ),

                  // Sirf apne sent messages par status show karo
                  if (mine) ...[
                    const SizedBox(width: 6),

                    Icon(
                      message['readAt'] != null ? Icons.done_all : Icons.done,

                      color: Colors.white,
                      size: 15,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // QUICK REPLY
  // =====================================

  Widget quickReply(String text) {
    return Expanded(
      child: OutlinedButton(
        onPressed: canSend && !sending && pendingId == null
            ? () {
                input.text = text;
              }
            : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: border),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  // =====================================
  // MESSAGE INPUT AREA
  // =====================================

  Widget composer() {
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!canSend && pendingId == null)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Messaging is currently unavailable.',
                  style: TextStyle(color: muted),
                ),
              ),

            if (canSend && pendingId == null)
              Row(
                children: [
                  quickReply("I'm here"),

                  const SizedBox(width: 8),

                  quickReply('Running late'),
                ],
              ),

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    enabled: canSend && !sending && pendingId == null,
                    maxLength: 500,
                    maxLines: 3,
                    minLines: 1,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'Write a message...',
                      filled: true,
                      fillColor: page,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: border),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                ElevatedButton(
                  onPressed:
                      !sending &&
                          !loading &&
                          !accessDenied &&
                          (canSend || pendingId != null)
                      ? send
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(60, 48),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    sending
                        ? '...'
                        : pendingId != null
                        ? 'Retry'
                        : 'Send',
                  ),
                ),
              ],
            ),

            if (pendingId != null)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Unconfirmed message: retry keeps the same '
                  'message ID. Do not resend it as a new message.',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // MAIN SCREEN
  // =====================================

  @override
  Widget build(BuildContext context) {
    final name = widget.participantName.trim().isEmpty
        ? widget.participantRole
        : widget.participantName.trim();

    return PopScope(
      canPop: !sending,
      child: Scaffold(
        backgroundColor: page,

        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: ink,
          elevation: 0,

          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFFCEDE3),
                foregroundColor: accent,
                child: Text(
                  name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      widget.participantRole,
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Manual refresh button ki zaroorat nahi.
          actions: const [],
        ),

        body: Column(
          children: [
            if (error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                color: const Color(0xFFFCEDE3),
                child: Text(error!, style: const TextStyle(color: ink)),
              ),

            if (accessDenied)
              TextButton(
                onPressed: loading || sending
                    ? null
                    : () {
                        setState(() {
                          accessDenied = false;
                        });

                        startPolling();
                      },
                child: const Text('Retry connection'),
              ),

            // Sirf pehli loading par indicator show karo.
            if (loading && !loaded)
              const LinearProgressIndicator(color: accent, minHeight: 2),

            Expanded(
              child: !loaded && loading
                  ? const Center(
                      child: CircularProgressIndicator(color: accent),
                    )
                  : messages.isEmpty
                  ? const Center(
                      child: Text(
                        'No messages to display.',
                        style: TextStyle(color: muted),
                      ),
                    )
                  : ListView(
                      controller: scroll,
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (beforeId != null)
                          Center(
                            child: TextButton(
                              onPressed: loading || sending
                                  ? null
                                  : () => loadMessages(older: true),
                              child: const Text('Load older messages'),
                            ),
                          ),

                        for (final message in messages) bubble(message),
                      ],
                    ),
            ),

            composer(),
          ],
        ),
      ),
    );
  }
}
