import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fyp/models/journey_state.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_messaging_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/shared_realtime_service.dart';
import 'package:fyp/theme/app_colors.dart';

// Driver aur rider dono ke regular groups ka common chat screen.
class GroupChatScreen extends StatefulWidget {
  final int groupId;
  final String groupName;
  final String expectedSessionId;

  const GroupChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.expectedSessionId,
  });

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final service = GroupMessagingService(
    protectedApi: ProtectedApiService(api: api, session: session),
    expectedSessionId: widget.expectedSessionId,
  );
  final input = TextEditingController();
  final scroll = ScrollController();
  final messages = <Map<String, dynamic>>[];
  Timer? timer;
  Timer? eventTimer;
  VoidCallback? unsubscribe;
  bool foreground = true;
  bool loading = false;
  bool sending = false;
  bool loaded = false;
  bool denied = false;
  bool canSend = false;
  bool queued = false;
  int generation = 0;
  int? beforeId;
  int? afterId;
  String? error;
  String? pendingId;
  String? pendingText;
  bool conflict = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    foreground = state == null || state == AppLifecycleState.resumed;
    if (foreground) startUpdates();
  }

  // Aik hi shared SignalR connection; REST polling fallback bhi rakho.
  void startUpdates() {
    if (denied) return;
    unsubscribe ??= SharedRealtimeService.instance.subscribe(
      (_) => scheduleRefresh(),
      resources: {'GroupMessages', 'Groups'},
    );
    timer?.cancel();
    timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => scheduleRefresh(),
    );
    scheduleRefresh();
  }

  void stopUpdates() {
    timer?.cancel();
    eventTimer?.cancel();
    unsubscribe?.call();
    unsubscribe = null;
    queued = false;
  }

  void scheduleRefresh() {
    if (!mounted || !foreground || denied) return;
    queued = true;
    if (eventTimer?.isActive == true) return;
    eventTimer = Timer(const Duration(milliseconds: 300), flushRefresh);
  }

  void flushRefresh() {
    if (!mounted || !foreground || denied || !queued || loading || sending) {
      return;
    }
    queued = false;
    loadMessages();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (!mounted || active == foreground) return;
    generation++;
    setState(() {
      foreground = active;
      canSend = false;
      loaded = false;
      messages.clear();
      beforeId = null;
      afterId = null;
    });
    if (active) {
      startUpdates();
    } else {
      stopUpdates();
    }
  }

  @override
  void dispose() {
    stopUpdates();
    WidgetsBinding.instance.removeObserver(this);
    input.dispose();
    scroll.dispose();
    api.close();
    super.dispose();
  }

  bool current(int epoch) =>
      mounted && foreground && !denied && epoch == generation;

  // Access khatam hone par private chat aur draft hata do.
  void denyAccess() {
    if (!mounted) return;
    generation++;
    stopUpdates();
    setState(() {
      denied = true;
      loaded = false;
      canSend = false;
      messages.clear();
      beforeId = null;
      afterId = null;
      pendingId = null;
      pendingText = null;
      input.clear();
      error = 'Group chat unavailable. Check your membership or session.';
    });
  }

  // Server message ID se duplicate bubble prevent karo.
  void merge(List<Map<String, dynamic>> rows) {
    final byId = <int, Map<String, dynamic>>{};
    for (final row in [...messages, ...rows]) {
      byId[row['groupMessageId'] as int] = row;
    }
    messages
      ..clear()
      ..addAll(byId.values);
    messages.sort(
      (a, b) =>
          (a['groupMessageId'] as int).compareTo(b['groupMessageId'] as int),
    );
    if (pendingId != null &&
        messages.any(
          (m) =>
              m['isMine'] == true &&
              m['clientMessageId'].toString().toLowerCase() ==
                  pendingId!.toLowerCase() &&
              m['messageText'] == pendingText,
        )) {
      pendingId = null;
      pendingText = null;
      conflict = false;
      input.clear();
    }
  }

  // Latest page se start karo; naye messages cursor se sequentially lo.
  Future<void> loadMessages({bool older = false}) async {
    if (!mounted || !foreground || denied || loading || sending) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (older && beforeId == null) return;
    final epoch = generation;
    final initial = !loaded || afterId == null;
    final nearBottom = !scroll.hasClients || scroll.position.extentAfter < 80;
    final oldExtent = scroll.hasClients ? scroll.position.maxScrollExtent : 0.0;
    final oldOffset = scroll.hasClients ? scroll.offset : 0.0;
    setState(() => loading = true);
    try {
      final data = await service.getMessages(
        widget.groupId,
        beforeId: older ? beforeId : null,
        afterId: !older && !initial ? afterId : null,
      );
      await service.verifySession();
      if (!current(epoch)) return;
      final rows = List<Map<String, dynamic>>.from(data['items'] as List);
      setState(() {
        merge(rows);
        if (older || initial) beforeId = data['nextBeforeId'] as int?;
        if (!older) afterId = data['nextAfterId'] as int?;
        loaded = true;
        canSend = true;
        error = conflict
            ? 'Message ID conflict. Reopen chat after checking history.'
            : null;
      });
      // Newer pages mein gap na chhoro; next batch bhi retrieve karo.
      if (!older && !initial && data['hasMore'] == true) queued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!current(epoch) || !scroll.hasClients) return;
        if (older) {
          final target =
              oldOffset + scroll.position.maxScrollExtent - oldExtent;
          scroll.jumpTo(
            target.clamp(0.0, scroll.position.maxScrollExtent).toDouble(),
          );
        } else if (initial || nearBottom) {
          scroll.jumpTo(scroll.position.maxScrollExtent);
        }
      });
    } on SessionChangedException {
      denyAccess();
    } on ApiResponseException catch (e) {
      if (e.accessDenied) {
        denyAccess();
      } else if (current(epoch)) {
        setState(() {
          canSend = false;
          error = e.message.toString();
        });
      }
    } catch (_) {
      if (current(epoch)) {
        setState(() {
          canSend = false;
          error = 'Connection interrupted. Checking again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
        flushRefresh();
      }
    }
  }

  // Timeout par naya UUID mat banao; user explicitly Retry karega.
  Future<void> send() async {
    if (!foreground || denied || loading || sending || !canSend || conflict) {
      return;
    }
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final text = pendingText ?? input.text.trim();
    if (text.isEmpty || text.length > 500) return;
    final epoch = generation;
    try {
      pendingId ??= service.newMessageId();
    } catch (_) {
      setState(() => error = 'Unable to generate message ID.');
      return;
    }
    pendingText = text;
    setState(() {
      sending = true;
      error = null;
    });
    try {
      final row = await service.sendMessage(widget.groupId, pendingId!, text);
      await service.verifySession();
      if (current(epoch)) {
        setState(() => merge([row]));
      }
      // POST ka ID cursor mein mat rakho: beech ke incoming messages miss ho sakte hain.
    } on SessionChangedException {
      denyAccess();
    } on ApiResponseException catch (e) {
      if (e.accessDenied) {
        denyAccess();
      } else if (current(epoch)) {
        setState(() {
          conflict = e.statusCode == 409;
          error = conflict
              ? 'Message conflict. Refresh and check history.'
              : 'Delivery not confirmed. Retry the same message.';
        });
      }
    } catch (_) {
      if (current(epoch)) {
        setState(
          () => error = 'Delivery not confirmed. Retry the same message.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => sending = false);
        scheduleRefresh();
      }
    }
  }

  Widget bubble(Map<String, dynamic> row) {
    final mine = row['isMine'] == true;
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
            color: mine ? AppColors.orange : Colors.white,
            border: Border.all(
              color: mine ? AppColors.orange : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine)
                Text(
                  row['senderName'] as String,
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              Text(
                row['messageText'] as String,
                style: TextStyle(
                  color: mine ? Colors.white : AppColors.black,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                JourneyState.displayBackendDateTime(row['sentAt']),
                style: TextStyle(
                  color: mine ? Colors.white : AppColors.grey,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget composer() => SafeArea(
    top: false,
    child: Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pendingId != null)
            const Text(
              'Unconfirmed message. Retry keeps the same message ID.',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input,
                  enabled:
                      foreground &&
                      canSend &&
                      !denied &&
                      !sending &&
                      pendingId == null,
                  maxLength: 500,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write a message...',
                    counterText: '',
                    filled: true,
                    fillColor: const Color(0xFFF6F4F0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed:
                    foreground &&
                        canSend &&
                        !denied &&
                        !loading &&
                        !sending &&
                        !conflict
                    ? send
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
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
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !sending,
    child: Scaffold(
      backgroundColor: const Color(0xFFF6F4F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFFCEDE3),
              child: Icon(Icons.groups_outlined, color: AppColors.orange),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    denied || !loaded ? 'Group Chat' : widget.groupName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Regular Group',
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (error != null)
            Padding(padding: const EdgeInsets.all(12), child: Text(error!)),
          if (loading && !loaded)
            const LinearProgressIndicator(color: AppColors.orange),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Text(
                      denied
                          ? 'Chat unavailable.'
                          : loaded
                          ? 'No messages yet.'
                          : 'Checking group chat...',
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
                      for (final row in messages) bubble(row),
                    ],
                  ),
          ),
          if (!denied && foreground) composer(),
        ],
      ),
    ),
  );
}
