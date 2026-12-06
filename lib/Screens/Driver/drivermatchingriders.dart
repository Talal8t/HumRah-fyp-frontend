import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_matching_service.dart';
import 'package:fyp/services/driver_invitation_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/widgets/journey_preference_options.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';

class DriverMatchingRidersScreen extends StatefulWidget {
  final int rideId;

  const DriverMatchingRidersScreen({super.key, required this.rideId});

  @override
  State<DriverMatchingRidersScreen> createState() =>
      _DriverMatchingRidersScreenState();
}

class _DriverMatchingRidersScreenState
    extends State<DriverMatchingRidersScreen> {
  // Existing authenticated API services use karo
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final matchingService = DriverMatchingService(
    protectedApi: protectedApi,
  );

  late final invitationService = DriverInvitationService(
    protectedApi: protectedApi,
  );
  late final profileService = ProfileService(protectedApi: protectedApi);

  List<Map<String, dynamic>> matches = [];
  List<Map<String, dynamic>> sentInvitations = [];
  Map<String, Map<String, dynamic>> preferenceDefinitions = {};
  bool isSending = false;
  bool isConfirming = false;
  bool needsRefresh = false;
  bool get busy => isSending || isConfirming;
  bool isLoading = true;
  bool candidateLimitReached = false;
  String? errorMessage;
  String? loadedSessionId;
  bool sessionInvalid = false;
  bool loadingMatches = false;

  // Account badalne par purane matches aur invitations clear karo.
  void invalidateSession() {
    if (!mounted) return;
    setState(() {
      sessionInvalid = true;
      matches = [];
      sentInvitations = [];
      preferenceDefinitions = {};
      needsRefresh = true;
      candidateLimitReached = false;
      errorMessage = 'Session changed. Reopen this screen.';
    });
  }

  Future<void> verifyMatchingSession() async {
    if (!mounted || sessionInvalid) throw SessionChangedException();
    final id = await session.getSessionId();
    if (!mounted) throw SessionChangedException();
    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      invalidateSession();
      throw SessionChangedException();
    }
    loadedSessionId = id;
  }

  @override
  void initState() {
    super.initState();
    loadMatchingRiders();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // Published ride ke matching riders backend se lo
  Future<void> loadMatchingRiders() async {
    if (!mounted || busy || sessionInvalid || loadingMatches) return;
    loadingMatches = true;
    setState(() {
      isLoading = true;
      needsRefresh = true;
      errorMessage = null;
      matches = [];
    });

    try {
      await verifyMatchingSession();
      // Pehle sent requests check karo, phir fresh matches aur preferences lo.
      final sent = await invitationService.getSentInvitations(widget.rideId);
      await verifyMatchingSession();
      if (!mounted) return;
      setState(() => sentInvitations = sent);
      final definitions = JourneyPreferences.validateCatalog(
        await profileService.getDriverJourneyPreferences(),
      );
      await verifyMatchingSession();
      final catalog = <String, Map<String, dynamic>>{};
      for (final definition in definitions) {
        catalog[definition['preferenceId'].toString()] = definition;
      }
      final result = await matchingService.findMatchingRiders(widget.rideId);
      await verifyMatchingSession();
      final riders = List<Map<String, dynamic>>.from(result['matches'] as List);
      if (!mounted) return;
      setState(() {
        matches = riders;
        preferenceDefinitions = catalog;
        needsRefresh = false;
        candidateLimitReached = result['candidateLimitReached'] == true;
      });
    } on SessionChangedException {
      invalidateSession();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e is StateError
            ? e.message.toString()
            : 'Unable to load matching riders.';
      });
    } finally {
      loadingMatches = false;
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Pending/accepted invitation dobara send nahi karni.
  bool alreadyInvited(dynamic tripPlanId) {
    return sentInvitations.any(
      (request) =>
          request['tripPlanId'] == tripPlanId &&
          (request['requestStatus'] == 'Pending' ||
              request['requestStatus'] == 'Accepted'),
    );
  }

  bool canInvite(Map<String, dynamic> match) {
    if (sessionInvalid ||
        busy ||
        isLoading ||
        needsRefresh ||
        alreadyInvited(match['tripPlanId'])) {
      return false;
    }
    final id = match['tripPlanId'];
    final version = match['rideRowVersion'];
    final agreement = match['preferenceAgreement'];
    final fare = match['fare'];
    if (match['rideShareId'] != widget.rideId ||
        id is! int ||
        id <= 0 ||
        version is! String ||
        agreement is! Map ||
        fare is! Map) {
      return false;
    }
    try {
      if (base64Decode(version).length != 8) return false;
    } catch (_) {
      return false;
    }
    // Khali agreement valid hai. Unknown preference ya invalid value reject karo.
    for (final entry in agreement.entries) {
      if (entry.key is! String ||
          entry.value is! bool ||
          !preferenceDefinitions.containsKey(entry.key)) {
        return false;
      }
    }
    final estimated = fare['estimatedAmount'];
    final maximum = fare['maximumAmount'];
    return estimated is num &&
        estimated.isFinite &&
        estimated >= 0 &&
        maximum is num &&
        maximum.isFinite &&
        maximum >= estimated;
  }

  // Driver ko complete agreement dikha kar confirmation lo.
  Future<void> confirmInvitation(Map<String, dynamic> match) async {
    if (!canInvite(match)) return;
    final agreement = Map<String, dynamic>.from(
      match['preferenceAgreement'] as Map,
    );
    final fare = match['fare'] as Map;
    setState(() => isConfirming = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Send Invitation?'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rider Trip #${match['tripPlanId']}'),
              const SizedBox(height: 12),
              Text(
                'Estimated contribution: ${formatAmount(fare['estimatedAmount'])}',
              ),
              Text(
                'Extra detour: ${formatNumber(match['totalDetourKm'], ' km')}',
              ),
              const Divider(),
              const Text(
                'Journey preference agreement',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              if (agreement.isEmpty)
                const Text('No specific preferences agreed.'),
              for (final entry in agreement.entries)
                detailRow(
                  JourneyPreferences.title(preferenceDefinitions[entry.key]!),
                  JourneyPreferences.valueText(
                    preferenceDefinitions[entry.key]!,
                    entry.value as bool,
                  ),
                ),
              const SizedBox(height: 12),
              const Text(
                'The rider must accept the invitation and fare before a booking is confirmed.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Send Invitation'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => isConfirming = false);
    if (confirmed == true) await sendInvitation(match);
  }

  Future<void> sendInvitation(Map<String, dynamic> match) async {
    if (!canInvite(match)) return;
    setState(() => isSending = true);
    try {
      // Dialog ke baad bhi wohi session honi chahiye.
      await verifyMatchingSession();
      if (!mounted) return;
      final request = await invitationService.sendInvitation(
        rideId: widget.rideId,
        tripPlanId: match['tripPlanId'] as int,
        rideRowVersion: match['rideRowVersion'] as String,
        agreement: Map<String, dynamic>.from(
          match['preferenceAgreement'] as Map,
        ),
      );
      await verifyMatchingSession();
      if (!mounted) return;
      setState(() {
        sentInvitations.insert(0, request);
        needsRefresh = true;
      });
      showMessage(
        'Invitation #${request['requestId']} sent. Waiting for rider approval.',
      );
    } on SessionChangedException {
      invalidateSession();
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => needsRefresh = true);
      showMessage(e.message.toString());
    } catch (_) {
      if (!mounted) return;
      setState(() => needsRefresh = true);
      showMessage(
        'Invitation status uncertain. Refresh and check sent invitations before retrying.',
      );
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  // Backend ke estimated pickup aur drop-off time ko local time mein dikhao
  String formatDateTime(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return 'Unavailable';
    final time = TimeOfDay.fromDateTime(date).format(context);
    return '${date.day}/${date.month}/${date.year} • $time';
  }

  String formatNumber(dynamic value, [String suffix = '']) {
    if (value is! num || !value.isFinite) return 'Unavailable';
    return '${value.toStringAsFixed(2)}$suffix';
  }

  String formatAmount(dynamic value) {
    if (value is! num || !value.isFinite) return 'Unavailable';
    return 'Rs. ${value.toStringAsFixed(2)}';
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(color: AppColors.grey)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget locationRow(IconData icon, Color color, String location) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(location)),
        ],
      ),
    );
  }

  // Har matching rider ka card; fare ya matching score locally calculate nahi karna
  Widget buildRiderCard(Map<String, dynamic> match) {
    final fare = match['fare'];
    final overlap = match['routeOverlapPercent'];
    final progress = overlap is num && overlap.isFinite
        ? (overlap / 100).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.cream,
                radius: 24,
                child: Icon(Icons.person_outline, color: AppColors.orange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rider Trip #${match['tripPlanId']}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${match['tripMode'] ?? 'Unknown'} Trip',
                      style: const TextStyle(color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 30),
          locationRow(
            Icons.circle,
            Colors.green,
            match['riderOrigin']?.toString() ?? 'Unavailable',
          ),
          locationRow(
            Icons.location_on_outlined,
            AppColors.orange,
            match['riderDestination']?.toString() ?? 'Unavailable',
          ),
          const Divider(height: 30),
          detailRow('Route overlap', formatNumber(overlap, '%')),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            color: Colors.green,
            backgroundColor: AppColors.border,
          ),
          const SizedBox(height: 10),
          detailRow('Matching score', formatNumber(match['matchScore'])),
          detailRow(
            'Shared distance',
            formatNumber(match['sharedDistanceKm'], ' km'),
          ),
          detailRow(
            'Extra detour',
            formatNumber(match['totalDetourKm'], ' km'),
          ),
          detailRow(
            'Estimated pickup',
            formatDateTime(match['estimatedPickupAt']),
          ),
          detailRow(
            'Estimated drop-off',
            formatDateTime(match['estimatedDropOffAt']),
          ),
          const Divider(height: 30),
          if (fare is Map)
            detailRow(
              'Estimated contribution',
              formatAmount(fare['estimatedAmount']),
            ),
          const SizedBox(height: 12),
          AppButton(
            title: alreadyInvited(match['tripPlanId'])
                ? 'Invitation Already Sent'
                : 'Review & Send Invitation',
            height: 48,
            borderRadius: 12,
            onPressed: canInvite(match) ? () => confirmInvitation(match) : null,
          ),
        ],
      ),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }
    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: loadMatchingRiders,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Find your passengers',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            '${matches.length} compatible riders found',
            style: const TextStyle(color: AppColors.grey),
          ),
          if (candidateLimitReached) const Text('Search results are limited.'),
          if (needsRefresh) ...[
            const SizedBox(height: 12),
            const Text(
              'Refresh matches and sent invitations before sending another invitation.',
            ),
            const SizedBox(height: 8),
            AppButton(
              title: 'Refresh & Check Sent Invitations',
              height: 48,
              onPressed: busy || sessionInvalid ? null : loadMatchingRiders,
            ),
          ],
          if (isSending) const LinearProgressIndicator(color: AppColors.orange),
          if (sentInvitations.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Sent Invitations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            for (final request in sentInvitations)
              Card(
                child: ListTile(
                  title: Text('Rider Trip #${request['tripPlanId']}'),
                  subtitle: Text('Invitation #${request['requestId']}'),
                  trailing: Text(
                    request['requestStatus']?.toString() ?? 'Unknown',
                  ),
                ),
              ),
          ],
          const SizedBox(height: 20),
          if (errorMessage != null)
            Text(
              errorMessage!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          if (errorMessage == null && matches.isEmpty)
            Text(
              candidateLimitReached
                  ? 'No matching riders found among the checked candidates.'
                  : 'No matching riders found.',
            ),
          ...matches.map((match) => buildRiderCard(match)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSending,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.cream,
          title: const Text('Matching Riders'),
          actions: [
            IconButton(
              onPressed: isLoading || busy || sessionInvalid
                  ? null
                  : loadMatchingRiders,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(child: buildBody()),
      ),
    );
  }
}
