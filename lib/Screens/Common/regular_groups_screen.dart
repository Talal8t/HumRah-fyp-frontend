import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/group_details_screen.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

// Driver aur Rider dono ke liye aik common screen.
class RegularGroupsScreen extends StatefulWidget {
  final String expectedSessionId;

  const RegularGroupsScreen({super.key, required this.expectedSessionId});

  @override
  State<RegularGroupsScreen> createState() => _RegularGroupsScreenState();
}

class _RegularGroupsScreenState extends State<RegularGroupsScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final groupService = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );

  int? myUserId;
  List<Map<String, dynamic>> groups = [];
  List<Map<String, dynamic>> invitations = [];
  bool loading = false;
  bool busy = false;
  bool sessionInvalid = false;
  String? errorMessage;

  bool get actionsDisabled => loading || busy || sessionInvalid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadGroups();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App resume ho to latest server data hasil karo.
    if (state == AppLifecycleState.resumed &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      loadGroups();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  // Account change ho to purane account ka data hata do.
  void invalidateSession() {
    if (!mounted) return;
    setState(() {
      sessionInvalid = true;
      myUserId = null;
      groups = [];
      invitations = [];
      errorMessage = 'Session changed. Please reopen this screen.';
    });
  }

  Future<void> verifySession() async {
    if (!mounted || sessionInvalid) throw SessionChangedException();
    await groupService.verifySession();
    if (!mounted) throw SessionChangedException();
  }

  // StateError mein backend ki readable validation message hoti hai.
  String readError(Object error) {
    if (error is StateError) return error.message.toString();
    return 'Unable to complete operation. Refresh and try again.';
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  int? readId(dynamic value) {
    final id = int.tryParse(value?.toString() ?? '');
    return id != null && id > 0 ? id : null;
  }

  String readText(dynamic value, String fallback) {
    return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
  }

  // GET /api/groups aur GET /api/groups/invitations.
  Future<void> loadGroups() async {
    if (!mounted || actionsDisabled) return;
    setState(() {
      loading = true;
      myUserId = null;
      errorMessage = null;
      groups = [];
      invitations = [];
    });
    try {
      await verifySession();
      final data = await session.getSessionData();
      await verifySession();
      final userId = readId(data?['userId']);
      if (userId == null) throw StateError('Please log in again.');
      final myGroups = await groupService.getMyGroups();
      final allInvitations = await groupService.getInvitations();
      await verifySession();
      if (!mounted) return;

      // Sirf current user ki received pending invitations show karo.
      final received = allInvitations.where((invite) {
        return readId(invite['receiverUserId']) == userId &&
            readId(invite['invitationId']) != null &&
            invite['status'] == 'Pending';
      }).toList();
      setState(() {
        myUserId = userId;
        groups = myGroups
            .where(
              (group) =>
                  group['isActive'] == true && readId(group['groupId']) != null,
            )
            .toList();
        invitations = received;
      });
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      if (mounted) setState(() => errorMessage = readError(error));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Join ya Decline par backend ko request bhejo, phir list refresh karo.
  Future<void> respondToInvitation(int id, bool accept) async {
    if (!mounted || actionsDisabled) return;
    setState(() => busy = true);
    bool attempted = false;
    try {
      await verifySession();
      attempted = true;
      if (accept) {
        await groupService.acceptInvitation(id);
      } else {
        await groupService.rejectInvitation(id);
      }
      await verifySession();
      showMessage(accept ? 'Group joined.' : 'Invitation declined.');
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage(
        '${readError(error)} Check the refreshed list before retrying.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
    // Write fail hone par bhi GET se actual state check karo. POST repeat nahi karna.
    if (attempted && mounted && !sessionInvalid) await loadGroups();
  }

  // Create sheet sirf woh fields leti hai jo backend DTO accept karta hai.
  Future<void> openCreateGroup() async {
    if (!mounted || actionsDisabled) return;
    setState(() => busy = true);
    bool attempted = false;
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final draft = await showModalBottomSheet<Map<String, String>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cream,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => const CreateRegularGroupSheet(),
      );
      if (draft == null) return;
      await verifySession();
      attempted = true;
      await groupService.createGroup(
        groupName: draft['groupName']!,
        description: draft['description'],
      );
      await verifySession();
      showMessage('Group created.');
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage(
        '${readError(error)} Check the refreshed list before retrying.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
      if (attempted && mounted && !sessionInvalid) await loadGroups();
    }
  }

  // Full details screen open karo; wapas aane par latest list load hogi.
  Future<void> openGroup(int id) async {
    if (!mounted || actionsDisabled) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => GroupDetailsScreen(
            groupId: id,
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
      if (mounted) setState(() => busy = false);
      if (mounted && !sessionInvalid) await loadGroups();
    }
  }

  Widget groupIcon() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8DB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.groups_outlined,
        color: AppColors.orange,
        size: 22,
      ),
    );
  }

  Widget card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }

  Widget invitationCard(Map<String, dynamic> invite) {
    final id = readId(invite['invitationId'])!;
    final groupName = readText(
      invite['groupName'],
      'Group #${invite['groupId']}',
    );
    final sender = readText(
      invite['senderName'],
      'User #${invite['senderUserId']}',
    );
    return card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              groupIcon(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      groupName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Invited by $sender',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Pending invitation',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: actionsDisabled
                      ? null
                      : () => respondToInvitation(id, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.black,
                  ),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: actionsDisabled
                      ? null
                      : () => respondToInvitation(id, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Join Group'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget groupCard(Map<String, dynamic> group) {
    final id = readId(group['groupId'])!;
    final members = group['memberUserIds'];
    final count = members is List ? members.length : null;
    return card(
      child: InkWell(
        onTap: actionsDisabled ? null : () => openGroup(id),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                groupIcon(),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        readText(group['groupName'], 'Group #$id'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        readText(group['description'], 'No description'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.grey),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    count == null
                        ? 'Members unavailable'
                        : '$count ${count == 1 ? 'member' : 'members'}',
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ),
                Text(
                  group['canManage'] == true ? 'Admin' : 'Member',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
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

  Widget buildContent() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (!sessionInvalid)
                OutlinedButton(
                  onPressed: loadGroups,
                  child: const Text('Retry'),
                ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: loadGroups,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Regular Groups',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Manage your regular commuting groups.',
            style: TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 18),
          if (busy) const LinearProgressIndicator(color: AppColors.orange),
          // Friend ko invite karne ke liye apni ID manually share karo.
          if (myUserId != null)
            card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My User ID',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    '$myUserId',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.orange,
                    ),
                  ),
                  const Text(
                    'Share this ID with friends you want to commute with.',
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),
          sectionTitle('Invitations · ${invitations.length}'),
          if (invitations.isEmpty)
            card(
              child: const Text(
                'No pending invitations.',
                style: TextStyle(color: AppColors.grey),
              ),
            ),
          for (final invite in invitations) invitationCard(invite),
          const SizedBox(height: 8),
          sectionTitle('Your Groups · ${groups.length}'),
          if (groups.isEmpty)
            card(
              child: const Text(
                'You have not joined any groups yet.',
                style: TextStyle(color: AppColors.grey),
              ),
            ),
          for (final group in groups) groupCard(group),
          OutlinedButton.icon(
            onPressed: actionsDisabled ? null : openCreateGroup,
            icon: const Icon(Icons.add),
            label: const Text('Create Group'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              foregroundColor: AppColors.orange,
              side: const BorderSide(color: AppColors.orange),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            onPressed: actionsDisabled ? null : loadGroups,
          ),
        ],
      ),
      body: SafeArea(child: buildContent()),
    );
  }
}

// Form ka apna state aur controllers hain; close hone par dispose karo.
class CreateRegularGroupSheet extends StatefulWidget {
  const CreateRegularGroupSheet({super.key});

  @override
  State<CreateRegularGroupSheet> createState() =>
      _CreateRegularGroupSheetState();
}

class _CreateRegularGroupSheetState extends State<CreateRegularGroupSheet> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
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
                  'Create Regular Group',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Create a group for your regular commute.',
                  style: TextStyle(color: AppColors.grey),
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
                        'groupName': nameController.text.trim(),
                        'description': descriptionController.text.trim(),
                      });
                    },
                    child: const Text('Create Group'),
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
