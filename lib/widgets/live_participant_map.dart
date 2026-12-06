import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/ride_tracking_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/osmmap.dart';

// Authorized participants ki live locations read karna.
// Yeh widget GPS upload ya consent enable nahi karta.
class LiveParticipantMap extends StatefulWidget {
  final int rideId;

  const LiveParticipantMap({super.key, required this.rideId});

  @override
  State<LiveParticipantMap> createState() => _LiveParticipantMapState();
}

class _LiveParticipantMapState extends State<LiveParticipantMap>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final tracking = RideTrackingService(protectedApi: protectedApi);

  Timer? timer;
  bool isLoading = false;
  bool isForeground = true;
  int generation = 0;
  int seconds = 0;
  String? errorMessage;
  String? selectedKey;
  List<Map<String, dynamic>> participants = [];
  DateTime? serverTime;
  final elapsed = Stopwatch();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    isForeground = state == null || state == AppLifecycleState.resumed;
    if (isForeground) startReading();
  }

  // Har 10 seconds mein backend read. Har second stale markers check karo.
  void startReading() {
    timer?.cancel();
    seconds = 0;
    loadLocations();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !isForeground) return;
      setState(() {
        participants = participants.where(isFresh).toList();
      });
      seconds++;
      if (seconds % 10 == 0) loadLocations();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      if (!isForeground) {
        isForeground = true;
        startReading();
      }
    } else if (isForeground) {
      isForeground = false;
      generation++; // Purani in-flight response ko ignore karo.
      timer?.cancel();
      timer = null;
      setState(() {
        participants = [];
        serverTime = null;
      });
    }
  }

  // Actual UTC capture time aur backend time ke basis par freshness check.
  bool isFresh(Map<String, dynamic> person) {
    if (person['locationSharingEnabled'] != true ||
        person['isLocationStale'] != false ||
        serverTime == null) {
      return false;
    }
    final lat = person['latitude'];
    final lon = person['longitude'];
    final captured = DateTime.tryParse(person['capturedAt']?.toString() ?? '');
    if (lat is! num ||
        lon is! num ||
        !lat.isFinite ||
        !lon.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lon < -180 ||
        lon > 180 ||
        captured == null) {
      return false;
    }
    final now = serverTime!.add(elapsed.elapsed);
    final age = now.difference(captured.toUtc());
    return age >= const Duration(seconds: -5) &&
        age < const Duration(seconds: 30);
  }

  String personKey(Map<String, dynamic> person) {
    return '${person['participantRole']}:${person['userId']}:${person['bookingId']}';
  }

  String personLabel(Map<String, dynamic> person) {
    if (person['participantRole'] == 'Driver') return 'Driver';
    return 'Rider — Booking #${person['bookingId']}';
  }

  Future<void> loadLocations() async {
    if (!mounted || !isForeground || isLoading) return;
    final currentGeneration = generation;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final result = await tracking.getTracking(widget.rideId);
      if (!mounted || !isForeground || currentGeneration != generation) return;
      final time = DateTime.tryParse(result['serverTime']?.toString() ?? '');
      if (time == null) throw StateError('Invalid tracking server time.');
      final list = <Map<String, dynamic>>[];
      final driver = result['driver'];
      if (driver is Map<String, dynamic>) list.add(driver);
      list.addAll((result['riders'] as List).whereType<Map<String, dynamic>>());
      setState(() {
        serverTime = time.toUtc();
        elapsed.reset();
        elapsed.start();
        // Terminal ride ki location show nahi karni.
        participants =
            ['Scheduled', 'InProgress'].contains(result['rideStatus'])
            ? list.where(isFresh).toList()
            : [];
        if (!participants.any((p) => personKey(p) == selectedKey)) {
          selectedKey = participants.isEmpty
              ? null
              : personKey(participants.first);
        }
      });
    } catch (e) {
      if (!mounted || !isForeground || currentGeneration != generation) return;
      setState(() {
        // Failed read par purani location ko live nahi dikhana.
        participants = [];
        serverTime = null;
        errorMessage = e is StateError
            ? e.message.toString()
            : 'Unable to load live locations.';
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    generation++;
    timer?.cancel();
    elapsed.stop();
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    Map<String, dynamic>? selected;
    for (final person in participants) {
      if (personKey(person) == selectedKey) {
        selected = person;
        break;
      }
    }
    if (selected == null && participants.isNotEmpty) {
      selected = participants.first;
    }
    final person = selected;
    final point = person == null
        ? null
        : LatLng(
            (person['latitude'] as num).toDouble(),
            (person['longitude'] as num).toDouble(),
          );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Live participant locations',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: isLoading ? null : loadLocations,
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh locations',
              ),
            ],
          ),
          const Text(
            'Only fresh locations shared with you are displayed.',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          if (isLoading) const LinearProgressIndicator(color: AppColors.orange),
          if (errorMessage != null)
            Text(errorMessage!, style: const TextStyle(color: Colors.red)),
          if (participants.isEmpty && errorMessage == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No fresh shared locations available.'),
            ),
          if (participants.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: participants
                  .map(
                    (p) => ChoiceChip(
                      label: Text(personLabel(p)),
                      selected:
                          person != null && personKey(p) == personKey(person),
                      onSelected: (_) =>
                          setState(() => selectedKey = personKey(p)),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (point != null && person != null) ...[
            const SizedBox(height: 12),
            Text('${personLabel(person)} — selected location'),
            Text('Accuracy: ${person['accuracyMeters'] ?? 'Unknown'} m'),
            const SizedBox(height: 8),
            // Existing AppOsmMap ka pickup-style pin sirf display ke liye reuse.
            // Read-only preview: trip pickup/destination ya device GPS change nahi hota.
            SizedBox(
              height: 260,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: IgnorePointer(
                  child: AppOsmMap(
                    key: ValueKey(
                      '${personKey(person)}:${point.latitude}:${point.longitude}',
                    ),
                    currentLocation: null,
                    pickupPoint: point,
                    destination: null,
                    focusPoint: point,
                    routes: const [],
                    selectedRouteIndex: 0,
                    onDestinationSelected: (_) {},
                    onFindLocation: () async {},
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'The pin shows the selected participant, not a new pickup point.',
              style: TextStyle(fontSize: 11, color: AppColors.grey),
            ),
          ],
        ],
      ),
    );
  }
}
