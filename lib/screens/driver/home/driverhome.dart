import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/screens/profile/profilescreen.dart';
import 'package:fyp/screens/driver/verification/driververification.dart';
import 'package:fyp/screens/driver/home/driverroutestopover.dart';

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
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  LatLng? currentLocation;
  LatLng? selectedPickup;
  LatLng? destination;

  String locationText = 'Getting your location...';

  final pickupController = TextEditingController();
  final destinationController = TextEditingController();

  // Filhal offline demo verification status hai
  bool _isDriverVerified = false;

  // Ek waqt mein ek hi verification process start ho
  bool _verificationInProgress = false;

  bool get canOfferRide {
    return pickupController.text.trim().isNotEmpty &&
        destinationController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();

    // Screen open hote hi current GPS location lo
    loadCurrentLocation();
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    super.dispose();
  }

  // ============================================
  // PROFILE NAVIGATION
  // ============================================

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          mode: HumRahMode.driver,
          userName: 'Ahmed Khan',
          userEmail: 'ahmed.khan@example.com',

          // Current Home verification status
          isDriverVerified: _isDriverVerified,

          // Profile mein verification complete hone par
          // Driver Home ka status update karo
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
  // LOCATION FUNCTIONS
  // ============================================

  void onPickupChanged(String value) {
    setState(() {
      // Manual typing par purana GPS point clear karo
      selectedPickup = null;
    });
  }

  void onDestinationChanged(String value) {
    setState(() {
      // Manual text ki coordinates abhi available nahi
      destination = null;
    });
  }

  Future<void> useCurrentLocation() async {
    if (currentLocation == null) {
      await loadCurrentLocation();
    }

    if (!mounted) return;

    if (currentLocation == null) {
      showMessage(locationText);
      return;
    }

    setState(() {
      // GPS location ko pickup set karo
      selectedPickup = currentLocation;

      pickupController.text =
          '${currentLocation!.latitude.toStringAsFixed(5)}, '
          '${currentLocation!.longitude.toStringAsFixed(5)}';
    });
  }

  Future<void> loadCurrentLocation() async {
    try {
      final bool enabled = await Geolocator.isLocationServiceEnabled();

      if (!mounted) return;

      if (!enabled) {
        setState(() {
          locationText = 'Please enable GPS';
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
          locationText = 'Location permission denied';
        });
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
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

  void selectDestination(LatLng point) {
    destinationController.text =
        '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';

    setState(() {
      destination = point;
    });
  }

  void openFullMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (mapContext) {
          return Scaffold(
            appBar: AppBar(title: const Text('Select Destination')),
            body: AppOsmMap(
              currentLocation: currentLocation,
              destination: destination,
              onFindLocation: loadCurrentLocation,
              onDestinationSelected: (point) {
                selectDestination(point);
                Navigator.pop(mapContext);
              },
            ),
          );
        },
      ),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================
  // VERIFICATION REQUIRED DIALOG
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

    // Cancel ya dialog dismiss hone par false
    return result == true;
  }

  // ============================================
  // REUSABLE DRIVER VERIFICATION GUARD
  // ============================================

  Future<bool> _requireDriverVerification(String actionName) async {
    // Driver already verified hai
    if (_isDriverVerified) {
      return true;
    }

    // Duplicate verification process na kholo
    if (_verificationInProgress) {
      return false;
    }

    _verificationInProgress = true;

    try {
      // Unverified driver ko dialog dikhao
      final bool shouldVerify = await _showVerificationDialog(actionName);

      if (!mounted || !shouldVerify) {
        return false;
      }

      // Existing three-step verification screen kholo
      final bool? verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => const DriverVerificationScreen(),
        ),
      );

      if (!mounted || verified != true) {
        return false;
      }

      // Offline demo form successfully complete hui
      setState(() {
        _isDriverVerified = true;
      });

      return true;
    } finally {
      _verificationInProgress = false;
    }
  }

  // ============================================
  // GENERIC GUARDED DRIVER ACTION
  // ============================================

  Future<void> _runDriverTask({
    required String actionName,
    required VoidCallback onAllowed,
  }) async {
    // Pehle verification check karo
    final bool allowed = await _requireDriverVerification(actionName);

    if (!mounted || !allowed) return;

    // Verification successful ho to actual action
    onAllowed();
  }

  // ============================================
  // OFFER A RIDE ACTION
  // ============================================

  Future<void> _handleOfferRide() async {
    await _runDriverTask(
      actionName: 'offer a ride',

      onAllowed: () {
        // Driver verified hai, ab locations check karo
        if (!canOfferRide) {
          showMessage('Pickup and destination are required!');
          return;
        }

        // Original Route Stopovers screen kholo
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DriverRouteStopoversScreen(
              pickupText: pickupController.text.trim(),
              destinationText: destinationController.text.trim(),
              pickupPoint: selectedPickup,
              destinationPoint: destination,
            ),
          ),
        );
      },
    );
  }

  // ============================================
  // DRAWER ACTIONS
  // ============================================

  void _onDriverDrawerItem(String title) {
    final item = title.trim().toLowerCase();

    // Driver drawer ka Offer Ride bhi guarded hai
    if (item == 'offer a ride' || item == 'offer ride') {
      _handleOfferRide();
      return;
    }

    // Future Create / Publish actions restricted hain
    if (item.startsWith('create ') || item.startsWith('publish ')) {
      _runDriverTask(
        actionName: item,
        onAllowed: () {
          showMessage('$title screen will be connected later');
        },
      );
      return;
    }

    // Browsing, settings aur profile accessible rahenge
    showMessage('$title screen will be connected later');
  }

  // ============================================
  // QUICK ACTION WIDGET
  // ============================================

  Widget quickAction(IconData icon, String title) {
    return Expanded(
      child: InkWell(
        onTap: () {
          // Ye abhi sirf browsing placeholders hain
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

  // ============================================
  // DRIVER HOME UI
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.cream,

      drawer: HumRahDrawer(
        mode: HumRahMode.driver,
        userName: 'Ahmed Khan',
        userEmail: 'ahmed.khan@example.com',

        onProfileTap: openProfile,
        onMenuItemTap: _onDriverDrawerItem,

        onSwitchModeTap: () {
          showMessage('Switch to Rider Mode will be connected later');
        },
      ),

      body: SafeArea(
        child: Column(
          children: [
            // FIXED HUMRAH TOPBAR
            HumRahTopBar(
              onMenuTap: () {
                scaffoldKey.currentState?.openDrawer();
              },
              onSafetyTap: () {
                showMessage('Safety features coming later');
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // DRIVER MODE BADGE
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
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
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // PICKUP & DESTINATION CARD
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(16),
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
                            onIconPressed: useCurrentLocation,
                          ),

                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),

                          AppLocationField(
                            label: 'DESTINATION',
                            hint: 'Where are you going?',
                            controller: destinationController,
                            dotColor: AppColors.orange,
                            trailingIcon: Icons.search,
                            onChanged: onDestinationChanged,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // EXISTING OPENSTREETMAP WIDGET
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      height: 274,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: AppOsmMap(
                        key: ValueKey(currentLocation?.toString() ?? 'initial'),
                        currentLocation: currentLocation,
                        destination: destination,
                        onDestinationSelected: selectDestination,
                        onFindLocation: loadCurrentLocation,
                        onExpand: openFullMap,
                      ),
                    ),

                    // QUICK ACTIONS SECTION
                    Container(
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
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            children: [
                              quickAction(
                                Icons.directions_car_outlined,
                                'My Rides',
                              ),
                              quickAction(
                                Icons.groups_outlined,
                                'Regular Groups',
                              ),
                              quickAction(
                                Icons.bookmark_outline,
                                'Saved Routes',
                              ),
                            ],
                          ),

                          const SizedBox(height: 30),

                          // VERIFIED DRIVER ONLY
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
