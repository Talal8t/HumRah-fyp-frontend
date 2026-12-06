import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/models/group_ride_plan.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/Screens/Driver/driverroutestopover.dart';
import 'package:latlong2/latlong.dart';

class GroupOccurrencesScreen extends StatefulWidget {
  final int groupId;
  final int scheduleId;
  final String expectedSessionId;
  const GroupOccurrencesScreen({
    super.key,
    required this.groupId,
    required this.scheduleId,
    required this.expectedSessionId,
  });

  @override
  State<GroupOccurrencesScreen> createState() => _GroupOccurrencesScreenState();
}

class _GroupOccurrencesScreenState extends State<GroupOccurrencesScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final groupService = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );
  List<Map<String, dynamic>> occurrences = [];
  int days = 14;
  bool loading = false;
  bool openingRide = false;
  bool canOffer = false;
  int? currentUserId;
  String? offerHint;
  late final profileService = ProfileService(protectedApi: protectedApi);
  bool sessionInvalid = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadOccurrences();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true)
      loadOccurrences();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  // Backend ki derived occurrences use karo; Flutter khud rides nahi banata.
  Future<void> loadOccurrences() async {
    if (!mounted || loading || openingRide || sessionInvalid) return;
    setState(() {
      loading = true;
      occurrences = [];
      errorMessage = null;
      canOffer = false;
      currentUserId = null;
      offerHint = null;
    });
    try {
      final result = await groupService.getOccurrences(
        groupId: widget.groupId,
        scheduleId: widget.scheduleId,
        days: days,
      );
      await groupService.verifySession();
      if (!mounted) return;
      for (final item in result) {
        if (item['localDate'] is! String ||
            item['departureUtc'] is! String ||
            item['status'] is! String ||
            item['rides'] is! List) {
          throw const FormatException('Invalid occurrence response.');
        }
      }
      // Driver eligibility backend profile se retrieve karo. Rider bhi dates dekh sakta hai.
      final profile = await profileService.getMyProfile();
      await groupService.verifySession();
      if (!mounted) return;
      setState(() {
        occurrences = result;
        currentUserId = profile.userId;
        canOffer =
            profile.currentMode == 'Driver' &&
            profile.driverEligibility?.canPublishRide == true;
        offerHint = canOffer
            ? null
            : profile.currentMode != 'Driver'
            ? 'Switch to Driver Mode to offer a ride.'
            : 'Complete driver eligibility in your profile to offer a ride.';
      });
    } on SessionChangedException {
      if (mounted)
        setState(() {
          sessionInvalid = true;
          occurrences = [];
          errorMessage = 'Session changed. Please reopen this screen.';
        });
    } catch (error) {
      if (mounted)
        setState(
          () => errorMessage = error is StateError
              ? error.message.toString()
              : 'Unable to load upcoming dates.',
        );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Template coordinates ko exact order mein use karo; dummy points nahi.
  LatLng readPoint(dynamic value) {
    if (value is! Map ||
        value['latitude'] is! num ||
        value['longitude'] is! num) {
      throw const FormatException('Invalid route coordinates.');
    }
    final lat = (value['latitude'] as num).toDouble();
    final lon = (value['longitude'] as num).toDouble();
    if (!lat.isFinite ||
        !lon.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lon < -180 ||
        lon > 180) {
      throw const FormatException('Invalid route coordinates.');
    }
    return LatLng(lat, lon);
  }

  String requiredText(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      throw const FormatException('Incomplete group route.');
    }
    return value;
  }

  DateTime? readDeparture(dynamic value) {
    if (value is! String) return null;
    final date = DateTime.tryParse(value);
    return date != null && date.isUtc ? date : null;
  }

  // Aik driver aik schedule ki same date par do active offers nahi kar sakta.
  bool alreadyOffered(Map<String, dynamic> item, int? userId) {
    if (userId == null || item['rides'] is! List) return true;
    return (item['rides'] as List).any(
      (ride) =>
          ride is Map &&
          ride['driverUserId'] == userId &&
          (ride['status'] == 'Offered' || ride['status'] == 'InProgress'),
    );
  }

  Map<String, dynamic> findRecord(
    List<Map<String, dynamic>> rows,
    String key,
    Object? value,
  ) {
    for (final row in rows) {
      if (row[key] == value) return row;
    }
    throw StateError(
      'Selected group route or schedule is no longer available.',
    );
  }

  // Fresh schedule, route, occurrence aur driver eligibility verify karke existing flow kholo.
  Future<void> offerRide(Map<String, dynamic> item) async {
    if (!mounted || loading || openingRide || sessionInvalid || !canOffer)
      return;
    setState(() => openingRide = true);
    try {
      await groupService.verifySession();
      final profile = await profileService.getMyProfile();
      await groupService.verifySession();
      if (profile.userId != currentUserId ||
          profile.currentMode != 'Driver' ||
          profile.driverEligibility?.canPublishRide != true) {
        throw StateError(
          'Driver eligibility has changed. Refresh and try again.',
        );
      }
      final group = await groupService.getGroup(widget.groupId);
      if (group['groupId'] != widget.groupId || group['isActive'] != true) {
        throw StateError('Group unavailable.');
      }
      final schedules = await groupService.getSchedules(widget.groupId);
      final schedule = findRecord(
        schedules,
        'groupScheduleId',
        widget.scheduleId,
      );
      final routeId = schedule['groupRouteId'];
      if (schedule['groupId'] != widget.groupId ||
          routeId is! int ||
          routeId <= 0) {
        throw const FormatException('Invalid schedule.');
      }
      final routes = await groupService.getRoutes(widget.groupId);
      final route = findRecord(routes, 'groupRouteId', routeId);
      if (route['groupId'] != widget.groupId || route['stops'] is! List) {
        throw const FormatException('Invalid group route.');
      }
      final freshDates = await groupService.getOccurrences(
        groupId: widget.groupId,
        scheduleId: widget.scheduleId,
        days: days,
      );
      final fresh = findRecord(freshDates, 'localDate', item['localDate']);
      final departure = readDeparture(fresh['departureUtc']);
      if (departure == null || !departure.isAfter(DateTime.now().toUtc())) {
        throw StateError('This departure has passed. Choose another date.');
      }
      if (fresh['departureUtc'] != item['departureUtc']) {
        throw StateError(
          'Schedule departure changed. Refresh and select again.',
        );
      }
      if (alreadyOffered(fresh, profile.userId)) {
        throw StateError('You already offered this schedule for the day.');
      }
      final pickup = readPoint(route['pickup']);
      final destination = readPoint(route['dropOff']);
      final stops = <Stopover>[];
      for (final stop in route['stops'] as List) {
        if (stop is! Map) throw const FormatException('Invalid stopover.');
        stops.add(
          Stopover(
            name: requiredText(stop['locationName']),
            point: readPoint(stop['location']),
          ),
        );
      }
      if (stops.length > 5)
        throw const FormatException('Invalid stopover count.');
      final pickupName = requiredText(route['origin']);
      final destinationName = requiredText(route['destination']);
      final plan = GroupRidePlan(
        groupId: widget.groupId,
        scheduleId: widget.scheduleId,
        groupName: requiredText(group['groupName']),
        departureUtc: departure,
      );
      await groupService.verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => DriverRouteStopoversScreen(
            pickupText: pickupName,
            destinationText: destinationName,
            pickupPoint: pickup,
            destinationPoint: destination,
            initialStopovers: stops,
            expectedSessionId: widget.expectedSessionId,
            groupPlan: plan,
          ),
        ),
      );
      await groupService.verifySession();
    } on SessionChangedException {
      if (mounted)
        setState(() {
          sessionInvalid = true;
          occurrences = [];
          canOffer = false;
          errorMessage = 'Session changed. Please reopen this screen.';
        });
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is StateError
                  ? error.message.toString()
                  : 'Unable to open group ride planning.',
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => openingRide = false);
        if (!sessionInvalid) await loadOccurrences();
      }
    }
  }

  // UTC timestamp ko Pakistan clock mein badlo (device local timezone nahi).
  String pakistanTime(dynamic value) {
    if (value is! String) return 'Time unavailable';
    final date = DateTime.tryParse(value);
    if (date == null || !date.isUtc) return 'Time unavailable';
    final pkt = date.toUtc().add(const Duration(hours: 5));
    return '${TimeOfDay(hour: pkt.hour, minute: pkt.minute).format(context)} PKT';
  }

  String dateLabel(dynamic value) {
    if (value is! String) return 'Date unavailable';
    final date = DateTime.tryParse(value);
    if (date == null) return 'Date unavailable';
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day}/${date.month}/${date.year}';
  }

  String readText(dynamic value, String fallback) =>
      value is String && value.trim().isNotEmpty ? value : fallback;

  Widget occurrenceCard(Map<String, dynamic> item) {
    final rides = item['rides'] as List;
    final status = readText(item['status'], 'Status unavailable');
    final departure = readDeparture(item['departureUtc']);
    final futureDeparture =
        departure != null && departure.isAfter(DateTime.now().toUtc());
    final ownOffer = alreadyOffered(item, currentUserId);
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
              dateLabel(item['localDate']),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('Planned departure: ${pakistanTime(item['departureUtc'])}'),
            const SizedBox(height: 6),
            Text(
              status,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: status == 'Offered'
                    ? Colors.green.shade700
                    : AppColors.grey,
              ),
            ),
            for (final ride in rides)
              if (ride is Map<String, dynamic>) ...[
                const Divider(),
                Text(
                  'Ride #${ride['rideShareId']} · ${readText(ride['status'], 'Status unavailable')}',
                ),
                if (ride['driverUserId'] != null)
                  Text('Driver ID: ${ride['driverUserId']}'),
                Text('Departure: ${pakistanTime(ride['departureUtc'])}'),
              ],
            if (canOffer && futureDeparture && ownOffer) ...[
              const SizedBox(height: 8),
              const Text(
                'You already offered this date.',
                style: TextStyle(color: AppColors.grey),
              ),
            ],
            if (canOffer && futureDeparture && !ownOffer) ...[
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: loading || openingRide || sessionInvalid
                    ? null
                    : () => offerRide(item),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                child: const Text('Offer Group Ride'),
              ),
            ],
          ],
        ),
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
          onPressed: loading || openingRide || sessionInvalid
              ? null
              : loadOccurrences,
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh, color: AppColors.orange),
        ),
      ],
    ),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: loadOccurrences,
        color: AppColors.orange,
        child: ListView(
          padding: const EdgeInsets.all(20),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const Text(
              'Upcoming Dates',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Scheduled dates and actual ride offers. All times are PKT.',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 16),
            if (offerHint != null && !sessionInvalid)
              Text(offerHint!, style: const TextStyle(color: AppColors.grey)),
            if (openingRide)
              const LinearProgressIndicator(color: AppColors.orange),
            DropdownButton<int>(
              value: days,
              isExpanded: true,
              items: const [7, 14, 31]
                  .map(
                    (n) => DropdownMenuItem(
                      value: n,
                      child: Text('Next $n calendar days'),
                    ),
                  )
                  .toList(),
              onChanged: loading || openingRide || sessionInvalid
                  ? null
                  : (value) {
                      if (value == null) return;
                      setState(() => days = value);
                      loadOccurrences();
                    },
            ),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.orange),
                ),
              ),
            if (errorMessage != null) ...[
              Text(errorMessage!),
              if (!sessionInvalid)
                TextButton(
                  onPressed: loadOccurrences,
                  child: const Text('Retry'),
                ),
            ],
            if (!loading && errorMessage == null && occurrences.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No scheduled dates in this period.'),
              ),
            for (final occurrence in occurrences) occurrenceCard(occurrence),
          ],
        ),
      ),
    ),
  );
}
