import 'dart:typed_data';

import 'package:fyp/services/mode_service.dart';
import 'package:fyp/Screens/Rider/riderhome.dart';
import 'package:flutter/material.dart';
import 'package:fyp/widgets/notification_badge.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/Screens/Driver/drivermyrides.dart';
import 'package:fyp/Screens/Common/saved_locations_screen.dart';

import 'dart:async';

import 'package:fyp/Screens/Common/saved_routes_screen.dart';
import 'package:fyp/Screens/Common/regular_groups_screen.dart';
import 'package:fyp/Screens/Common/safety_centre_screen.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/Screens/Common/notifications_screen.dart';
import 'package:fyp/models/route_result.dart';
import 'package:fyp/services/routing_service.dart';
import 'package:fyp/models/location_result.dart';
import 'package:fyp/services/location_service.dart';
import 'package:fyp/widgets/location_suggestions.dart';
import 'package:fyp/Screens/Common/profilescreen.dart';
import 'package:fyp/Screens/Common/conversations_screen.dart';
import 'package:fyp/Screens/Driver/driverroutestopover.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:fyp/widgets/locationfield.dart';
import 'package:fyp/widgets/osmmap.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/models/user_profile.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  // ============================================
  // BACKEND SERVICES
  // ============================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);
  // Backend location search ke liye service
  late final locationService = LocationService(protectedApi: protectedApi);
  late final modeService = ModeService(protectedApi: protectedApi);

  bool isSwitchingMode = false;
  // Backend se received location suggestions
  List<LocationResult> _locationResults = [];

  // Search request ka loading status
  bool _isSearching = false;

  // Search API error message
  String? _searchError;
  late final routingService = RoutingService(protectedApi: protectedApi);

  List<RouteOption> previewRoutes = [];

  bool isLoadingRoute = false;

  String? routeError;

  int _routeVersion = 0;

  // true = pickup search
  // false = destination search
  // null = suggestions band hain
  bool? _searchPickup;

  // Typing ke baad delayed API request
  Timer? _searchTimer;

  // Purane search responses ignore karne ke liye
  int _searchVersion = 0;

  // Purane reverse-geocoding responses ignore karo
  int _pickupVersion = 0;
  int _destinationVersion = 0;

  // Selected location par map camera move karna
  LatLng? _mapFocus;
  bool openingSavedRoutes = false;
  // Destination search icon se keyboard open karna
  final FocusNode _destinationFocus = FocusNode();
  // =====================================
  // SWITCH TO RIDER MODE
  // =====================================

  Future<void> switchToRiderMode() async {
    // Duplicate requests prevent karo
    if (isSwitchingMode) return;

    setState(() {
      isSwitchingMode = true;
    });

    try {
      // Pehle database mein mode update karo
      await modeService.updateMode('Rider');

      if (!mounted) return;

      // Purani Driver screens navigation se remove karo
      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(builder: (_) => const RiderHomeScreen()),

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
  // ============================================
  // PROFILE STATE
  // ============================================

  // Drawer mein display hone wali profile photo
  Uint8List? _drawerPhotoBytes;

  // Backend se received actual user profile
  UserProfile? _profile;

  // Profile loading status
  bool _isProfileLoading = false;

  // Duplicate driver actions prevent karo
  bool _driverActionInProgress = false;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // ============================================
  // LOCATION STATE
  // ============================================

  LatLng? currentLocation;

  LatLng? selectedPickup;

  LatLng? destination;

  String locationText = 'Getting your location...';

  final pickupController = TextEditingController();

  final destinationController = TextEditingController();

  // ============================================
  // DRIVER ELIGIBILITY GETTERS
  // ============================================

  // Backend se actual verification status lo
  bool get _isDriverVerified {
    return _profile?.driverVerified ?? false;
  }

  // Backend se complete ride publishing eligibility lo
  bool get _canPublishRide {
    return _profile?.driverEligibility?.canPublishRide ?? false;
  }

  // Sirf text nahi, actual coordinates bhi required hain
  bool get canOfferRide {
    return pickupController.text.trim().isNotEmpty &&
        destinationController.text.trim().isNotEmpty &&
        selectedPickup != null &&
        destination != null;
  }

  Future<void> loadRoutePreview() async {
    if (!mounted) return;

    // Har routing request ki separate version
    final version = ++_routeVersion;

    final pickup = selectedPickup;
    final dropOff = destination;

    setState(() {
      // Purani route immediately remove karo
      previewRoutes = [];

      routeError = null;

      isLoadingRoute = pickup != null && dropOff != null;
    });

    // Dono actual coordinates required hain
    if (pickup == null || dropOff == null) {
      return;
    }

    try {
      final result = await routingService.getRoutes(
        pickup: pickup,

        destination: dropOff,

        includeAlternatives: true,
      );

      // Purana API response ignore karo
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
    } on StateError catch (e) {
      if (!mounted || version != _routeVersion) {
        return;
      }

      setState(() {
        isLoadingRoute = false;

        routeError = e.message;
      });
    } catch (e) {
      if (!mounted || version != _routeVersion) {
        return;
      }

      setState(() {
        isLoadingRoute = false;

        routeError = 'Unable to calculate route. Please try again.';
      });
    }
  }

  Future<void> openSavedRoutes() async {
    if (!mounted || openingSavedRoutes) return;

    openingSavedRoutes = true;

    try {
      _closeLocationSearch();

      FocusScope.of(context).unfocus();

      final sessionService = SessionService();

      final expectedSessionId = await sessionService.getSessionId();

      if (!mounted || expectedSessionId == null) {
        return;
      }

      // Saved Routes screen open karo
      final selected = await Navigator.push<Map<String, dynamic>>(
        context,

        MaterialPageRoute<Map<String, dynamic>>(
          builder: (_) => const SavedRoutesScreen(isDriver: true),
        ),
      );

      // User ne koi route select nahi ki
      if (!mounted || selected == null) return;

      final currentSessionId = await sessionService.getSessionId();

      if (!mounted) return;

      if (currentSessionId != expectedSessionId ||
          selected['expectedSessionId'] != expectedSessionId) {
        showMessage('Session changed. Please select your route again.');

        return;
      }

      // Selected route ki values retrieve karo
      final pickupText = selected['pickupText'];

      final destinationText = selected['destinationText'];

      final pickup = selected['pickupPoint'];

      final destination = selected['destinationPoint'];

      final stops = selected['stopovers'];

      if (pickupText is! String ||
          destinationText is! String ||
          pickup is! LatLng ||
          destination is! LatLng ||
          stops is! List<Stopover> ||
          stops.length > 5) {
        showMessage('Invalid saved route.');
        return;
      }

      // =====================================
      // EXISTING DRIVER ELIGIBILITY CHECK
      // =====================================

      await _runDriverTask(
        onAllowed: () async {
          // Eligibility check ke baad session dobara verify karo
          final id = await sessionService.getSessionId();

          if (!mounted ||
              id != expectedSessionId ||
              ModalRoute.of(context)?.isCurrent != true) {
            return;
          }

          // Existing driver route planning screen
          await Navigator.push<bool>(
            context,

            MaterialPageRoute<bool>(
              settings: const RouteSettings(name: '/driver/create-route'),

              builder: (_) => DriverRouteStopoversScreen(
                pickupText: pickupText,

                destinationText: destinationText,

                pickupPoint: pickup,

                destinationPoint: destination,

                initialStopovers: stops,

                expectedSessionId: expectedSessionId,
              ),
            ),
          );
        },
      );
    } catch (_) {
      if (mounted) {
        showMessage('Unable to open saved route.');
      }
    } finally {
      openingSavedRoutes = false;
    }
  }

  void _startLocationSearch(String value, {required bool isPickup}) {
    // Pehle scheduled search cancel karo
    _searchTimer?.cancel();

    // Har new search ki unique version
    final int version = ++_searchVersion;

    final query = value.trim();

    // Backend minimum 2 characters require karta hai
    if (query.length < 2) {
      _closeLocationSearch();
      return;
    }

    setState(() {
      // Pickup ya destination identify karo
      _searchPickup = isPickup;

      _locationResults = [];

      _isSearching = query.length <= 100;

      _searchError = query.length > 100
          ? 'Search must not exceed 100 characters.'
          : null;
    });

    if (query.length > 100) return;

    // User typing band kare to 400ms baad search karo
    _searchTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        // Actual backend location search
        final results = await locationService.searchLocations(query);

        // Purana response ho to ignore karo
        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _locationResults = results;

          _isSearching = false;
        });
      } on StateError catch (e) {
        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _searchError = e.message;

          _isSearching = false;
        });
      } catch (e) {
        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _searchError = 'Unable to search locations.';

          _isSearching = false;
        });
      }
    });
  }

  Future<void> openMyRides() async {
    await Navigator.push(
      context,

      MaterialPageRoute(builder: (_) => const DriverMyRidesScreen()),
    );
  }

  void _closeLocationSearch() {
    // Pending search timer cancel karo
    _searchTimer?.cancel();

    // Already running API responses invalid karo
    _searchVersion++;

    if (!mounted) return;

    setState(() {
      _searchPickup = null;

      _locationResults = [];

      _isSearching = false;

      _searchError = null;
    });
  }

  // Saved Places screen open karo
  Future<void> openSavedPlaces() async {
    if (!mounted ||
        openingSavedRoutes ||
        isSwitchingMode ||
        _driverActionInProgress) {
      return;
    }

    // Saved screens ki duplicate navigation prevent karo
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
  // LOAD USER PROFILE
  // ============================================

  Future<void> loadProfile({bool includePhoto = true}) async {
    // Duplicate API requests prevent karo
    if (!mounted || _isProfileLoading) return;

    setState(() {
      _isProfileLoading = true;
    });

    try {
      // Backend se actual profile retrieve karo
      final result = await profileService.getMyProfile();

      if (!mounted) return;

      setState(() {
        _profile = result;
      });

      // Sirf zaroorat hone par profile photo retrieve karo
      if (includePhoto) {
        await loadDrawerPhoto();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        // API fail ho to purani eligibility use mat karo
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
  // USER NAME AND CONTACT
  // ============================================

  String get userName {
    if (_isProfileLoading) {
      return 'Loading...';
    }

    if (_profile == null) {
      return 'Profile unavailable';
    }

    return _profile?.fullName ?? 'Name not added';
  }

  // Email available na ho to phone number show karo
  String get userContact {
    if (_isProfileLoading) {
      return 'Loading profile...';
    }

    if (_profile == null) {
      return 'Reopen menu to retry';
    }

    return _profile?.email ?? _profile?.phoneNumber ?? 'Contact not added';
  }

  // ============================================
  // INITIALIZATION
  // ============================================

  @override
  void initState() {
    super.initState();

    // Actual user profile load karo
    loadProfile();

    // Device ki current GPS location hasil karo
    loadCurrentLocation();
  }

  // ============================================
  // LOAD DRAWER PROFILE PHOTO
  // ============================================

  Future<void> loadDrawerPhoto() async {
    if (!mounted) return;

    try {
      // Current session ID hasil karo
      final sessionId = await session.getSessionId();

      if (sessionId == null) {
        return;
      }

      // Backend se profile image retrieve karo
      final bytes = await profileService.getProfilePhoto();

      // Session change ho gaya ho to purani image use mat karo
      if (await session.getSessionId() != sessionId) {
        return;
      }

      if (!mounted) return;

      setState(() {
        _drawerPhotoBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      // Image unavailable ho to drawer initials show karega
      setState(() {
        _drawerPhotoBytes = null;
      });
    }
  }

  // ============================================
  // DISPOSE RESOURCES
  // ============================================

  @override
  void dispose() {
    _routeVersion++;
    // Pending search timer cancel karo
    _searchTimer?.cancel();

    // FocusNode ke resources release karo
    _destinationFocus.dispose();

    pickupController.dispose();

    destinationController.dispose();

    // HTTP client close karo
    api.close();

    super.dispose();
  }

  // ============================================
  // PROFILE NAVIGATION
  // ============================================

  Future<void> openProfile() async {
    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          mode: HumRahMode.driver,

          // Actual backend information pass karo
          userName: userName,

          userEmail: userContact,

          isDriverVerified: _isDriverVerified,
        ),
      ),
    );

    if (!mounted) return;

    // Profile se wapas aane par updated data retrieve karo
    await loadProfile();
  }

  // ============================================
  // LOCATION FUNCTIONS
  // ============================================

  void onPickupChanged(String value) {
    _pickupVersion++;

    setState(() {
      selectedPickup = null;
    });

    // Pickup text change hua hai, purani route remove karo
    loadRoutePreview();

    // Actual pickup locations search karo
    _startLocationSearch(value, isPickup: true);
  }

  void onDestinationChanged(String value) {
    _destinationVersion++;

    setState(() {
      destination = null;
    });

    // Destination change hui hai, purani route remove karo
    loadRoutePreview();

    // Actual destination locations search karo
    _startLocationSearch(value, isPickup: false);
  }

  void _onLocationFieldTap({required bool isPickup}) {
    // Doosre field ki suggestions open hain to close karo
    if (_searchPickup != null && _searchPickup != isPickup) {
      _closeLocationSearch();
    }

    final controller = isPickup ? pickupController : destinationController;

    final point = isPickup ? selectedPickup : destination;

    // Unselected text ho to suggestions dobara load karo
    if (point == null &&
        controller.text.trim().length >= 2 &&
        _searchPickup != isPickup) {
      _startLocationSearch(controller.text, isPickup: isPickup);
    }
  }

  void _selectLocationResult(LocationResult location) {
    // Identify karo pickup ya destination select hui hai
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

    // Dono locations selected hain to route calculate karo
    loadRoutePreview();
  }

  // Location name available na ho to coordinates show karo
  String _formatCoordinates(LatLng point) {
    return '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';
  }

  Future<void> _loadLocationName(
    LatLng point, {
    required bool isPickup,
    required int version,
  }) async {
    try {
      // Backend se nearest named location hasil karo
      final result = await locationService.reverseGeocode(point);

      if (!mounted) return;

      // Check karo ke user location change to nahi kar chuka
      final currentVersion = isPickup ? _pickupVersion : _destinationVersion;

      if (version != currentVersion) return;

      // Nearby named location available nahi hai
      // Existing coordinate text preserve karo
      if (result == null) return;

      setState(() {
        // Reverse geocoding nearest place ka naam deti hai
        final locationName = 'Near ${result.name}';

        if (isPickup) {
          pickupController.text = locationName;
        } else {
          destinationController.text = locationName;
        }

        // Actual selected coordinates change nahi karni
      });
    } on StateError catch (e) {
      if (!mounted) return;

      final currentVersion = isPickup ? _pickupVersion : _destinationVersion;

      if (version != currentVersion) return;

      showMessage(e.message);
    } catch (e) {
      if (!mounted) return;

      final currentVersion = isPickup ? _pickupVersion : _destinationVersion;

      if (version != currentVersion) return;

      showMessage('Location name unavailable. Coordinates retained.');
    }
  }

  // ============================================
  // USE CURRENT GPS LOCATION
  // ============================================
  Future<void> useCurrentLocation() async {
    final int version = ++_pickupVersion;

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    if (currentLocation == null) {
      await loadCurrentLocation();
    }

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

    // Actual GPS pickup se route calculate karo
    loadRoutePreview();

    // Nearby location ka naam retrieve karo
    await _loadLocationName(point, isPickup: true, version: version);
  }

  // ============================================
  // GET CURRENT GPS LOCATION
  // ============================================

  Future<void> loadCurrentLocation() async {
    try {
      // Check karo device GPS enabled hai
      final bool enabled = await Geolocator.isLocationServiceEnabled();

      if (!mounted) return;

      if (!enabled) {
        setState(() {
          locationText = 'Please enable GPS';
        });

        return;
      }

      // Location permission check karo
      LocationPermission permission = await Geolocator.checkPermission();

      // Permission nahi hai to request karo
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!mounted) return;

      // User ne location permission deny kar di
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          locationText = 'Location permission denied';
        });

        return;
      }

      // Device se current GPS position hasil karo
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        // Latitude aur longitude store karo
        currentLocation = LatLng(position.latitude, position.longitude);

        locationText =
            '${position.latitude.toStringAsFixed(5)}, '
            '${position.longitude.toStringAsFixed(5)}';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        locationText = 'Unable to get current location';
      });
    }
  }

  // ============================================
  // SELECT DESTINATION FROM MAP
  // ============================================

  Future<void> selectDestination(LatLng point) async {
    final int version = ++_destinationVersion;

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    setState(() {
      // Map se actual destination select karo
      destination = point;

      destinationController.text = _formatCoordinates(point);

      _mapFocus = point;
    });

    // Route calculate karo
    loadRoutePreview();

    // Selected coordinates ka nearby name retrieve karo
    await _loadLocationName(point, isPickup: false, version: version);
  }

  Future<void> _findMapLocation() async {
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
  // FULL SCREEN MAP
  // ============================================

  void openFullMap() {
    // Adhoori route ke saath expanded map open na karo
    if (isLoadingRoute) {
      showMessage('Calculating your route...');
      return;
    }

    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    Navigator.push(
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

                  // Expanded map mein bhi actual routes
                  routes: previewRoutes,

                  selectedRouteIndex: 0,

                  onFindLocation: () async {
                    await _findMapLocation();

                    if (!mapContext.mounted) return;

                    setMapState(() {});
                  },

                  onDestinationSelected: (point) {
                    if (!mounted) return;

                    // New destination save karo
                    selectDestination(point);

                    Navigator.pop(mapContext);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ============================================
  // SNACKBAR MESSAGE
  // ============================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================
  // BACKEND REQUIREMENT LABELS
  // ============================================

  // Backend ke requirement codes ko readable text mein badlo
  String _getRequirementLabel(String requirement) {
    switch (requirement) {
      case 'DriverVerification':
        return 'Complete driver verification';

      case 'VerifiedVehicle':
        return 'Add an eligible verified vehicle';

      case 'EmergencyContact':
        return 'Add an emergency contact';

      default:
        return requirement;
    }
  }

  // ============================================
  // DRIVER ELIGIBILITY REQUIRED DIALOG
  // ============================================

  Future<void> _showEligibilityDialog(DriverEligibility eligibility) async {
    final bool? openSettings = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.cream,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(22),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  // Orange shield icon
                  Container(
                    width: 68,

                    height: 68,

                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE8DB),

                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: const Icon(
                      Icons.verified_user_outlined,

                      size: 36,

                      color: AppColors.orange,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Dialog heading
                  const Text(
                    'Driver Eligibility Required',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 21,

                      fontWeight: FontWeight.bold,

                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Please complete the following '
                    'requirements before offering a ride.',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 13,

                      color: AppColors.grey,

                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Actual missing requirements card
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFEFC),

                      borderRadius: BorderRadius.circular(12),

                      border: Border.all(color: AppColors.border),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // Fallback message
                        if (eligibility.missingRequirements.isEmpty)
                          const Text(
                            'Please review your driver '
                            'eligibility.',
                          ),

                        // Backend ki actual missing requirements
                        for (final requirement
                            in eligibility.missingRequirements)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline,

                                  color: AppColors.orange,

                                  size: 18,
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Text(
                                    _getRequirementLabel(requirement),

                                    style: const TextStyle(
                                      fontSize: 13,

                                      color: AppColors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      // NOT NOW BUTTON
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },

                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.black,

                            side: const BorderSide(color: AppColors.border),

                            padding: const EdgeInsets.symmetric(vertical: 13),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),

                          child: const Text('Not Now'),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // OPEN PROFILE BUTTON
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, true);
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,

                            foregroundColor: Colors.white,

                            elevation: 0,

                            padding: const EdgeInsets.symmetric(vertical: 13),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),

                          child: const Text('Open Profile'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    // User requirements complete karne ke liye profile kholo
    if (openSettings == true) {
      await openProfile();
    }
  }

  // ============================================
  // COMPLETE DRIVER ELIGIBILITY GUARD
  // ============================================

  Future<bool> _requireDriverEligibility() async {
    // Agar profile request already chal rahi hai to action roko
    if (_isProfileLoading) {
      showMessage('Please wait while your profile loads.');
      return false;
    }

    // Fresh profile retrieve karo
    // Profile photo dobara download nahi karni
    await loadProfile(includePhoto: false);

    if (!mounted) return false;

    // Backend unavailable ho to navigation block karo
    if (_profile == null) {
      showMessage(
        'Unable to check driver eligibility. '
        'Please try again.',
      );

      return false;
    }

    // Actual backend eligibility object hasil karo
    final eligibility = _profile?.driverEligibility;

    // Rider mode mein driver eligibility null ho sakti hai
    if (eligibility == null) {
      showMessage(
        'Driver eligibility unavailable. '
        'Please check your mode.',
      );

      return false;
    }

    // Backend ne ride publishing allow ki hai
    if (_canPublishRide) {
      return true;
    }

    // Incomplete requirements user ko dikhao
    await _showEligibilityDialog(eligibility);

    // Requirements complete karke dobara Offer Ride press karo
    return false;
  }

  // ============================================
  // GENERIC GUARDED DRIVER ACTION
  // ============================================

  Future<void> _runDriverTask({
    required Future<void> Function() onAllowed,
  }) async {
    // Multiple button clicks prevent karo
    if (_driverActionInProgress) {
      return;
    }

    // Profile already load ho rahi hai
    if (_isProfileLoading) {
      showMessage('Please wait while your profile loads.');

      return;
    }

    _driverActionInProgress = true;

    try {
      // Actual backend eligibility validate karo
      final bool allowed = await _requireDriverEligibility();

      if (!mounted || !allowed) return;

      // Eligibility complete ho to actual action execute karo
      await onAllowed();
    } finally {
      // Action complete ya cancel ho to guard reset karo
      _driverActionInProgress = false;
    }
  }

  // ============================================
  // OFFER A RIDE ACTION
  // ============================================

  Future<void> _handleOfferRide() async {
    _closeLocationSearch();

    FocusScope.of(context).unfocus();

    await _runDriverTask(
      onAllowed: () async {
        // Pickup aur destination validate karo
        if (!canOfferRide) {
          showMessage('Please select valid pickup and destination locations.');
          return;
        }

        // Route calculation complete honi chahiye
        if (isLoadingRoute) {
          showMessage('Calculating your route...');
          return;
        }

        // Valid route required hai
        if (previewRoutes.isEmpty || routeError != null) {
          showMessage('Please calculate a valid route first.');
          return;
        }

        await Navigator.push(
          context,
          MaterialPageRoute(
            // Publish hone ke baad Home par return karne ke liye
            settings: const RouteSettings(name: '/driver/create-route'),

            builder: (_) => DriverRouteStopoversScreen(
              pickupText: pickupController.text.trim(),
              destinationText: destinationController.text.trim(),
              pickupPoint: selectedPickup!,
              destinationPoint: destination!,
            ),
          ),
        );
      },
    );
  }

  // ============================================
  // DRAWER ACTIONS
  // ============================================

  // Dono modes aik hi shared Groups screen use karenge.
  Future<void> openRegularGroups() async {
    if (!mounted ||
        openingSavedRoutes ||
        isSwitchingMode ||
        _driverActionInProgress) {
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
        _driverActionInProgress) {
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

  void _onDriverDrawerItem(String title) {
    final item = title.trim().toLowerCase();
    if (item == 'safety') {
      openSafetyCentre();
      return;
    }
    if (item == 'regular groups') {
      openRegularGroups();
      return;
    }

    if (item == 'saved routes') {
      openSavedRoutes();
      return;
    }

    if (item == 'saved places') {
      openSavedPlaces();
      return;
    }
    if (item == 'my rides') {
      openMyRides();
      return;
    }
    // Drawer ka Offer Ride bhi same eligibility guard use karega
    if (item == 'offer a ride' || item == 'offer ride') {
      _handleOfferRide();

      return;
    }

    // Future Create aur Publish actions bhi restricted hain
    if (item.startsWith('create ') || item.startsWith('publish ')) {
      _runDriverTask(
        onAllowed: () async {
          showMessage('$title screen will be connected later');
        },
      );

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

    // Normal browsing aur settings accessible rahengi
    showMessage('$title screen will be connected later');
  }

  // ============================================
  // QUICK ACTION WIDGET
  // ============================================

  Widget quickAction(IconData icon, String title) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (title == 'Regular Groups') {
            openRegularGroups();
            return;
          }

          if (title == 'My Rides') {
            openMyRides();
            return;
          }

          // Saved Routes screen open karo
          if (title == 'Saved Routes') {
            openSavedRoutes();
            return;
          }

          showMessage('$title screen will be added later');
        },

        child: Column(
          children: [
            Icon(icon, size: 30, color: AppColors.orange),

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

  Widget buildRoutePreview() {
    // Route calculate ho rahi hai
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

    // Route calculation error
    if (routeError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),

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

    // Abhi koi route available nahi
    if (previewRoutes.isEmpty) {
      return const SizedBox.shrink();
    }

    // First OSRM route preview ke liye use karo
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
          // Actual road distance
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

          // Actual estimated duration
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
  // DRIVER HOME UI
  // ============================================

  @override
  Widget build(BuildContext context) {
    // Keyboard open hai ya nahi
    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.cream,

      resizeToAvoidBottomInset: true,

      // ==========================================
      // DRAWER
      // ==========================================
      drawer: HumRahDrawer(
        mode: HumRahMode.driver,
        profilePhoto: _drawerPhotoBytes,
        userName: userName,
        userEmail: userContact,

        onProfileTap: openProfile,
        onMenuItemTap: _onDriverDrawerItem,

        onSwitchModeTap: switchToRiderMode,
      ),

      body: SafeArea(
        child: Column(
          children: [
            // ======================================
            // FIXED TOPBAR
            // ======================================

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

            // ======================================
            // DRIVER MODE BADGE
            // ======================================
            Container(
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
                    'DRIVER MODE',

                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ======================================
            // FIXED PICKUP AND DESTINATION CARD
            // ======================================
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),

              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),

                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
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
                      // Destination field ka keyboard open karo
                      _destinationFocus.requestFocus();

                      _onLocationFieldTap(isPickup: false);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ======================================
            // FLEXIBLE MAP
            // ======================================

            // Map remaining screen space automatically lega
            Expanded(
              child: Container(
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
                      // Actual Native MapLibre map
                      AppOsmMap(
                        currentLocation: currentLocation,

                        pickupPoint: selectedPickup,

                        destination: destination,

                        focusPoint: _mapFocus,

                        // Actual OSRM routes
                        routes: previewRoutes,

                        // Driver Home par first route selected hogi
                        selectedRouteIndex: 0,

                        onDestinationSelected: selectDestination,

                        onFindLocation: _findMapLocation,

                        onExpand: openFullMap,
                      ),

                      // Active search ke waqt map ke upar
                      // suggestions display karo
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
              ),
            ),
            // Actual route distance aur duration
            if (!isKeyboardOpen && _searchPickup == null) buildRoutePreview(),
            // ======================================
            // FIXED BOTTOM QUICK ACTIONS PANEL
            // ======================================

            // Keyboard open ho to bottom panel hide karo
            // Taake location typing ke waqt overflow na ho
            if (!isKeyboardOpen) ...[
              const SizedBox(height: 12),

              Container(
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
                    // Existing decorative handle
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

                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Existing quick action widgets reuse karo
                    Row(
                      children: [
                        quickAction(Icons.directions_car_outlined, 'My Rides'),

                        quickAction(Icons.groups_outlined, 'Regular Groups'),

                        quickAction(Icons.bookmark_outline, 'Saved Routes'),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Backend eligibility guard unchanged hai
                    AppButton(
                      title: 'Offer a Ride',
                      height: 52,
                      borderRadius: 12,
                      onPressed: _handleOfferRide,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
