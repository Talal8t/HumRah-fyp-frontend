import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_lifecycle_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

import 'regular_groups_screen.dart';

// Completed ride ke passengers ko existing group API se invite karo.
class PostRideInviteSheet extends StatefulWidget {
  final int rideId;
  final String expectedSessionId;
  const PostRideInviteSheet({
    super.key,
    required this.rideId,
    required this.expectedSessionId,
  });

  @override
  State<PostRideInviteSheet> createState() => _PostRideInviteSheetState();
}

class _PostRideInviteSheetState extends State<PostRideInviteSheet>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final groupsApi = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );
  late final lifecycle = RideLifecycleService(protectedApi: protectedApi);

  int? userId;
  int? groupId;
  Map<int, String> riders = {};
  List<Map<String, dynamic>> groups = [];
  List<Map<String, dynamic>> invitations = [];
  final selected = <int>{};
  // Har group aur rider ka result alag rakho.
  final results = <int, Map<int, String>>{};
  final uncertain = <int, Set<int>>{};
  bool loading = false;
  bool busy = false;
  bool foreground = true;
  bool sessionInvalid = false;
  bool createUncertain = false;
  bool ready = false;
  int visibilityVersion = 0;
  String? error;
  String? notice;

  bool get enabled =>
      mounted && foreground && ready && !loading && !busy && !sessionInvalid;
  bool get canSend => enabled && groupId != null && selected.isNotEmpty;
  bool get current =>
      mounted &&
      foreground &&
      !sessionInvalid &&
      ModalRoute.of(context)?.isCurrent == true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    foreground = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addPostFrameCallback((_) => refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    visibilityVersion++;
    setState(() {
      foreground = state == AppLifecycleState.resumed;
      ready = false;
    });
    if (foreground && !busy && !loading) refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  int? id(dynamic value) =>
      value is int && value > 0 && value <= 2147483647 ? value : null;
  String name(dynamic value, String fallback) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;

  Future<void> verifySession() async {
    if (!mounted || sessionInvalid) throw SessionChangedException();
    await groupsApi.verifySession();
    if (!mounted) throw SessionChangedException();
  }

  bool authLost(Object e) =>
      e is SessionChangedException ||
      (e is ApiResponseException && e.statusCode == 401);

  void clearSession() {
    if (!mounted) return;
    setState(() {
      sessionInvalid = true;
      ready = false;
      riders.clear();
      groups.clear();
      invitations.clear();
      selected.clear();
      results.clear();
      uncertain.clear();
      userId = null;
      groupId = null;
      notice = null;
      error = 'Session changed. Reopen your journey.';
    });
  }

  // Fresh lifecycle read: driver aur completed status verify karo.
  Future<Map<int, String>> loadRiders(int owner) async {
    await verifySession();
    final ride = await lifecycle.getRideState(widget.rideId);
    await verifySession();
    if (ride['rideShareId'] != widget.rideId ||
        ride['driverUserId'] != owner ||
        ride['rideStatus'] != 'Completed' ||
        ride['passengers'] is! List) {
      throw StateError('Completed journey is unavailable.');
    }
    final eligible = <int, String>{};
    for (final row in ride['passengers'] as List) {
      if (row is! Map || row['bookingStatus'] != 'Completed') continue;
      final riderId = id(row['riderUserId']);
      if (riderId == null || riderId == owner || id(row['bookingId']) == null) {
        throw StateError('Invalid completed passenger record.');
      }
      eligible[riderId] = name(row['riderName'], 'Passenger #$riderId');
    }
    return eligible;
  }

  bool ownedGroup(Map<String, dynamic> row, int owner) =>
      id(row['groupId']) != null &&
      row['creatorUserId'] == owner &&
      row['isActive'] == true &&
      row['canManage'] == true &&
      row['memberUserIds'] is List &&
      (row['memberUserIds'] as List).every((value) => id(value) != null) &&
      (row['memberUserIds'] as List).contains(owner);

  Map<String, dynamic>? get chosenGroup {
    for (final group in groups) {
      if (group['groupId'] == groupId) return group;
    }
    return null;
  }

  String? blockedReason(int riderId) {
    final members = chosenGroup?['memberUserIds'];
    if (members is List && members.contains(riderId)) return 'Already a member';
    if (invitations.any(
      (row) =>
          row['groupId'] == groupId &&
          row['senderUserId'] == userId &&
          row['receiverUserId'] == riderId &&
          row['status'] == 'Pending',
    )) {
      return 'Invitation pending';
    }
    if (uncertain[groupId]?.contains(riderId) == true) {
      return 'Send not confirmed — check invitations';
    }
    if (results[groupId]?[riderId] == 'Invitation sent') {
      return 'Invitation sent';
    }
    return null;
  }

  void removeBlockedSelection() {
    selected.removeWhere(
      (riderId) =>
          !riders.containsKey(riderId) || blockedReason(riderId) != null,
    );
  }

  // GET se actual state reconcile karo; koi POST automatic retry nahi hoti.
  Future<void> refresh({int? chooseId}) async {
    if (!mounted || !foreground || loading || busy || sessionInvalid) return;
    final version = visibilityVersion;
    setState(() {
      loading = true;
      ready = false;
      error = null;
    });
    try {
      await verifySession();
      final data = await session.getSessionData();
      await verifySession();
      final owner = id(data?['userId']);
      if (owner == null) throw SessionChangedException();
      final people = await loadRiders(owner);
      final all = await groupsApi.getMyGroups();
      final invites = await groupsApi.getInvitations();
      await verifySession();
      if (!current || version != visibilityVersion) return;
      final available = all.where((g) => ownedGroup(g, owner)).toList();
      setState(() {
        userId = owner;
        riders = people;
        groups = available;
        invitations = invites;
        final wanted = chooseId ?? groupId;
        groupId = groups.any((g) => g['groupId'] == wanted) ? wanted : null;
        removeBlockedSelection();
        ready = true;
      });
    } catch (e) {
      if (authLost(e)) {
        clearSession();
      } else if (mounted)
        setState(() {
          ready = false;
          error = 'Unable to verify ride, groups or invitations. Refresh to continue.';
        });
    } finally {
      if (mounted) setState(() => loading = false);
      if (current && version != visibilityVersion && !busy) await refresh();
    }
  }

  Future<void> createGroup() async {
    if (!enabled || createUncertain) return;
    setState(() {
      busy = true;
      error = null;
      notice = null;
    });
    final version = visibilityVersion;
    int? createdId;
    bool attempted = false;
    try {
      await verifySession();
      if (!current) return;
      // Regular Groups ka existing form reuse karo; selection preserve rahegi.
      final draft = await showModalBottomSheet<Map<String, String>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cream,
        builder: (_) => const CreateRegularGroupSheet(),
      );
      if (draft == null || !current || version != visibilityVersion) return;
      await verifySession();
      if (!current || version != visibilityVersion) return;
      attempted = true;
      final group = await groupsApi.createGroup(
        groupName: draft['groupName']!,
        description: draft['description'],
      );
      await verifySession();
      if (!mounted) return;
      if (!ownedGroup(group, userId!)) {
        throw const FormatException('Invalid group creation response.');
      }
      createdId = id(group['groupId']);
      setState(
        () => notice = 'Group created. Select riders and send invitations.',
      );
    } catch (e) {
      if (authLost(e)) {
        clearSession();
      } else if (mounted)
        setState(() {
          // Unknown outcome: duplicate group create karne se bacho.
          createUncertain = attempted;
          notice = attempted
              ? 'Creation not confirmed. Check the refreshed groups before proceeding.'
              : 'Unable to open group creation.';
        });
    } finally {
      if (mounted) setState(() => busy = false);
      if (mounted && foreground && !sessionInvalid && (attempted || !ready)) {
        await refresh(chooseId: createdId);
      }
    }
  }

  Future<void> sendInvitations() async {
    if (!canSend) return;
    final target = groupId!;
    final owner = userId!;
    final requested = selected.toList();
    final version = visibilityVersion;
    setState(() {
      busy = true;
      notice = null;
      error = null;
    });
    try {
      // Submit se pehle lifecycle, group ownership aur pending invites dobara lo.
      final people = await loadRiders(owner);
      final group = await groupsApi.getGroup(target);
      final freshInvites = await groupsApi.getInvitations();
      await verifySession();
      if (!current || version != visibilityVersion) return;
      if (group['groupId'] != target || !ownedGroup(group, owner)) {
        throw StateError('Group access changed.');
      }
      setState(() {
        riders = people;
        groups = groups.map((g) => g['groupId'] == target ? group : g).toList();
        invitations = freshInvites;
        removeBlockedSelection();
      });
      int sent = 0;
      int skipped = 0;
      int failed = 0;
      for (final riderId in requested) {
        await verifySession();
        if (!current || version != visibilityVersion) break;
        if (!riders.containsKey(riderId) || blockedReason(riderId) != null) {
          skipped++;
          continue;
        }
        try {
          final result = await groupsApi.inviteUser(
            groupId: target,
            receiverUserId: riderId,
          );
          await verifySession();
          if (id(result['invitationId']) == null ||
              result['groupId'] != target ||
              result['senderUserId'] != owner ||
              result['receiverUserId'] != riderId ||
              result['status'] != 'Pending') {
            throw const FormatException('Invitation result not confirmed.');
          }
          if (!mounted) return;
          sent++;
          setState(() {
            (results[target] ??= {})[riderId] = 'Invitation sent';
            selected.remove(riderId);
          });
        } catch (e) {
          if (authLost(e)) rethrow;
          if (!mounted) return;
          failed++;
          // Sirf definitive client rejection ko failure kaho; unknown write replay nahi.
          final known =
              e is ApiResponseException &&
              [400, 403, 404, 409, 422].contains(e.statusCode);
          setState(() {
            (results[target] ??= {})[riderId] = known
                ? 'Not sent — refresh and check'
                : 'Send not confirmed';
            if (!known) (uncertain[target] ??= {}).add(riderId);
            selected.remove(riderId);
          });
          // Permission change par baqi requests bhi stop karo.
          if (e is ApiResponseException && e.accessDenied) break;
          if (!known) break;
        }
      }
      if (mounted) {
        setState(() {
          final remaining = requested.length - sent - skipped - failed;
          notice =
              '$sent sent, $skipped skipped, $failed not confirmed or rejected.'
              '${remaining > 0 ? ' $remaining not attempted.' : ''}';
        });
      }
    } catch (e) {
      if (authLost(e)) {
        clearSession();
      } else if (mounted)
        setState(() {
          notice = 'Unable to verify or finish invitations. Refresh before retrying.';
        });
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          ready = false;
        });
      }
      if (mounted && foreground && !sessionInvalid) await refresh();
    }
  }

  Widget participant(int riderId, String fullName) {
    final reason = blockedReason(riderId);
    final status = reason ?? results[groupId]?[riderId] ?? 'Completed Ride';
    final initials = fullName
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => String.fromCharCode(s.runes.first).toUpperCase())
        .join();
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: CheckboxListTile(
        secondary: CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.cream,
          child: Text(initials, style: const TextStyle(color: AppColors.grey)),
        ),
        title: Text(fullName),
        subtitle: Text(status),
        activeColor: AppColors.orange,
        value: selected.contains(riderId),
        onChanged: !enabled || reason != null
            ? null
            : (value) => setState(() {
                if (value == true) {
                  selected.add(riderId);
                } else {
                  selected.remove(riderId);
                }
              }),
      ),
    );
  }

  Widget groupOption(Map<String, dynamic> group) {
    final value = id(group['groupId'])!;
    final checked = groupId == value;
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: checked ? AppColors.orange : AppColors.border),
      ),
      child: ListTile(
        leading: const Icon(Icons.groups_outlined, color: AppColors.grey),
        title: Text(name(group['groupName'], 'Group #$value')),
        subtitle: Text('${(group['memberUserIds'] as List).length} members'),
        trailing: Icon(
          checked ? Icons.radio_button_checked : Icons.radio_button_off,
          color: AppColors.orange,
        ),
        onTap: enabled
            ? () => setState(() {
                groupId = value;
                removeBlockedSelection();
              })
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !busy,
      child: FractionallySizedBox(
        heightFactor: 0.9,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Invite Riders',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: busy ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Text(
                  'Keep commuting together.',
                  style: TextStyle(color: AppColors.grey),
                ),
                const SizedBox(height: 12),
                if (loading || busy)
                  const LinearProgressIndicator(color: AppColors.orange),
                Expanded(
                  child: !foreground
                      ? const SizedBox.shrink()
                      : sessionInvalid
                      ? Center(child: Text(error!))
                      : !ready && !loading && !busy
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                error ?? 'Refresh to verify your journey.',
                                textAlign: TextAlign.center,
                              ),
                              if (notice != null)
                                Text(notice!, textAlign: TextAlign.center),
                              TextButton(
                                onPressed: refresh,
                                child: const Text('Refresh'),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Participants',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${selected.length} Selected',
                                      style: const TextStyle(
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton(
                                      onPressed: enabled
                                          ? () => setState(() {
                                              selected.addAll(
                                                riders.keys.where(
                                                  (i) =>
                                                      blockedReason(i) == null,
                                                ),
                                              );
                                            })
                                          : null,
                                      child: const Text('Select All'),
                                    ),
                                    TextButton(
                                      onPressed: enabled
                                          ? () => setState(selected.clear)
                                          : null,
                                      child: const Text('Clear'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (riders.isEmpty && ready)
                              const Text('No completed passengers to invite.'),
                            for (final entry in riders.entries)
                              participant(entry.key, entry.value),
                            const Divider(height: 28),
                            const Text(
                              'Invite to Group',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            if (groups.isEmpty && ready)
                              const Text('No groups you manage yet.'),
                            for (final group in groups) groupOption(group),
                            TextButton.icon(
                              onPressed:
                                  enabled &&
                                      !createUncertain &&
                                      riders.isNotEmpty
                                  ? createGroup
                                  : null,
                              icon: const Icon(Icons.add),
                              label: const Text('Create New Group'),
                            ),
                            if (createUncertain)
                              const Text(
                                'Check your groups before creating another group.',
                              ),
                            if (notice != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(notice!),
                              ),
                            if (ready)
                              TextButton(
                                onPressed: enabled ? refresh : null,
                                child: const Text(
                                  'Refresh groups and invitations',
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: canSend ? sendInvitations : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      busy
                          ? 'Working...'
                          : 'Send ${selected.length} invitation${selected.length == 1 ? '' : 's'}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
