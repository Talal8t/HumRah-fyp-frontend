import 'dart:async';
import 'dart:typed_data';

import 'package:fyp/Screens/Common/notifications_screen.dart';
import 'package:fyp/Screens/Rider/ridermytrips.dart';
import 'package:fyp/services/mode_service.dart';
import 'package:fyp/Screens/Driver/driverhome.dart';
import 'package:flutter/material.dart';
import 'package:fyp/widgets/notification_badge.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fyp/Screens/Common/conversations_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/Screens/Common/saved_routes_screen.dart';
import 'package:fyp/Screens/Common/regular_groups_screen.dart';
import 'package:fyp/Screens/Common/safety_centre_screen.dart';
import 'package:fyp/Screens/Common/saved_locations_screen.dart';
import 'package:fyp/models/location_result.dart';
import 'package:fyp/models/route_result.dart';
import 'package:fyp/models/user_profile.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/services/location_service.dart';
import 'package:fyp/services/routing_service.dart';

import 'package:fyp/theme/app_colors.dart';

import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:fyp/widgets/locationfield.dart';
import 'package:fyp/widgets/osmmap.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/location_suggestions.dart';

import 'package:fyp/Screens/Common/profilescreen.dart';

import 'ridertripplan.dart';

class RiderHomeScreen extends StatefulWidget {
  const RiderHomeScreen({super.key});

