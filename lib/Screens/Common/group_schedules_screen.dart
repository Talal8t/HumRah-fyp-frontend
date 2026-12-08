import 'package:flutter/material.dart';
import 'package:fyp/models/journey_state.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

import 'group_schedule_form.dart';
import 'group_occurrences_screen.dart';

class GroupSchedulesScreen extends StatefulWidget {
  final int groupId;
  final String expectedSessionId;
  const GroupSchedulesScreen({
    super.key,
    required this.groupId,
    required this.expectedSessionId,
  });

  @override
  State<GroupSchedulesScreen> createState() => _GroupSchedulesScreenState();
}

class _GroupSchedulesScreenState extends State<GroupSchedulesScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final groupService = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );
  List<Map<String, dynamic>> schedules = [];
  List<Map<String, dynamic>> routes = [];
  bool canManage = false;
  bool loading = false;
  bool busy = false;
  bool sessionInvalid = false;
  String? errorMessage;
  bool get disabled =>
      loading || busy || sessionInvalid || errorMessage != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadSchedules();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      loadSchedules();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  String readError(Object error) => error is StateError
      ? error.message.toString()
      : 'Unable to complete the operation.';

  void showMessage(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  void invalidateSession() {
    if (!mounted) return;
    setState(() {
      schedules = [];
      routes = [];
      canManage = false;
      sessionInvalid = true;
      errorMessage = 'Session changed. Please reopen this screen.';
    });
  }

  Future<void> verifySession() async {
    if (!mounted || sessionInvalid) throw SessionChangedException();
    await groupService.verifySession();
    if (!mounted) throw SessionChangedException();
  }

  // Server se fresh permissions, routes aur schedules retrieve karo.
  Future<void> loadSchedules() async {
    if (!mounted || loading || busy || sessionInvalid) return;
    setState(() {
      loading = true;
      schedules = [];
      routes = [];
      canManage = false;
      errorMessage = null;
    });
    try {
      final group = await groupService.getGroup(widget.groupId);
      if (group['groupId'] != widget.groupId ||
          group['isActive'] != true ||
          group['canManage'] is! bool) {
        throw StateError('Group is unavailable.');
      }
      final activeRoutes = await groupService.getRoutes(widget.groupId);
      final data = await groupService.getSchedules(widget.groupId);
      await verifySession();
      if (!mounted) return;
      final ids = <int>{};
      for (final route in activeRoutes) {
        final id = route['groupRouteId'];
        if (id is! int ||
            id <= 0 ||
            route['groupId'] != widget.groupId ||
            !ids.add(id)) {
          throw const FormatException('Invalid group routes.');
        }
      }
      for (final schedule in data) {
        final id = schedule['groupScheduleId'];
        final mask = schedule['daysOfWeekMask'];
        if (id is! int ||
            id <= 0 ||
            schedule['groupId'] != widget.groupId ||
            schedule['groupRouteId'] is! int ||
            mask is! int ||
            mask < 1 ||
            mask > 127) {
          throw const FormatException('Invalid schedule.');
        }
      }
      setState(() {
        schedules = data;
        routes = activeRoutes;
        canManage = group['canManage'] == true;
      });
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      if (mounted) setState(() => errorMessage = readError(error));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> createSchedule() async {
    if (disabled || !canManage || routes.isEmpty) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => GroupScheduleForm(
            groupId: widget.groupId,
            expectedSessionId: widget.expectedSessionId,
            routes: List<Map<String, dynamic>>.from(routes),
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
        // Create result uncertain ho tab bhi actual list refresh karo.
        if (!sessionInvalid) await loadSchedules();
      }
    }
  }

  Future<void> openOccurrences(int scheduleId) async {
    if (disabled) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => GroupOccurrencesScreen(
            groupId: widget.groupId,
            scheduleId: scheduleId,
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
        if (!sessionInvalid) await loadSchedules();
      }
    }
  }

  Future<void> deactivateSchedule(int scheduleId) async {
    if (disabled || !canManage) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Deactivate Schedule?'),
          content: const Text(
            'This removes the recurring schedule from active schedules. Existing published rides are not cancelled.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Deactivate'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await groupService.deactivateSchedule(widget.groupId, scheduleId);
      await verifySession();
      showMessage('Schedule deactivated.');
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage('${readError(error)} Check the refreshed schedule list.');
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (!sessionInvalid) await loadSchedules();
      }
    }
  }

  String routeName(dynamic id) {
    for (final route in routes) {
      if (route['groupRouteId'] == id && route['routeName'] is String) {
        return route['routeName'] as String;
      }
    }
    return 'Route #$id';
  }

  // TimeOnly ka clock format hai; timezone conversion mat karo.
  String clockText(dynamic value) {
    if (value is! String) return 'Unavailable';
    final parts = value.split(':');
    if (parts.length < 2) return 'Unavailable';
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return 'Unavailable';
    }
    final hour = h % 12 == 0 ? 12 : h % 12;
    return '$hour:${m.toString().padLeft(2, '0')}${h < 12 ? ' AM' : ' PM'}';
  }

  String dateText(dynamic value) {
    if (value is! String) return 'Unavailable';
    final date = DateTime.tryParse(value);
    return date == null
        ? 'Unavailable'
        : JourneyState.displayDateTimeFields(date).split(',').first;
  }

  Widget scheduleCard(Map<String, dynamic> item) {
    final scheduleId = item['groupScheduleId'] as int;
    final mask = item['daysOfWeekMask'] as int;
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              routeName(item['groupRouteId']),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (int i = 0; i < weekdays.length; i++)
                  if ((mask & (1 << i)) != 0)
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE8DB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      child: Text(
                        weekdays[i],
                        style: const TextStyle(
                          color: AppColors.black,
                          fontSize: 12,
                        ),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Departure: ${clockText(item['departureTime'])} PKT'),
            Text(
              item['isActive'] == true
                  ? 'Active weekly schedule'
                  : 'Inactive schedule',
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
            Text(
              item['nextDepartureUtc'] == null
                  ? 'No upcoming departure'
                  : 'Next: ${JourneyState.displayPakistanDateTime(item['nextDepartureUtc'])}',
            ),
            Text(
              'Window: ${clockText(item['windowStartTime'])} – ${clockText(item['windowEndTime'])} PKT',
            ),
            Text('From: ${dateText(item['effectiveFrom'])}'),
            Text(
              'Until: ${item['effectiveUntil'] == null ? 'No end date' : dateText(item['effectiveUntil'])}',
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: disabled ? null : () => openOccurrences(scheduleId),
              icon: const Icon(Icons.calendar_today_outlined),
              label: const Text('View Upcoming Dates'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.orange,
                minimumSize: const Size.fromHeight(44),
              ),
            ),
            if (canManage)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: disabled
                      ? null
                      : () => deactivateSchedule(scheduleId),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Deactivate'),
                ),
              ),
          ],
        ),
      ),
    );
  }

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
              if (!sessionInvalid)
                TextButton(
                  onPressed: loadSchedules,
                  child: const Text('Retry'),
                ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: loadSchedules,
      color: AppColors.orange,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Group Schedules',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Plan recurring journeys with your group.',
            style: TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 18),
          if (busy) const LinearProgressIndicator(color: AppColors.orange),
          if (schedules.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('No active schedules yet.'),
            ),
          for (final item in schedules) scheduleCard(item),
          if (canManage && routes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                'Create a group route first.',
                style: TextStyle(color: AppColors.grey),
              ),
            ),
          if (canManage)
            OutlinedButton.icon(
              onPressed: disabled || routes.isEmpty ? null : createSchedule,
              icon: const Icon(Icons.add),
              label: const Text('Create Schedule'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.orange,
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
      title: const Text('HumRah'),
      actions: [
        IconButton(
          onPressed: loading || busy || sessionInvalid ? null : loadSchedules,
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh, color: AppColors.orange),
        ),
      ],
    ),
    body: SafeArea(child: buildContent()),
  );
}
