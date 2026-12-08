import 'package:flutter/material.dart';
import 'package:fyp/models/journey_state.dart';

import 'group_routes_screen.dart';
import 'group_chat_screen.dart';
import 'group_schedules_screen.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

// Driver aur Rider dono isi group details screen ko use karenge.
class GroupDetailsScreen extends StatefulWidget {
  final int groupId;
  final String expectedSessionId;

  const GroupDetailsScreen({
    super.key,
    required this.groupId,
    required this.expectedSessionId,
  });

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final groupService = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );

  Map<String, dynamic>? group;
  List<Map<String, dynamic>> sentInvitations = [];
  String? invitationError;
  bool loading = false;
  bool busy = false;
  bool sessionInvalid = false;
  bool showAllMembers = false;
  String? errorMessage;

  bool get canManage => group?['canManage'] == true;
  bool get disabled => loading || busy || sessionInvalid || group == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadGroup();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      loadGroup();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  int? readId(dynamic value) {
    final id = int.tryParse(value?.toString() ?? '');
    return id != null && id > 0 ? id : null;
  }

  String readText(dynamic value, String fallback) {
    return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
  }

  String readError(Object error) {
    if (error is StateError) return error.message.toString();
    return 'Unable to complete the operation. Please refresh.';
  }

  void invalidateSession() {
    if (!mounted) return;
    setState(() {
      sessionInvalid = true;
      group = null;
      sentInvitations = [];
      invitationError = null;
      errorMessage = 'Session changed. Please reopen this screen.';
    });
  }

  Future<void> verifySession() async {
    if (!mounted || sessionInvalid) throw SessionChangedException();
    await groupService.verifySession();
    if (!mounted) throw SessionChangedException();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Har baar server se latest membership aur permissions hasil karo.
  Future<void> loadGroup() async {
    if (!mounted || loading || busy || sessionInvalid) return;
    setState(() {
      loading = true;
      group = null;
      sentInvitations = [];
      invitationError = null;
      errorMessage = null;
    });
    try {
      await verifySession();
      final result = await groupService.getGroup(widget.groupId);
      await verifySession();
      if (!mounted) return;
      if (readId(result['groupId']) != widget.groupId ||
          result['isActive'] != true ||
          result['canManage'] is! bool ||
          readId(result['creatorUserId']) == null ||
          result['memberUserIds'] is! List) {
        throw StateError('Group information is unavailable.');
      }
      setState(() => group = result);

      // Sirf group creator ki isi group ko bheji hui invitations hasil karo.
      if (result['canManage'] == true) {
        try {
          final data = await session.getSessionData();
          await verifySession();
          final userId = readId(data?['userId']);
          if (userId == null || userId != readId(result['creatorUserId'])) {
            throw StateError('Unable to verify group creator.');
          }
          final invitations = await groupService.getInvitations();
          await verifySession();
          if (!mounted) return;
          setState(() {
            sentInvitations = invitations
                .where(
                  (invite) =>
                      readId(invite['groupId']) == widget.groupId &&
                      readId(invite['senderUserId']) == userId &&
                      readId(invite['invitationId']) != null &&
                      readId(invite['receiverUserId']) != null,
                )
                .toList();
          });
        } on SessionChangedException {
          rethrow;
        } catch (error) {
          await verifySession();
          if (mounted) setState(() => invitationError = readError(error));
        }
      }
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      if (mounted) setState(() => errorMessage = readError(error));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Purane backend mein names na hon to actual IDs fallback hain.
  List<Map<String, dynamic>> get members {
    final ids = group?['memberUserIds'];
    final names = <int, String>{};
    final rows = group?['members'];
    if (rows is List) {
      for (final row in rows) {
        if (row is Map) {
          final id = readId(row['userId']);
          if (id != null) names[id] = readText(row['fullName'], 'User #$id');
        }
      }
    }
    if (ids is! List) return [];
    final creator = readId(group?['creatorUserId']);
    final validIds = ids.map(readId).whereType<int>().toSet().toList();
    validIds.sort((a, b) {
      if (a == b) return 0;
      if (a == creator) return -1;
      if (b == creator) return 1;
      return (names[a] ?? 'User #$a').compareTo(names[b] ?? 'User #$b');
    });
    return validIds
        .map(
          (id) => <String, dynamic>{
            'userId': id,
            'fullName': names[id] ?? 'User #$id',
            'isCreator': id == creator,
          },
        )
        .toList();
  }

  // Edit sheet se naam aur description lo, phir PUT request bhejo.
  Future<void> editGroup() async {
    if (disabled || !canManage) return;
    setState(() => busy = true);
    bool attempted = false;
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final draft = await showModalBottomSheet<Map<String, String>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cream,
        builder: (_) => _EditGroupSheet(
          name: readText(group?['groupName'], ''),
          description: readText(group?['description'], ''),
        ),
      );
      if (draft == null) return;
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      attempted = true;
      await groupService.updateGroup(
        groupId: widget.groupId,
        groupName: draft['name']!,
        description: draft['description'],
      );
      await verifySession();
      showMessage('Group updated.');
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage('${readError(error)} Check the group before retrying.');
    } finally {
      if (mounted) setState(() => busy = false);
      if (attempted && mounted && !sessionInvalid) await loadGroup();
    }
  }

  // Confirmation ke baghair membership ya group state change nahi karni.
  Future<void> confirmAction({
    required String title,
    required String message,
    required String actionLabel,
    required Future<void> Function() action,
    required String successMessage,
    bool closeAfter = false,
  }) async {
    if (disabled) return;
    setState(() => busy = true);
    bool attempted = false;
    bool completed = false;
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(actionLabel),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      attempted = true;
      await action();
      await verifySession();
      completed = true;
      showMessage(successMessage);
      if (closeAfter && mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage('${readError(error)} Check the latest group status.');
    } finally {
      if (mounted) setState(() => busy = false);
      // Failed write ko automatic repeat nahi karna; GET se latest state lo.
      if (attempted &&
          mounted &&
          !sessionInvalid &&
          !(closeAfter && completed)) {
        await loadGroup();
      }
    }
  }

  Future<void> removeMember(int id, String name) async {
    if (disabled || !canManage || id == readId(group?['creatorUserId'])) return;
    await confirmAction(
      title: 'Remove member?',
      message:
          'Remove $name from this group? Existing confirmed bookings will remain.',
      actionLabel: 'Remove',
      action: () => groupService.removeMember(widget.groupId, id),
      successMessage: 'Member removed.',
    );
  }

  Future<void> leaveGroup() async {
    if (disabled || canManage) return;
    await confirmAction(
      title: 'Leave group?',
      message: 'You will lose access to this group. Existing confirmed bookings will remain.',
      actionLabel: 'Leave',
      action: () => groupService.leaveGroup(widget.groupId),
      successMessage: 'Group left.',
      closeAfter: true,
    );
  }

  Future<void> deactivateGroup() async {
    if (disabled || !canManage) return;
    await confirmAction(
      title: 'Deactivate group?',
      message: 'The group will become inactive. Outstanding group rides must be finished or cancelled first.',
      actionLabel: 'Deactivate',
      action: () => groupService.deactivateGroup(widget.groupId),
      successMessage: 'Group deactivated.',
      closeAfter: true,
    );
  }

  // Sirf active pending invitations ko alag section mein show karo.
  List<Map<String, dynamic>> get pendingInvitations =>
      sentInvitations.where((invite) => invite['status'] == 'Pending').toList();

  Future<void> inviteMember() async {
    if (!mounted || disabled || !canManage || invitationError != null) return;
    setState(() => busy = true);
    bool attempted = false;
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final receiverId = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cream,
        builder: (_) => const _InviteMemberSheet(),
      );
      if (receiverId == null) return;
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      // Local checks sirf UX ke liye; backend dobara validation karega.
      if (receiverId == readId(group?['creatorUserId'])) {
        showMessage('You cannot invite yourself.');
        return;
      }
      if (members.any((member) => member['userId'] == receiverId)) {
        showMessage('This user is already a member.');
        return;
      }
      if (pendingInvitations.any(
        (invite) => readId(invite['receiverUserId']) == receiverId,
      )) {
        showMessage('An invitation is already pending. Refresh to check.');
        return;
      }

      // User ID confirm karwao, phir sirf aik POST request send karo.
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Send invitation?'),
          content: Text(
            'Invite User #$receiverId to this group? '
            'Make sure this is the ID your friend shared with you.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Send Invite'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      attempted = true;
      final result = await groupService.inviteUser(
        groupId: widget.groupId,
        receiverUserId: receiverId,
      );
      await verifySession();
      if (!mounted) return;
      if (readId(result['invitationId']) == null ||
          readId(result['groupId']) != widget.groupId ||
          readId(result['receiverUserId']) != receiverId ||
          readId(result['senderUserId']) != readId(group?['creatorUserId']) ||
          result['status'] != 'Pending') {
        throw StateError('Invitation response could not be confirmed.');
      }
      showMessage('Invitation sent.');
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage(
        '${readError(error)} Check the refreshed invitations before retrying.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
      // Timeout mein invitation save ho sakti hai. POST repeat nahi karna.
      if (attempted && mounted && !sessionInvalid) await loadGroup();
    }
  }

  Widget invitationRow(Map<String, dynamic> invite) {
    final receiverId = readId(invite['receiverUserId']);
    final expiry = invite['expiresAt'];
    final subtitle = 'Expires ${JourneyState.displayBackendDateTime(expiry)}';
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.person_outline, color: AppColors.orange),
        title: Text(readText(invite['receiverName'], 'User #$receiverId')),
        subtitle: Text(subtitle),
        trailing: const Text(
          'Pending',
          style: TextStyle(color: AppColors.orange),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );

  Widget memberCard(Map<String, dynamic> member) {
    final id = member['userId'] as int;
    final name = member['fullName'] as String;
    final creator = member['isCreator'] == true;
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => String.fromCharCode(s.runes.first).toUpperCase())
        .join();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: const Color(0xFFFFE8DB),
              child: Text(
                initials,
                style: const TextStyle(color: AppColors.orange, fontSize: 12),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDE0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                creator ? 'Admin' : 'Member',
                style: const TextStyle(fontSize: 11, color: AppColors.black),
              ),
            ),
            if (canManage && !creator)
              IconButton(
                tooltip: 'Remove member',
                onPressed: disabled ? null : () => removeMember(id, name),
                icon: const Icon(
                  Icons.person_remove_outlined,
                  color: Colors.red,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Active members ko group ke shared route templates dikhao.
  Future<void> openGroupRoutes() async {
    if (disabled) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => GroupRoutesScreen(
            groupId: widget.groupId,
            expectedSessionId: widget.expectedSessionId,
          ),
        ),
      );
      await verifySession();
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage(readError(error));
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (!sessionInvalid) await loadGroup();
      }
    }
  }

  // Group ke recurring schedules open karo.
  Future<void> openGroupSchedules() async {
    if (disabled) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => GroupSchedulesScreen(
            groupId: widget.groupId,
            expectedSessionId: widget.expectedSessionId,
          ),
        ),
      );
      await verifySession();
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage(readError(error));
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (!sessionInvalid) await loadGroup();
      }
    }
  }

  // Group chat dono roles aur tamam active members ke liye hai.
  Future<void> openGroupChat() async {
    if (disabled) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => GroupChatScreen(
            groupId: widget.groupId,
            groupName: readText(group?['groupName'], 'Group Chat'),
            expectedSessionId: widget.expectedSessionId,
          ),
        ),
      );
      await verifySession();
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage(readError(error));
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (!sessionInvalid) await loadGroup();
      }
    }
  }

  Widget buildContent() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }
    if (group == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                errorMessage ?? 'Group unavailable.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              if (!sessionInvalid)
                OutlinedButton(
                  onPressed: loadGroup,
                  child: const Text('Retry'),
                ),
            ],
          ),
        ),
      );
    }
    final all = members;
    final shown = showAllMembers ? all : all.take(3).toList();
    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: loadGroup,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFFCEDE3),
                    child: Icon(Icons.groups_outlined, color: AppColors.orange),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          readText(group?['groupName'], 'Group'),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          readText(group?['description'], 'No description'),
                          style: const TextStyle(color: AppColors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${all.length} members · ${canManage ? 'Admin' : 'Member'}',
                          style: const TextStyle(
                            color: AppColors.orange,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (busy) const LinearProgressIndicator(color: AppColors.orange),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 10) / 2;
              Widget tile(String title, IconData icon, VoidCallback? action) =>
                  SizedBox(
                    width: width,
                    child: OutlinedButton(
                      onPressed: action,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 8,
                        ),
                        foregroundColor: AppColors.orange,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon),
                          const SizedBox(height: 8),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.black),
                          ),
                        ],
                      ),
                    ),
                  );
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  tile(
                    'Chat',
                    Icons.chat_bubble_outline,
                    disabled ? null : openGroupChat,
                  ),
                  tile(
                    'Routes',
                    Icons.route_outlined,
                    disabled ? null : openGroupRoutes,
                  ),
                  tile(
                    'Schedules',
                    Icons.calendar_month_outlined,
                    disabled ? null : openGroupSchedules,
                  ),
                  if (canManage)
                    tile(
                      'Invite',
                      Icons.person_add_alt_1_outlined,
                      disabled || invitationError != null ? null : inviteMember,
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          sectionTitle('Members · ${all.length}'),
          for (final member in shown) memberCard(member),
          if (all.length > 3)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: disabled
                    ? null
                    : () => setState(() => showAllMembers = !showAllMembers),
                style: TextButton.styleFrom(foregroundColor: AppColors.orange),
                child: Text(
                  showAllMembers ? 'Show fewer members' : 'View all members',
                ),
              ),
            ),
          const SizedBox(height: 18),
          if (canManage) ...[
            sectionTitle('Pending Invitations'),
            if (invitationError != null) ...[
              Text(invitationError!, style: const TextStyle(color: Colors.red)),
              TextButton(
                onPressed: disabled ? null : loadGroup,
                child: const Text('Refresh invitations'),
              ),
            ] else ...[
              if (pendingInvitations.isEmpty)
                const Text(
                  'No pending invitations.',
                  style: TextStyle(color: AppColors.grey),
                ),
              for (final invite in pendingInvitations) invitationRow(invite),
            ],
            const SizedBox(height: 12),

            ExpansionTile(
              title: const Text('Manage Group'),
              tilePadding: EdgeInsets.zero,
              children: [
                OutlinedButton.icon(
                  onPressed: disabled ? null : editGroup,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Group'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.orange,
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: disabled ? null : deactivateGroup,
                  icon: const Icon(Icons.block),
                  label: const Text('Deactivate Group'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
              ],
            ),
          ] else
            OutlinedButton.icon(
              onPressed: disabled ? null : leaveGroup,
              icon: const Icon(Icons.exit_to_app),
              label: const Text('Leave Group'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                minimumSize: const Size.fromHeight(46),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.cream,
    appBar: AppBar(
      backgroundColor: Colors.white,
      centerTitle: true,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.handshake_outlined, color: AppColors.orange, size: 22),
          SizedBox(width: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Hum',
                  style: TextStyle(color: AppColors.black),
                ),
                TextSpan(
                  text: 'Rah',
                  style: TextStyle(color: AppColors.orange),
                ),
              ],
            ),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh, color: AppColors.orange),
          onPressed: loading || busy || sessionInvalid ? null : loadGroup,
        ),
      ],
    ),
    body: SafeArea(child: buildContent()),
  );
}

