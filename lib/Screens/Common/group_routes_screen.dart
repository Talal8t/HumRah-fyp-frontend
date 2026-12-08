import 'package:flutter/material.dart';
import 'package:fyp/widgets/offline_route_preview.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/theme/app_colors.dart';

import 'group_route_form.dart';

class GroupRoutesScreen extends StatefulWidget {
  final int groupId;
  final String expectedSessionId;

  const GroupRoutesScreen({
    super.key,
    required this.groupId,
    required this.expectedSessionId,
  });

  @override
  State<GroupRoutesScreen> createState() => _GroupRoutesScreenState();
}

class _GroupRoutesScreenState extends State<GroupRoutesScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final groupService = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );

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
    loadRoutes();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      loadRoutes();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  String readText(dynamic value, String fallback) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;

  String readError(Object error) => error is StateError
      ? error.message.toString()
      : 'Unable to complete the operation.';

  void invalidateSession() {
    if (!mounted) return;
    setState(() {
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

  // Latest group permission aur active routes server se hasil karo.
  Future<void> loadRoutes() async {
    if (!mounted || loading || busy || sessionInvalid) return;
    setState(() {
      loading = true;
      routes = [];
      canManage = false;
      errorMessage = null;
    });
    try {
      await verifySession();
      final group = await groupService.getGroup(widget.groupId);
      if (group['groupId'] != widget.groupId ||
          group['isActive'] != true ||
          group['canManage'] is! bool) {
        throw StateError('Group is unavailable.');
      }
      final data = await groupService.getRoutes(widget.groupId);
      await verifySession();
      if (!mounted) return;
      for (final route in data) {
        final id = route['groupRouteId'];
        if (id is! int ||
            id <= 0 ||
            route['groupId'] != widget.groupId ||
            route['stops'] is! List) {
          throw const FormatException('Invalid group route.');
        }
      }
      setState(() {
        routes = data;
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

  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> createRoute() async {
    if (disabled || !canManage) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => GroupRouteForm(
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
        // Cancel, success ya uncertain result sab mein fresh GET karo.
        if (!sessionInvalid) await loadRoutes();
      }
    }
  }

  Future<void> deactivateRoute(Map<String, dynamic> route) async {
    if (disabled || !canManage) return;
    final id = route['groupRouteId'];
    if (id is! int || id <= 0) return;
    setState(() => busy = true);
    try {
      await verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Deactivate Route?'),
          content: const Text(
            'This will also deactivate the route’s recurring schedules. Existing published rides will not be deleted or cancelled.',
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
      // Backend final permission aur route ownership check karega.
      await groupService.deactivateRoute(widget.groupId, id);
      await verifySession();
      showMessage('Route deactivated.');
    } on SessionChangedException {
      invalidateSession();
    } catch (error) {
      showMessage('${readError(error)} Check the refreshed route list.');
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (!sessionInvalid) await loadRoutes();
      }
    }
  }

  Widget pointRow(String name, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Icon(Icons.location_on_outlined, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(name)),
      ],
    ),
  );

  Widget routeCard(Map<String, dynamic> route) {
    final stops = route['stops'] as List;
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
              readText(route['routeName'], 'Group route'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            pointRow(
              readText(route['origin'], 'Origin unavailable'),
              Colors.green,
            ),
            for (final stop in stops)
              if (stop is Map<String, dynamic>)
                pointRow(
                  readText(stop['locationName'], 'Stopover unavailable'),
                  AppColors.orange,
                ),
            pointRow(
              readText(route['destination'], 'Destination unavailable'),
              AppColors.orange,
            ),
            Text(
              '${stops.length} stopovers',
              style: const TextStyle(color: AppColors.grey),
            ),
            OfflineRoutePreview(
              origin: route['pickup'],
              destination: route['dropOff'],
              stopovers: List<dynamic>.of(stops),
              expectedSessionId: widget.expectedSessionId,
              autoLoad: false,
            ),
            if (canManage)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: disabled ? null : () => deactivateRoute(route),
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
                TextButton(onPressed: loadRoutes, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: loadRoutes,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Group Routes',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Shared routes for your regular commute.',
            style: TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 20),
          if (busy) const LinearProgressIndicator(color: AppColors.orange),
          if (routes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('No active group routes yet.'),
            ),
          for (final route in routes) routeCard(route),
          if (canManage)
            OutlinedButton.icon(
              onPressed: disabled ? null : createRoute,
              icon: const Icon(Icons.add),
              label: const Text('Create Group Route'),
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
          onPressed: loading || busy || sessionInvalid ? null : loadRoutes,
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh, color: AppColors.orange),
        ),
      ],
    ),
    body: SafeArea(child: buildContent()),
  );
}