  @override
  State<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends State<RiderHomeScreen> {
  // Saved screens dobara open hone se roko
  bool openingSavedRoutes = false;
  // ============================================
  // BACKEND SERVICES
  // ============================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  late final locationService = LocationService(protectedApi: protectedApi);

  late final routingService = RoutingService(protectedApi: protectedApi);
  late final modeService = ModeService(protectedApi: protectedApi);

  bool isSwitchingMode = false;
  // =====================================
  // SWITCH TO DRIVER MODE
  // =====================================

  Future<void> switchToDriverMode() async {
    if (isSwitchingMode || openingSavedRoutes) {
      return;
    }
    setState(() {
      isSwitchingMode = true;
    });

    try {
      // Backend mein Driver mode save karo
      await modeService.updateMode('Driver');

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(builder: (_) => const DriverHomeScreen()),

        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e is StateError
            ? e.message.toString()
            : 'Mode change could not be confirmed.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSwitchingMode = false;
        });
      }
    }
  }

  Future<void> openSavedRoutes() async {
    if (!mounted || openingSavedRoutes || isSwitchingMode) {
      return;
    }

    openingSavedRoutes = true;

    try {
      FocusScope.of(context).unfocus();

      final id = await session.getSessionId();

      if (!mounted || id == null || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Rider Mode mein Saved Routes open karo
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const SavedRoutesScreen(isDriver: false),
        ),
      );
    } catch (_) {
      if (mounted) {
        showMessage('Unable to open saved routes.');
      }
    } finally {
      openingSavedRoutes = false;
    }
  }

  Future<void> openSavedPlaces() async {
    if (!mounted || openingSavedRoutes || isSwitchingMode) {
      return;
    }

    openingSavedRoutes = true;

    try {
      FocusScope.of(context).unfocus();

      final id = await session.getSessionId();

      if (!mounted || id == null || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(builder: (_) => const SavedLocationsScreen()),
      );
    } catch (_) {
      if (mounted) {
        showMessage('Unable to open saved places.');
      }
    } finally {
      openingSavedRoutes = false;
    }
  }
  // ============================================
  // PROFILE STATE
  // ============================================

  UserProfile? _profile;

  Uint8List? _drawerPhotoBytes;

  bool _isProfileLoading = false;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // ============================================
  // LOCATION STATE
  // ============================================

  LatLng? currentLocation;

  LatLng? selectedPickup;

  LatLng? destination;

  LatLng? _mapFocus;

  bool isLoadingLocation = false;

  String locationText = 'Getting your location...';

  final pickupController = TextEditingController();

  final destinationController = TextEditingController();

  final FocusNode _destinationFocus = FocusNode();

  // Purane location responses ignore karne ke liye
  int _pickupVersion = 0;

  int _destinationVersion = 0;

  // ============================================
  // LOCATION SEARCH STATE
  // ============================================

  List<LocationResult> _locationResults = [];

  bool _isSearching = false;

  String? _searchError;

  // true = pickup
  // false = destination
  // null = search closed
  bool? _searchPickup;

  Timer? _searchTimer;

  int _searchVersion = 0;

  // ============================================
  // ROUTE PREVIEW STATE
  // ============================================

  List<RouteOption> previewRoutes = [];

  bool isLoadingRoute = false;

  String? routeError;

  int _routeVersion = 0;

  bool isOpeningTripPlan = false;

  // ============================================
  // INITIALIZATION
  // ============================================

  @override
  void initState() {
    super.initState();

    loadProfile();

    loadCurrentLocation();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();

    _searchVersion++;

    _routeVersion++;

    _destinationFocus.dispose();

    pickupController.dispose();

    destinationController.dispose();

    api.close();

    super.dispose();
  }

  // ============================================
  // PROFILE GETTERS
  // ============================================

  String get userName {
    if (_isProfileLoading) {
      return 'Loading...';
    }

    return _profile?.fullName ?? 'Profile unavailable';
  }

  String get userContact {
    if (_isProfileLoading) {
      return 'Loading profile...';
    }

    return _profile?.email ?? _profile?.phoneNumber ?? 'Contact not added';
  }

  bool get canFindRide {
    return pickupController.text.trim().isNotEmpty &&
        destinationController.text.trim().isNotEmpty &&
        selectedPickup != null &&
        destination != null;
  }

  // ============================================
  // SHOW MESSAGE
  // ============================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================
  // LOAD PROFILE
  // ============================================

  Future<void> loadProfile() async {
    if (!mounted || _isProfileLoading) return;

    setState(() {
      _isProfileLoading = true;
    });

    try {
      // Actual backend profile retrieve karo
      final result = await profileService.getMyProfile();

      if (!mounted) return;

      setState(() {
        _profile = result;
      });

      await loadDrawerPhoto();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _profile = null;

        _drawerPhotoBytes = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isProfileLoading = false;
        });
      }
    }
  }

  // ============================================
  // LOAD PROFILE PHOTO
  // ============================================

  Future<void> loadDrawerPhoto() async {
    try {
      final sessionId = await session.getSessionId();

      if (sessionId == null) return;

      final bytes = await profileService.getProfilePhoto();

      // Session change hone par old photo use mat karo
      if (await session.getSessionId() != sessionId) {
        return;
      }

      if (!mounted) return;

      setState(() {
        _drawerPhotoBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _drawerPhotoBytes = null;
      });
    }
  }

  // ============================================
  // OPEN PROFILE SCREEN
  // ============================================

  Future<void> openProfile() async {
    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          mode: HumRahMode.rider,

          userName: userName,

          userEmail: userContact,

          isDriverVerified: _profile?.driverVerified ?? false,
        ),
      ),
    );

    if (mounted) {
      await loadProfile();
    }
  }

  // ============================================
  // SEARCH LOCATIONS
  // ============================================

  void _startLocationSearch(String value, {required bool isPickup}) {
    _searchTimer?.cancel();

    final version = ++_searchVersion;

    final query = value.trim();

    // Backend minimum 2 characters require karta hai
    if (query.length < 2) {
      _closeLocationSearch();

      return;
    }

    setState(() {
      _searchPickup = isPickup;

      _locationResults = [];

      _isSearching = query.length <= 100;

      _searchError = query.length > 100
          ? 'Search must not exceed 100 characters.'
          : null;
    });

    if (query.length > 100) return;

    // Typing complete hone ke 400ms baad API call
    _searchTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final results = await locationService.searchLocations(query);

        // Purana search result ignore karo
        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _locationResults = results;

          _isSearching = false;
        });
      } catch (e) {
        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _isSearching = false;

          _searchError = e is StateError
              ? e.message.toString()
              : 'Unable to search locations.';
        });
      }
    });
  }

  // ============================================
  // CLOSE LOCATION SEARCH
  // ============================================

  void _closeLocationSearch() {
    _searchTimer?.cancel();

    _searchVersion++;

    if (!mounted) return;

    setState(() {
      _searchPickup = null;

      _locationResults = [];

      _isSearching = false;

      _searchError = null;
    });
  }

  // ============================================
  // PICKUP TEXT CHANGED
  // ============================================

  void onPickupChanged(String value) {
    _pickupVersion++;

    setState(() {
      selectedPickup = null;
    });

    // Old route remove karo
    loadRoutePreview();

    _startLocationSearch(value, isPickup: true);
  }

  // ============================================
  // DESTINATION TEXT CHANGED
  // ============================================

  void onDestinationChanged(String value) {
    _destinationVersion++;

    setState(() {
      destination = null;
    });

    loadRoutePreview();

    _startLocationSearch(value, isPickup: false);
  }

  // ============================================
  // LOCATION FIELD TAP
  // ============================================

  void _onLocationFieldTap({required bool isPickup}) {
    if (_searchPickup != null && _searchPickup != isPickup) {
      _closeLocationSearch();
    }

    final controller = isPickup ? pickupController : destinationController;

    final point = isPickup ? selectedPickup : destination;

    if (point == null &&
        controller.text.trim().length >= 2 &&
        _searchPickup != isPickup) {
      _startLocationSearch(controller.text, isPickup: isPickup);
    }
  }

  // ============================================
  // SELECT SEARCH RESULT
  // ============================================

  void _selectLocationResult(LocationResult location) {
    final isPickup = _searchPickup;

    if (isPickup == null) return;

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    setState(() {
      if (isPickup) {
        _pickupVersion++;

        pickupController.text = location.name;

        selectedPickup = location.point;
      } else {
        _destinationVersion++;

        destinationController.text = location.name;

        destination = location.point;
      }

      _mapFocus = location.point;
    });

    // Dono points selected hain to route calculate karo
    loadRoutePreview();
  }

  // ============================================
  // FORMAT COORDINATES
  // ============================================

  String _formatCoordinates(LatLng point) {
    return '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';
  }

  // ============================================
  // REVERSE GEOCODING
  // ============================================

  Future<void> _loadLocationName(
    LatLng point, {
    required bool isPickup,
    required int version,
  }) async {
    try {
      // Coordinates se nearby place name hasil karo
      final result = await locationService.reverseGeocode(point);

      if (!mounted) return;

      final currentVersion = isPickup ? _pickupVersion : _destinationVersion;

      if (version != currentVersion) return;

      if (result == null) return;

      setState(() {
        final name = 'Near ${result.name}';

        if (isPickup) {
          pickupController.text = name;
        } else {
          destinationController.text = name;
        }

        // Original selected coordinates unchanged rahengi
      });
    } catch (_) {
      if (!mounted) return;

      final currentVersion = isPickup ? _pickupVersion : _destinationVersion;

      if (version != currentVersion) return;

      showMessage('Location name unavailable. Coordinates retained.');
    }
  }

  // ============================================
  // GET DEVICE GPS LOCATION
  // ============================================

  Future<void> loadCurrentLocation() async {
    if (!mounted || isLoadingLocation) return;

    setState(() {
      isLoadingLocation = true;

      locationText = 'Getting your location...';
    });

    try {
      final enabled = await Geolocator.isLocationServiceEnabled();

      if (!mounted) return;

      if (!enabled) {
        setState(() {
          currentLocation = null;

          locationText = 'Please enable GPS.';
        });

        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!mounted) return;

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          currentLocation = null;

          locationText = 'Location permission denied.';
        });

        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        currentLocation = LatLng(position.latitude, position.longitude);

        locationText = _formatCoordinates(currentLocation!);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        currentLocation = null;

        locationText = 'Unable to get current location.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingLocation = false;
        });
      }
    }
  }

  // ============================================
  // USE GPS AS PICKUP
  // ============================================

  Future<void> useCurrentLocation() async {
    if (isLoadingLocation) {
      showMessage('Getting your location...');

      return;
    }

    final version = ++_pickupVersion;

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    // Fresh GPS location hasil karo
    await loadCurrentLocation();

    if (!mounted || version != _pickupVersion) {
      return;
    }

    if (currentLocation == null) {
      showMessage(locationText);

      return;
    }

    final point = currentLocation!;

    setState(() {
      selectedPickup = point;

      pickupController.text = _formatCoordinates(point);

      _mapFocus = point;
    });

    loadRoutePreview();

    await _loadLocationName(point, isPickup: true, version: version);
  }

  // ============================================
  // SELECT DESTINATION FROM MAP
  // ============================================

  Future<void> selectDestination(LatLng point) async {
    final version = ++_destinationVersion;

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    setState(() {
      destination = point;

      destinationController.text = _formatCoordinates(point);

      _mapFocus = point;
    });

    loadRoutePreview();

    await _loadLocationName(point, isPickup: false, version: version);
  }

  // ============================================
  // FIND CURRENT LOCATION ON MAP
  // ============================================

  Future<void> _findMapLocation() async {
    if (isLoadingLocation) return;

    await loadCurrentLocation();

    if (!mounted) return;

    if (currentLocation != null) {
      setState(() {
        _mapFocus = currentLocation;
      });
    } else {
      showMessage(locationText);
    }
  }

  // ============================================
  // LOAD RIDER REFERENCE ROUTE
  // ============================================

  Future<void> loadRoutePreview() async {
    if (!mounted) return;

    final version = ++_routeVersion;

    final pickup = selectedPickup;

    final dropOff = destination;

    setState(() {
      previewRoutes = [];

      routeError = null;

      isLoadingRoute = pickup != null && dropOff != null;
    });

    if (pickup == null || dropOff == null) {
      return;
    }

    try {
      // Rider ko sirf reference route chahiye
      final result = await routingService.getRoutes(
        pickup: pickup,

        destination: dropOff,

        includeAlternatives: false,
      );

      if (!mounted || version != _routeVersion) {
        return;
      }

      if (result.routes.isEmpty) {
        throw StateError('No suitable route found.');
      }

      setState(() {
        previewRoutes = result.routes;

        isLoadingRoute = false;
      });
    } catch (e) {
      if (!mounted || version != _routeVersion) {
        return;
      }

      setState(() {
        isLoadingRoute = false;

        routeError = e is StateError
            ? e.message.toString()
            : 'Unable to calculate route.';
      });
    }
  }

  // ============================================
  // OPEN FULL SCREEN MAP
  // ============================================

  Future<void> openFullMap() async {
    if (isLoadingRoute) {
      showMessage('Calculating your route...');

      return;
    }

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    // Expanded map se selected destination return hogi
    final point = await Navigator.push<LatLng>(
      context,

      MaterialPageRoute(
        builder: (mapContext) {
          return StatefulBuilder(
            builder: (context, setMapState) {
              return Scaffold(
                appBar: AppBar(title: const Text('Select Destination')),

                body: AppOsmMap(
                  currentLocation: currentLocation,

                  pickupPoint: selectedPickup,

                  destination: destination,

                  focusPoint: _mapFocus,

                  routes: previewRoutes,

                  selectedRouteIndex: 0,

                  onDestinationSelected: (point) {
                    Navigator.pop(mapContext, point);
                  },

                  onFindLocation: () async {
                    await _findMapLocation();

                    if (!mapContext.mounted || !context.mounted) {
                      return;
                    }

                    setMapState(() {});
                  },
                ),
              );
            },
          );
        },
      ),
    );

    if (!mounted || point == null) return;

    await selectDestination(point);
  }

  // ============================================
  // FIND A RIDE
  // ============================================

  Future<void> _handleFindRide() async {
    if (isOpeningTripPlan) return;

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    // Pickup aur destination validate karo
    if (!canFindRide) {
      showMessage('Please select pickup and destination locations.');

      return;
    }

    if (isLoadingRoute) {
      showMessage('Calculating your route...');

      return;
    }

    if (previewRoutes.isEmpty || routeError != null) {
      showMessage('Please calculate a valid route first.');

      return;
    }

    // Duplicate navigation prevent karo
    setState(() {
      isOpeningTripPlan = true;
    });

    final pickupText = pickupController.text.trim();
    final destinationText = destinationController.text.trim();
    final pickupPoint = selectedPickup!;
    final destinationPoint = destination!;
    final routes = List<RouteOption>.from(previewRoutes);

    try {
      // Trip planning ko current authenticated session se bind karo.
      final id = await session.getSessionId();
      if (!mounted) return;
      if (id == null || ModalRoute.of(context)?.isCurrent != true) return;

      await Navigator.push(
        context,

        MaterialPageRoute(
          builder: (_) => RiderTripPlanScreen(
            pickupText: pickupText,
            destinationText: destinationText,
            pickupPoint: pickupPoint,
            destinationPoint: destinationPoint,
            previewRoutes: routes,
            expectedSessionId: id,
          ),
        ),
      );
    } catch (_) {
      if (mounted) showMessage('Unable to open trip planning.');
    } finally {
      if (mounted) {
        setState(() {
          isOpeningTripPlan = false;
        });
      }
    }
  }

  // ============================================
  // DRAWER ACTIONS
  // ============================================
  // Dono modes aik hi shared Groups screen use karenge.
  Future<void> openRegularGroups() async {
    if (!mounted ||
        openingSavedRoutes ||
        isSwitchingMode ||
        isOpeningTripPlan) {
      return;
    }
    openingSavedRoutes = true;
    try {
      _closeLocationSearch();
      FocusScope.of(context).unfocus();
      final id = await session.getSessionId();
      if (!mounted || id == null || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => RegularGroupsScreen(expectedSessionId: id),
        ),
      );
    } catch (_) {
      if (mounted) showMessage('Unable to open regular groups.');
    } finally {
      openingSavedRoutes = false;
    }
  }

  // Safety Centre ke liye same navigation aur session checks.
  Future<void> openSafetyCentre() async {
    if (!mounted ||
        openingSavedRoutes ||
        isSwitchingMode ||
        isOpeningTripPlan) {
      return;
    }
    openingSavedRoutes = true;
    try {
      _closeLocationSearch();
      FocusScope.of(context).unfocus();
      final id = await session.getSessionId();
      if (!mounted || id == null || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SafetyCentreScreen(expectedSessionId: id),
        ),
      );
    } catch (_) {
      if (mounted) showMessage('Unable to open Safety Centre.');
    } finally {
      openingSavedRoutes = false;
    }
  }

  void _onRiderDrawerItem(String title) {
    final item = title.trim().toLowerCase();
    if (item == 'safety') {
      openSafetyCentre();
      return;
    }
    if (item == 'regular groups') {
      openRegularGroups();
      return;
    }

    if (title.trim().toLowerCase() == 'saved routes') {
      openSavedRoutes();
      return;
    }

    if (title.trim().toLowerCase() == 'saved places') {
      openSavedPlaces();
      return;
    }

    // Find a Ride
    if (item == 'find a ride' || item == 'find ride') {
      _handleFindRide();
      return;
    }

    // Rider ke saved trips, requests aur bookings
    if (item == 'my trips') {
      openMyTrips();
      return;
    }
    if (title == 'Notifications') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotificationsScreen()),
      );

      return;
    }
    if (item == 'messages') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ConversationsScreen()),
      );

      return;
    }
    // Remaining screens baad mein connect hongi
    showMessage('$title screen will be connected later.');
  }
  // =====================================
  // OPEN MY TRIPS SCREEN
  // =====================================

  void openMyTrips() {
    Navigator.push(
      context,

      MaterialPageRoute(builder: (_) => const RiderMyTripsScreen()),
    );
  }
  // ============================================
  // QUICK ACTION WIDGET
  // ============================================

  Widget quickAction(IconData icon, String title, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        // Callback available ho to screen open karo
        onTap:
            onTap ??
            () {
              if (title == 'Saved Routes') {
                openSavedRoutes();
                return;
              }
            },

        child: Column(
          children: [
            Icon(icon, color: AppColors.orange, size: 30),

            const SizedBox(height: 8),

            Text(
              title,
              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // RIDER MODE LABEL
  // ============================================

  Widget buildModeLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(30),

        border: Border.all(color: AppColors.border),
      ),

      child: const Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(Icons.circle, color: AppColors.orange, size: 9),

          SizedBox(width: 8),

          Text(
            'RIDER MODE',

            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================
  // PICKUP AND DESTINATION CARD
  // ============================================

  Widget buildLocationCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),

      child: Column(
        children: [
          AppLocationField(
            label: 'PICKUP LOCATION',

            hint: 'Enter pickup location',

            controller: pickupController,

            dotColor: Colors.green,

            trailingIcon: Icons.my_location,

            onChanged: onPickupChanged,

            onTap: () {
              _onLocationFieldTap(isPickup: true);
            },

            onIconPressed: useCurrentLocation,
          ),

          const SizedBox(height: 8),

          const Divider(height: 1),

          const SizedBox(height: 8),

          AppLocationField(
            label: 'DESTINATION',

            hint: 'Where are you going?',

            controller: destinationController,

            dotColor: AppColors.orange,

            trailingIcon: Icons.search,

            focusNode: _destinationFocus,

            onChanged: onDestinationChanged,

            onTap: () {
              _onLocationFieldTap(isPickup: false);
            },

            onIconPressed: () {
              _destinationFocus.requestFocus();

              _onLocationFieldTap(isPickup: false);
            },
          ),
        ],
      ),
    );
  }

  // ============================================
  // MAP WIDGET
  // ============================================

  Widget buildMap() {
    return Container(
      width: double.infinity,

      margin: const EdgeInsets.symmetric(horizontal: 20),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: AppColors.border),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

        child: Stack(
          fit: StackFit.expand,

          children: [
            // Existing offline MapLibre map
            AppOsmMap(
              currentLocation: currentLocation,

              pickupPoint: selectedPickup,

              destination: destination,

              focusPoint: _mapFocus,

              routes: previewRoutes,

              selectedRouteIndex: 0,

              onDestinationSelected: selectDestination,

              onFindLocation: _findMapLocation,

              onExpand: openFullMap,
            ),

            // Location search suggestions
            if (_searchPickup != null)
              Positioned.fill(
                child: LocationSuggestions(
                  locations: _locationResults,

                  isLoading: _isSearching,

                  errorMessage: _searchError,

                  title: _searchPickup == true
                      ? 'Pickup suggestions'
                      : 'Destination suggestions',

                  onSelected: _selectLocationResult,

                  onClose: () {
                    _closeLocationSearch();

                    FocusScope.of(context).unfocus();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // ROUTE DISTANCE AND DURATION
  // ============================================

  Widget buildRoutePreview() {
    if (isLoadingRoute) {
      return const Padding(
        padding: EdgeInsets.all(12),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            SizedBox(
              width: 18,

              height: 18,

              child: CircularProgressIndicator(
                strokeWidth: 2,

                color: AppColors.orange,
              ),
            ),

            SizedBox(width: 10),

            Text('Calculating route...'),
          ],
        ),
      );
    }

    if (routeError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),

        child: Row(
          children: [
            Expanded(
              child: Text(
                routeError!,

                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),

            TextButton(onPressed: loadRoutePreview, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (previewRoutes.isEmpty) {
      return const SizedBox.shrink();
    }

    final route = previewRoutes.first;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: AppColors.border),
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,

        children: [
          Row(
            children: [
              const Icon(Icons.route, color: AppColors.orange),

              const SizedBox(width: 8),

              Text(
                '${route.distanceKm.toStringAsFixed(1)} km',

                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),

          Row(
            children: [
              const Icon(Icons.access_time, color: AppColors.orange),

              const SizedBox(width: 8),

              Text(
                '${route.durationMinutes.round()} min',

                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================
  // BOTTOM QUICK ACTIONS PANEL
  // ============================================

  Widget buildBottomPanel() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

      decoration: const BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),

          topRight: Radius.circular(24),
        ),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Center(
            child: Container(
              width: 44,

              height: 4,

              decoration: BoxDecoration(
                color: AppColors.border,

                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Quick Actions',

            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              quickAction(
                Icons.directions_car_outlined,
                'My Trips',
                onTap: openMyTrips,
              ),

              quickAction(
                Icons.groups_outlined,
                'Regular Groups',
                onTap: openRegularGroups,
              ),

              quickAction(Icons.bookmark_outline, 'Saved Routes'),
            ],
          ),

          const SizedBox(height: 18),

          AppButton(
            title: 'Find a Ride',

            height: 52,

            borderRadius: 12,

            onPressed: isOpeningTripPlan ? null : _handleFindRide,
          ),
        ],
      ),
    );
  }

  // ============================================
  // MAIN RIDER HOME SCREEN
  // ============================================

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      key: scaffoldKey,

      backgroundColor: AppColors.cream,

      resizeToAvoidBottomInset: true,

      // Rider mode drawer
      drawer: HumRahDrawer(
        mode: HumRahMode.rider,

        profilePhoto: _drawerPhotoBytes,

        userName: userName,

        userEmail: userContact,

        onProfileTap: openProfile,

        onMenuItemTap: _onRiderDrawerItem,

        onSwitchModeTap: switchToDriverMode,
      ),

      body: AbsorbPointer(
        absorbing: isSwitchingMode,
        child: SafeArea(
          child: Column(
            children: [
              // Existing HumRah topbar
              HumRahTopBar(
                trailingAction: const NotificationBadge(showBell: true),
                onMenuTap: () {
                  if (_profile == null) {
                    loadProfile();
                  }

                  scaffoldKey.currentState?.openDrawer();
                },

                onSafetyTap: openSafetyCentre,
              ),

              const SizedBox(height: 12),

              buildModeLabel(),

              const SizedBox(height: 12),

              buildLocationCard(),

              const SizedBox(height: 14),

              // Remaining screen space map ko do
              Expanded(child: buildMap()),

              // Keyboard open ho to extra panel hide karo
              if (!isKeyboardOpen && _searchPickup == null) buildRoutePreview(),

              if (!isKeyboardOpen) ...[
                const SizedBox(height: 12),

                buildBottomPanel(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