// Existing values form mein prefill hongi. Cancel par backend request nahi hogi.
class _EditGroupSheet extends StatefulWidget {
  final String name;
  final String description;
  const _EditGroupSheet({required this.name, required this.description});

  @override
  State<_EditGroupSheet> createState() => _EditGroupSheetState();
}

class _EditGroupSheetState extends State<_EditGroupSheet> {
  final formKey = GlobalKey<FormState>();
  late final nameController = TextEditingController(text: widget.name);
  late final descriptionController = TextEditingController(
    text: widget.description,
  );

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Regular Group',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Group Name',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a group name.'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: descriptionController,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (formKey.currentState?.validate() != true) return;
                    Navigator.pop(context, <String, String>{
                      'name': nameController.text.trim(),
                      'description': descriptionController.text.trim(),
                    });
                  },
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// Simple form: friend ki User ID hasil karo. Phone contacts read nahi karne.
class _InviteMemberSheet extends StatefulWidget {
  const _InviteMemberSheet();

  @override
  State<_InviteMemberSheet> createState() => _InviteMemberSheetState();
}

class _InviteMemberSheetState extends State<_InviteMemberSheet> {
  final formKey = GlobalKey<FormState>();
  final idController = TextEditingController();

  @override
  void dispose() {
    idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Invite Members',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Ask your friend for the User ID shown on their '
                'Regular Groups screen.',
                style: TextStyle(color: AppColors.grey),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: idController,
                keyboardType: TextInputType.number,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Friend’s User ID',
                  hintText: 'Enter User ID',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  final id = int.tryParse(text);
                  // SQL Server int ki positive range validate karo.
                  if (!RegExp(r'^[0-9]+$').hasMatch(text) ||
                      id == null ||
                      id <= 0 ||
                      id > 2147483647) {
                    return 'Enter a valid User ID.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (formKey.currentState?.validate() != true) return;
                    Navigator.pop(context, int.parse(idController.text.trim()));
                  },
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
