import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/helpers/trip_location_helper.dart';
import 'package:fyp/widgets/location_picker.dart';
import 'package:fyp/services/account_session.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/Screens/Common/profilescreen.dart';
import 'package:fyp/Screens/Rider/rider_search_flow.dart';
import 'package:fyp/Screens/Rider/rider_journey_screen.dart';
import 'package:fyp/Screens/Rider/rider_saved_routes.dart';
import 'package:fyp/Screens/Rider/rider_my_rides.dart';
import 'package:fyp/helpers/mode_navigation.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/rider_screen_layout.dart';

class RiderHomeScreen extends StatefulWidget {
  final RiderRideService? service;
  final PlaceResult? initialPickup;
  final PlaceResult? initialDestination;
  const RiderHomeScreen({
    super.key,
    this.service,
    this.initialPickup,
    this.initialDestination,
  });
  @override
  State<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends State<RiderHomeScreen> {
  final _trip = TripLocationHelper();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late final RiderRideService _service;
  PlaceResult? _pickup;
  PlaceResult? _destination;
  String? _error;
  @override
  void initState() {
    super.initState();
    AccountSession.instance.addListener(_refreshAccount);
    _service = widget.service ?? IisRiderRideService.instance;
    _pickup =
        widget.initialPickup ??
        (widget.service is MockRiderRideService
            ? MockRiderRideService.locations.first
            : null);
    _destination = widget.initialDestination;
    if (_pickup != null) _trip.selectPlace(_pickup!, LocationTarget.pickup);
    if (_destination != null) {
      _trip.selectPlace(_destination!, LocationTarget.destination);
    }
    _trip.addListener(_refreshAccount);
    _service.addListener(_refreshAccount);
    final service = _service;
    if (service is IisRiderRideService) {
      service.loadHistory().catchError((Object error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          HumrahSnackBar(
            source: 'riderhome.dart:64',
            content: Text(error.toString()),
          ),
        );
      });
    }
  }

  void _refreshAccount() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AccountSession.instance.removeListener(_refreshAccount);
    _service.removeListener(_refreshAccount);
    _trip.dispose();
    super.dispose();
  }

  Future<void> _selectPlace(bool pickup) async {
    final place = await (const bool.fromEnvironment('HUMRAH_DEMO')
        ? chooseRiderLocation(
            context,
            pickup ? 'Select pickup' : 'Select destination',
            pickup ? _pickup : _destination,
          )
        : Navigator.push<PlaceResult>(
            context,
            MaterialPageRoute(
              builder: (_) => LocationPickerScreen(
                title: pickup ? 'Select pickup' : 'Select destination',
                initialPlace: pickup ? _pickup : _destination,
              ),
            ),
          ));
    if (!mounted || place == null) return;
    _trip.selectPlace(
      place,
      pickup ? LocationTarget.pickup : LocationTarget.destination,
    );
    setState(() {
      if (pickup) {
        _pickup = place;
      } else {
        _destination = place;
      }
      _error = null;
    });
  }

  void _findRide({bool scheduled = false}) {
    if (_pickup == null ||
        _destination == null ||
        _pickup!.point == _destination!.point) {
      setState(() => _error = 'Select a different pickup and destination.');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RiderSeatSelectionScreen(
          service: _service,
          pickup: _pickup!,
          destination: _destination!,
          scheduled: scheduled,
        ),
      ),
    );
  }

  void _profile() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ProfileScreen(
        mode: HumRahMode.rider,
        userName: AccountSession.instance.fullName.isEmpty
            ? 'Ahmed Khan'
            : AccountSession.instance.fullName,
        userEmail: AccountSession.instance.email.isEmpty
            ? 'ahmed.khan@example.com'
            : AccountSession.instance.email,
        onSwitchMode: () => switchHumRahMode(
          context,
          HumRahMode.driver,
          riderService: _service,
        ),
        riderService: _service,
      ),
    ),
  );
  void _myRides({bool history = false}) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          RiderMyRidesScreen(service: _service, initialHistory: history),
    ),
  );
  void _savedRoutes() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => RiderSavedRoutesScreen(service: _service),
    ),
  );

  Widget _location(String label, PlaceResult? place, bool pickup) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      Icons.circle,
      size: 10,
      color: pickup ? Colors.green : AppColors.orange,
    ),
    title: Text(
      label,
      style: const TextStyle(fontSize: 11, color: AppColors.grey),
    ),
    subtitle: Text(
      place?.address ?? 'Where are you going?',
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.black,
        fontWeight: FontWeight.w600,
      ),
    ),
    trailing: pickup ? null : riderIcon('search'),
    onTap: () => _selectPlace(pickup),
  );

  Widget _quickAction(String icon, String label, VoidCallback action) =>
      Expanded(
        child: InkWell(
          onTap: action,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                riderIcon(icon),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _service,
    builder: (context, _) {
      final current = _service.bookings.where((b) => b.isCurrent);
      return RiderPage(
        scaffoldKey: _scaffoldKey,
        title: '',
        drawer: HumRahDrawer(
          mode: HumRahMode.rider,
          userName: AccountSession.instance.fullName.isEmpty
              ? 'Ahmed Khan'
              : AccountSession.instance.fullName,
          userEmail: AccountSession.instance.email.isEmpty
              ? 'ahmed.khan@example.com'
              : AccountSession.instance.email,
          onProfileTap: _profile,
          onSwitchModeTap: () => switchHumRahMode(
            context,
            HumRahMode.driver,
            riderService: _service,
          ),
          onMenuItemTap: (title) {
            if (title == 'My Rides' || title == 'Upcoming Rides') {
              _myRides();
            } else if (title == 'Find a Ride') {
              _findRide();
            } else if (title == 'Safety') {
              openRiderSafety(context);
            } else if (title == 'Settings') {
              _profile();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                HumrahSnackBar(
                  source: 'riderhome.dart:248',
                  content: Text(
                    'This feature is deferred for this frontend phase.',
                  ),
                ),
              );
            }
          },
        ),
        sheetFooter: true,
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _quickAction(
                  'alarm_clock',
                  'Scheduled',
                  () => _findRide(scheduled: true),
                ),
                _quickAction('bookmark', 'Saved Routes', _savedRoutes),
                _quickAction(
                  'clock_arrow_up',
                  'History',
                  () => _myRides(history: true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              title: 'Find a Ride',
              borderRadius: 12,
              height: 52,
              onPressed: _findRide,
            ),
          ],
        ),
        children: [
          RiderCard(
            selected: true,
            children: [
              const Text(
                'Plan your ride',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              _location('FROM', _pickup, true),
              const Divider(height: 1),
              _location('TO', _destination, false),
            ],
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          SizedBox(
            height: 274,
            child: RouteMap(
              pickupPoint: _pickup?.point,
              destinationPoint: _destination?.point,
              stopovers: const [],
              routePoints: _trip.selectedRoutePoints,
            ),
          ),
          const SizedBox(height: 12),
          riderNote(
            'Sample locations · Offline ride matching. Map tiles require internet. No live availability or fare calculation.',
          ),
          if (current.isNotEmpty)
            AppButton(
              title: 'View Current Ride',
              variant: AppButtonVariant.outlined,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RiderJourneyScreen(
                    service: _service,
                    booking: current.first,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
