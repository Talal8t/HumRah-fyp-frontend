import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/services/humrah_api.dart';

import 'dart:async';

import 'package:fyp/services/rider_ride_service.dart';

import 'package:fyp/helpers/mode_navigation.dart';
import 'package:fyp/Screens/Driver/driver_my_rides.dart';

import 'package:flutter/material.dart';
import 'package:fyp/services/account_session.dart';
import 'package:fyp/Screens/Common/profilescreen.dart';
import 'package:fyp/Screens/Driver/driver_vehicle_seats.dart';
import 'package:fyp/Screens/Driver/driververification.dart';
import 'package:fyp/Screens/Driver/driverroutestopover.dart';
import 'package:fyp/helpers/trip_location_helper.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:fyp/widgets/locationfield.dart';
import 'package:fyp/widgets/osmmap.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  // ============================================
  // 1. VARIABLES
  // ============================================

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // GPS, geocoding, autocomplete aur routing
  // ka sara logic ab helper handle karega
  final TripLocationHelper _trip = TripLocationHelper();

  bool _isDriverVerified = false;

  // Ek waqt mein ek hi verification process
  bool _verificationInProgress = false;

  // Offer Ride par double click prevent karo
  bool _offerRideInProgress = false;

  // ============================================
  // 2. INIT STATE
  // ============================================

  @override
  void initState() {
    super.initState();
    _refreshDriverVerification();
    AccountSession.instance.addListener(_refreshAccount);

    // Screen open hote hi GPS location fetch karo
    if (const bool.fromEnvironment('HUMRAH_DEMO')) {
      _trip.selectPlace(
        MockRiderRideService.locations.first,
        LocationTarget.pickup,
      );
      _trip.selectPlace(
        MockRiderRideService.locations[3],
        LocationTarget.destination,
      );
    } else {
      unawaited(_trip.loadCurrentLocation());
    }
  }

  // ============================================
  // 3. DISPOSE
  // ============================================

  void _refreshAccount() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AccountSession.instance.removeListener(_refreshAccount);
    // Helper apne controllers, timers,
    // HTTP clients aur listeners clean karega
    _trip.dispose();

    super.dispose();
  }

  // ============================================
  // 4. REUSABLE SNACKBAR
  // ============================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driverhome.dart:103',
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================
  // 5. OPEN PROFILE
  // ============================================

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          mode: HumRahMode.driver,
          userName: AccountSession.instance.fullName.isEmpty
              ? 'Ahmed Khan'
              : AccountSession.instance.fullName,
          userEmail: AccountSession.instance.email.isEmpty
              ? 'ahmed.khan@example.com'
              : AccountSession.instance.email,

          // Driver Home ki verification status
          isDriverVerified: _isDriverVerified,

          // Profile mein verification complete ho
          // to Home ki status update karo
          onVerificationChanged: (verified) {
            if (!mounted) return;

            setState(() {
              _isDriverVerified = verified;
            });
          },
        ),
      ),
    );
  }

  // ============================================
  // 6. USE CURRENT GPS AS PICKUP
  // ============================================

  Future<void> _useGpsPickup() async {
    // Helper GPS aur reverse geocoding karega
    await _trip.useCurrentLocation();

    if (!mounted) return;

    if (_trip.lastError != null) {
      showMessage(_trip.lastError!);
    }
  }

  // ============================================
  // 7. RESOLVE DESTINATION TEXT
  // ============================================

  Future<void> _resolveDestination() async {
    final found = await _trip.resolveTypedLocation(LocationTarget.destination);

    if (!mounted) return;

    if (!found) {
      showMessage(_trip.lastError ?? 'Destination could not be found');
    }
  }

  // ============================================
  // 8. AUTOCOMPLETE SUGGESTIONS
  // ============================================

  Widget _buildSuggestions(LocationTarget target) {
    // Sirf active field ki suggestions show karo
    if (_trip.activeSearch != target) {
      return const SizedBox.shrink();
    }

    // API request chal rahi ho to loader
    if (_trip.isSearching) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.orange,
            strokeWidth: 2,
          ),
        ),
      );
    }

    // Koi suggestion nahi mili
    if (_trip.suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),

      constraints: const BoxConstraints(maxHeight: 210),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: AppColors.border),
      ),

      child: ListView.separated(
        shrinkWrap: true,

        itemCount: _trip.suggestions.length,

        separatorBuilder: (context, index) {
          return const Divider(height: 1);
        },

        itemBuilder: (context, index) {
          final place = _trip.suggestions[index];

          return ListTile(
            dense: true,

            leading: const Icon(
              Icons.location_on_outlined,
              color: AppColors.orange,
              size: 21,
            ),

            title: Text(
              place.address,

              maxLines: 2,

              overflow: TextOverflow.ellipsis,

              style: const TextStyle(fontSize: 12, color: AppColors.black),
            ),

            onTap: () {
              // Selected address aur coordinates
              // helper mein automatically save honge
              _trip.selectPlace(place, target);
            },
          );
        },
      ),
    );
  }

  // ============================================
  // 9. PICKUP AND DESTINATION CARD
  // ============================================

  Widget _buildLocationCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),

      // Helper notifyListeners call karega
      // to ye UI automatically rebuild hogi
      child: AnimatedBuilder(
        animation: _trip,

        builder: (context, child) {
          return Column(
            children: [
              // ==================================
              // PICKUP LOCATION
              // ==================================

              AppLocationField(
                label: 'PICKUP LOCATION',

                hint: 'Enter pickup location',

                controller: _trip.pickupController,

                dotColor: Colors.green,

                trailingIcon: Icons.my_location,

                // User type kare to autocomplete
                onChanged: (value) {
                  _trip.onLocationChanged(value, LocationTarget.pickup);
                },

                // GPS ko pickup location banao
                onIconPressed: () {
                  unawaited(_useGpsPickup());
                },
              ),

              // Pickup suggestions
              _buildSuggestions(LocationTarget.pickup),

              const SizedBox(height: 12),

              const Divider(height: 1),

              const SizedBox(height: 12),

              // ==================================
              // DESTINATION
              // ==================================
              AppLocationField(
                label: 'DESTINATION',

                hint: 'Where are you going?',

                controller: _trip.destinationController,

                dotColor: AppColors.orange,

                trailingIcon: Icons.search,

                // User type kare to autocomplete
                onChanged: (value) {
                  _trip.onLocationChanged(value, LocationTarget.destination);
                },

                // Search icon manually entered
                // address ko resolve karega
                onIconPressed: () {
                  unawaited(_resolveDestination());
                },
              ),

              // Destination suggestions
              _buildSuggestions(LocationTarget.destination),
            ],
          );
        },
      ),
    );
  }

  // ============================================
  // 10. REUSABLE MAP WITH ROUTE BUTTON
  // ============================================

  Widget _buildRouteMap({
    bool isFullScreen = false,
    BuildContext? fullScreenContext,
  }) {
    return AnimatedBuilder(
      animation: _trip,

      builder: (context, child) {
        return Stack(
          children: [
            // ==================================
            // MAIN OPENSTREETMAP
            // ==================================

            Positioned.fill(
              child: AppOsmMap(
                // GPS marker
                currentLocation: _trip.currentLocation,
                pickup: _trip.selectedPickup,

                // Destination marker
                destination: _trip.destination,

                // Sirf currently selected route
                // ki actual road geometry show karo
                routePoints: _trip.selectedRoutePoints,

                // Map par tap karne se
                // destination select hogi
                onDestinationSelected: (point) {
                  unawaited(_trip.selectDestinationFromMap(point));

                  // Fullscreen map se Home par wapas
                  if (isFullScreen &&
                      fullScreenContext != null &&
                      fullScreenContext.mounted) {
                    Navigator.pop(fullScreenContext);
                  }
                },

                // Map ka current location button
                onFindLocation: () {
                  unawaited(_trip.loadCurrentLocation());
                },

                // Fullscreen map mein expand disable
                onExpand: isFullScreen ? null : openFullMap,
              ),
            ),

            // ==================================
            // FLOATING ROUTE SWITCH BUTTON
            // ==================================

            // OSRM multiple routes return kare
            // tabhi route switching available hogi
            if (_trip.routes.length > 1)
              Positioned(
                right: 12,

                // Existing map controls se
                // overlap avoid karne ke liye
                bottom: 84,

                child: FloatingActionButton.small(
                  heroTag: isFullScreen ? 'fullRouteSwitch' : 'homeRouteSwitch',

                  backgroundColor: AppColors.orange,

                  foregroundColor: Colors.white,

                  elevation: 3,

                  tooltip: 'Switch alternative route',

                  onPressed: () {
                    // Helper next route select karega
                    _trip.switchToNextRoute();
                  },

                  child: const Icon(Icons.alt_route, size: 23),
                ),
              ),

            // ==================================
            // ROUTE LOADING INDICATOR
            // ==================================
            if (_trip.isLoadingRoutes)
              const Positioned(
                top: 12,
                left: 12,

                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),

                  child: Padding(
                    padding: EdgeInsets.all(10),

                    child: SizedBox(
                      height: 20,
                      width: 20,

                      child: CircularProgressIndicator(
                        color: AppColors.orange,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
              ),

            // ==================================
            // ROUTING ERROR MESSAGE
            // ==================================
            if (_trip.routeError != null)
              Positioned(
                left: 10,
                right: 10,
                top: 10,

                child: Container(
                  padding: const EdgeInsets.all(10),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(10),
                  ),

                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _trip.routeError!,
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _trip.loadRoutes,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ============================================
  // 11. OPEN FULLSCREEN MAP
  // ============================================

  void openFullMap() {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (mapContext) {
          return Scaffold(
            backgroundColor: AppColors.cream,

            appBar: AppBar(
              title: const Text('Select Destination'),

              backgroundColor: AppColors.cream,

              foregroundColor: AppColors.black,
            ),

            // Same reusable route map
            body: _buildRouteMap(
              isFullScreen: true,
              fullScreenContext: mapContext,
            ),
          );
        },
      ),
    );
  }

  // ============================================
  // 12. DRIVER MODE BADGE
  // ============================================

  Widget _buildDriverModeBadge() {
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
            'DRIVER MODE',

            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================
  // 13. VERIFICATION REQUIRED DIALOG
  // ============================================

  Future<bool> _showVerificationDialog(String actionName) async {
    final bool? result = await showDialog<bool>(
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
                  // Orange verification icon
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

                  const Text(
                    'Verification Required',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'To $actionName, please complete '
                    'your driver verification first.',

                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.grey,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Required verification details
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFEFC),

                      borderRadius: BorderRadius.circular(12),

                      border: Border.all(color: AppColors.border),
                    ),

                    child: const Row(
                      children: [
                        Icon(Icons.shield_outlined, color: AppColors.orange),

                        SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            'CNIC, driving licence, '
                            'vehicle details and '
                            'required photos',

                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.black,
                              height: 1.4,
                            ),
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

                      // VERIFY NOW BUTTON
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

                          child: const Text('Verify Now'),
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

    // Dialog dismiss hone par false
    return result == true;
  }

  // ============================================
  // 14. DRIVER VERIFICATION GUARD
  // ============================================

  Future<bool?> _refreshDriverVerification({bool showError = false}) async {
    try {
      final status = await HumrahApi.instance.request(
        'GET',
        '/api/driver-verification/status',
      ) as Map;
      final verified = status['driverVerified'] == true;
      if (mounted) setState(() => _isDriverVerified = verified);
      return verified;
    } catch (_) {
      if (mounted && showError) {
        showMessage('Unable to check driver verification. Please try again.');
      }
      return null;
    }
  }

  Future<bool> _requireDriverVerification(String actionName) async {
    // Duplicate verification screen prevent karo
    if (_verificationInProgress) {
      return false;
    }

    _verificationInProgress = true;

    try {
      final verified = await _refreshDriverVerification(showError: true);
      if (!mounted || verified == null) return false;
      if (verified) return true;
      final shouldVerify = await _showVerificationDialog(actionName);

      if (!mounted || !shouldVerify) {
        return false;
      }

      // Existing 3-step verification form
      final bool? result = await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (context) => const DriverVerificationScreen(),
        ),
      );

      if (!mounted || result != true) {
        return false;
      }

      return await _refreshDriverVerification(showError: true) == true;
    } finally {
      _verificationInProgress = false;
    }
  }

  // ============================================
  // 15. REUSABLE DRIVER TASK GUARD
  // ============================================

  Future<void> _runDriverTask({
    required String actionName,
    required VoidCallback onAllowed,
  }) async {
    final allowed = await _requireDriverVerification(actionName);

    if (!mounted || !allowed) {
      return;
    }

    onAllowed();
  }

  // ============================================
  // 16. OFFER A RIDE
  // ============================================

  Future<void> _handleOfferRide() async {
    // Repeated taps par multiple navigation na ho
    if (_offerRideInProgress) return;

    setState(() {
      _offerRideInProgress = true;
    });

    try {
      // ==================================
      // DRIVER VERIFICATION
      // ==================================

      final allowed = await _requireDriverVerification('offer a ride');

      if (!mounted || !allowed) {
        return;
      }

      // ==================================
      // PICKUP VALIDATION
      // ==================================

      final pickupReady = await _trip.resolveTypedLocation(
        LocationTarget.pickup,
      );

      if (!mounted) return;

      if (!pickupReady) {
        showMessage(_trip.lastError ?? 'Please select pickup location');

        return;
      }

      // ==================================
      // DESTINATION VALIDATION
      // ==================================

      final destinationReady = await _trip.resolveTypedLocation(
        LocationTarget.destination,
      );

      if (!mounted) return;

      if (!destinationReady) {
        showMessage(_trip.lastError ?? 'Please select destination');

        return;
      }

      // Dono resolved coordinates check karo
      final pickupPoint = _trip.selectedPickup;
      final destinationPoint = _trip.destination;

      if (pickupPoint == null || destinationPoint == null) {
        showMessage('Please select valid locations');

        return;
      }

      // ==================================
      // ROUTE STOPOVERS NAVIGATION
      // ==================================

      Navigator.push(
        context,

        MaterialPageRoute(
          builder: (context) => DriverRouteStopoversScreen(
            pickupText: _trip.pickupController.text.trim(),

            destinationText: _trip.destinationController.text.trim(),

            pickupPoint: pickupPoint,

            destinationPoint: destinationPoint,
            onContinue: (draft) {
              // Route & Stopovers complete hone par
              // next screen open karo, ride draft preserve rahega
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DriverVehicleSeatsScreen(draft: draft),
                ),
              );
            },
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _offerRideInProgress = false;
        });
      }
    }
  }

  // ============================================
  // 17. DRAWER ACTIONS
  // ============================================

  void _onDriverDrawerItem(String title) {
    final item = title.trim().toLowerCase();
    if (item == 'settings') {
      openProfile();
      return;
    }
    if (item == 'my rides' || item == 'upcoming rides') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DriverMyRidesScreen()),
      );
      return;
    }

    // Drawer se Offer Ride open
    if (item == 'offer a ride' || item == 'offer ride') {
      unawaited(_handleOfferRide());
      return;
    }

    // Future create/publish actions restricted
    if (item.startsWith('create ') || item.startsWith('publish ')) {
      unawaited(
        _runDriverTask(
          actionName: item,

          onAllowed: () {
            showMessage('$title screen will be connected later');
          },
        ),
      );

      return;
    }

    // Other actions filhal placeholders
    showMessage('$title screen will be connected later');
  }

  // ============================================
  // 18. QUICK ACTION ITEM
  // ============================================

  Widget _quickAction(IconData icon, String title) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (title == 'My Rides') {
            _onDriverDrawerItem(title);
          } else {
            showMessage('$title screen will be added later');
          }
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

  // ============================================
  // 19. QUICK ACTIONS SECTION
  // ============================================

  Widget _buildQuickActions() {
    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(top: 0),

      padding: const EdgeInsets.all(20),

      decoration: const BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Bottom sheet style handle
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

          const SizedBox(height: 20),

          const Text(
            'Quick Actions',

            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              _quickAction(Icons.directions_car_outlined, 'My Rides'),

              _quickAction(Icons.groups_outlined, 'Regular Groups'),

              _quickAction(Icons.bookmark_outline, 'Saved Routes'),
            ],
          ),

          const SizedBox(height: 30),

          // OFFER RIDE BUTTON
          AppButton(
            title: _offerRideInProgress ? 'Please wait...' : 'Offer a Ride',

            height: 52,
            borderRadius: 12,

            onPressed: () {
              if (!_offerRideInProgress) {
                unawaited(_handleOfferRide());
              }
            },
          ),
        ],
      ),
    );
  }

  // ============================================
  // 20. MAIN DRIVER HOME UI
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,

      backgroundColor: AppColors.cream,

      // ======================================
      // DRAWER
      // ======================================
      drawer: HumRahDrawer(
        mode: HumRahMode.driver,

        userName: AccountSession.instance.fullName.isEmpty
            ? 'Ahmed Khan'
            : AccountSession.instance.fullName,
        userEmail: AccountSession.instance.email.isEmpty
            ? 'ahmed.khan@example.com'
            : AccountSession.instance.email,

        onProfileTap: openProfile,

        onMenuItemTap: _onDriverDrawerItem,

        onSwitchModeTap: () {
          switchHumRahMode(context, HumRahMode.rider);
        },
      ),

      // ======================================
      // BODY
      // ======================================
      body: SafeArea(
        child: Column(
          children: [
            // FIXED TOP BAR
            HumRahTopBar(
              onMenuTap: () {
                scaffoldKey.currentState?.openDrawer();
              },

              onSafetyTap: () {
                showMessage('Safety features coming later');
              },
            ),

            // SCROLLABLE DRIVER HOME CONTENT
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    if (const bool.fromEnvironment('HUMRAH_DEMO'))
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'OFFLINE DEMO · Sample route, location, ETA and cost',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.orange,
                          ),
                        ),
                      ),

                    // DRIVER MODE BADGE
                    _buildDriverModeBadge(),

                    const SizedBox(height: 16),

                    // PICKUP / DESTINATION CARD
                    _buildLocationCard(),

                    const SizedBox(height: 16),

                    // ==================================
                    // MAP + FLOATING ROUTE BUTTON
                    // ==================================
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),

                      height: 274,

                      clipBehavior: Clip.antiAlias,

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),

                        border: Border.all(color: AppColors.border),
                      ),

                      // Map + route switching widget
                      child: _buildRouteMap(),
                    ),

                    // Available Routes cards intentionally
                    // show nahi honge

                    // QUICK ACTIONS SECTION
                    _buildQuickActions(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
