import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/profilescreen.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/osmmap.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/locationfield.dart';
import 'package:fyp/Screens/Driver/driverroutestopover.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  // Scaffold ko outside widgets se control karne ke liye
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  //implementation remains
  //1. geocoding and reverse
  //2.debouncing(auto fill)
  //3.
  LatLng? currentLocation;
  LatLng? destination;
  LatLng? selectedPickup;
  String locationText = 'Getting your location...';
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();

  bool get canOfferRide {
    return pickupController.text.trim().isNotEmpty &&
        destinationController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    loadCurrentLocation();
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(
          mode: HumRahMode.driver,
          userName: 'Ahmed Khan',
          userEmail: 'ahmed.khan@example.com',
        ),
      ),
    );
  }

  void onPickupChanged(String value) {
    setState(() {
      selectedPickup = currentLocation;

      pickupController.text =
          '${currentLocation!.latitude.toStringAsFixed(5)}, '
          '${currentLocation!.longitude.toStringAsFixed(5)}';
    });
  }

  void onDestinationChanged(String value) {
    setState(() {
      // Typed text hasn't been converted to coordinates yet
      destination = null;
    });
  }

  // Fill pickup when GPS icon is pressed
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
      pickupController.text =
          '${currentLocation!.latitude.toStringAsFixed(5)}, '
          '${currentLocation!.longitude.toStringAsFixed(5)}';
    });
  }

  // Get actual phone GPS location
  Future<void> loadCurrentLocation() async {
    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();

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

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;

        setState(() {
          locationText = 'Location permission denied';
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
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

  // Save destination when map is tapped
  void selectDestination(LatLng point) {
    destinationController.text =
        '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';

    setState(() {
      destination = point;
    });
  }

  // Expand map to full screen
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

  // Simple message for screens we will build later
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Small location indicator
  Widget locationRow({
    required Color color,
    required String heading,
    required String value,
    required VoidCallback onTap,
    bool showSearch = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.circle, size: 15, color: color),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: AppColors.black),
                ),
              ],
            ),
          ),

          if (showSearch)
            const Icon(Icons.search, color: AppColors.grey, size: 20),
        ],
      ),
    );
  }

  // Quick action item
  Widget quickAction(IconData icon, String title) {
    return Expanded(
      child: InkWell(
        onTap: () {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: const Color(0xFFF8F6F2),
      drawer: HumRahDrawer(
        mode: HumRahMode.driver,
        userName: 'Ahmed Khan',
        userEmail: 'ahmed.khan@example.com',

        onProfileTap: openProfile,

        onMenuItemTap: (title) {
          showMessage('$title screen will be connected later');
        },

        onSwitchModeTap: () {
          showMessage('Switch to Rider Mode will be connected later');
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // FIXED CUSTOM NAVIGATION BAR
            HumRahTopBar(
              onMenuTap: () {
                // Scaffold ka drawer open karo
                scaffoldKey.currentState?.openDrawer();
              },

              onSafetyTap: () {
                showMessage('Safety features coming later');
              },
            ),

            // SCROLLABLE DRIVER HOME
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // DRIVER MODE INDICATOR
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

                    // CURRENT LOCATION AND DESTINATION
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
                          // PICKUP LOCATION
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

                          // DESTINATION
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

                    // CUSTOM OPENSTREETMAP WIDGET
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

                          AppButton(
                            title: 'Offer a Ride',
                            height: 52,
                            borderRadius: 12,

                            onPressed: canOfferRide
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return DriverRouteStopoversScreen(
                                            pickupText: pickupController.text
                                                .trim(),
                                            destinationText:
                                                destinationController.text
                                                    .trim(),
                                            pickupPoint: selectedPickup,
                                            destinationPoint: destination,
                                          );
                                        },
                                      ),
                                    );
                                  }
                                : () {
                                    showMessage(
                                      'Destination and Origin are required!',
                                    );
                                  },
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
