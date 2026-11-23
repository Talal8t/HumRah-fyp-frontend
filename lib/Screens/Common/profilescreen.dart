import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/services/driver_ride_session.dart';
import 'package:fyp/services/account_session.dart';
import 'package:fyp/helpers/mode_navigation.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/Screens/Rider/rider_saved_routes.dart';
import 'package:fyp/Screens/Rider/rider_my_rides.dart';

import 'package:fyp/Screens/Common/contact_information_screen.dart';
import 'package:fyp/Screens/Common/personalinformationscreen.dart';
import 'package:fyp/Screens/Common/safety_security_screen.dart';

import 'package:fyp/Screens/Driver/driververification.dart';
import 'package:fyp/Screens/Driver/driver_activity_ratings_screen.dart';
import 'package:fyp/Screens/Driver/driver_documents_screen.dart';
import 'package:fyp/Screens/Driver/driver_verification_status_screen.dart';
import 'package:fyp/Screens/Driver/driving_preferences_screen.dart';
import 'package:fyp/Screens/Driver/my_vehicles_screen.dart';

import 'package:fyp/services/humrah_api.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/drivereligibilitycard.dart';
import 'package:fyp/widgets/profileheadercard.dart';
import 'package:fyp/widgets/profilemenutile.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/drawer.dart';

class ProfileScreen extends StatefulWidget {
  final HumrahApi? api;
  final HumRahMode mode;
  final String userName;
  final String userEmail;
  final VoidCallback? onSwitchMode;
  final RiderRideService? riderService;

  // Driver Home se initial verification status aayega
  final bool isDriverVerified;

  // Verification complete ho to Driver Home ko update karo
  final ValueChanged<bool>? onVerificationChanged;

  final VoidCallback? onLogout;

  const ProfileScreen({
    super.key,
    required this.mode,
    this.api,
    required this.userName,
    required this.userEmail,
    this.isDriverVerified = false,
    this.onSwitchMode,
    this.riderService,
    this.onVerificationChanged,
    this.onLogout,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Profile screen ki current verification status
  late bool _isDriverVerified;
  final AccountSession _account = AccountSession.instance;
  void _refreshAccount() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _account.removeListener(_refreshAccount);
    super.dispose();
  }

  HumrahApi get _api => widget.api ?? HumrahApi.instance;

  @override
  void initState() {
    super.initState();

    // Home se milne wali value initialize karo
    _isDriverVerified = widget.isDriverVerified;
    _account.initialize(widget.userName, widget.userEmail);
    _account.addListener(_refreshAccount);
    if (_api.isLoggedIn) _loadProfile();
  }

  // ============================================
  // VERIFICATION STATUS UPDATE
  // ============================================

  void _updateVerificationStatus() {
    if (!mounted) return;

    setState(() {
      // Offline demo form successfully complete hui
      _isDriverVerified = true;
    });

    // Parent Driver Home ka status bhi update karo
    widget.onVerificationChanged?.call(true);

    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'profilescreen.dart:106',
        content: Text('Driver verification completed (Offline Demo)'),
      ),
    );
  }

  // ============================================
  // COMPLETE DRIVER VERIFICATION
  // ============================================

  Future<void> _completeVerification() async {
    // Already complete ho to form dobara mat kholo
    if (_isDriverVerified) return;

    // Existing 3-step form open karo
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const DriverVerificationScreen()),
    );

    if (!mounted) return;

    // Sirf successful completion par status update karo
    if (result == true) {
      _updateVerificationStatus();
    }
  }

  // ============================================
  // DRIVER VERIFICATION STATUS SCREEN
  // ============================================

  Future<void> _openVerificationStatus() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (statusContext) {
          return DriverVerificationStatusScreen(
            isVerified: _isDriverVerified,

            // Status screen mein bhi verification CTA chalega
            onCompleteVerificationTap: () async {
              if (_isDriverVerified) return;

              // Status screen se verification form kholo
              final bool? result = await Navigator.push<bool>(
                statusContext,
                MaterialPageRoute(
                  builder: (context) => const DriverVerificationScreen(),
                ),
              );

              if (!mounted || result != true) return;

              // Profile aur Driver Home update karo
              _updateVerificationStatus();

              // Purani status screen close karo
              // Updated Profile screen show hogi
              if (statusContext.mounted) {
                Navigator.pop(statusContext);
              }
            },
          );
        },
      ),
    );
  }

  // ============================================
  // DRIVER ELIGIBILITY CARD BUTTON
  // ============================================

  void _handleEligibilityTap() {
    if (!_isDriverVerified) {
      // Incomplete ho to verification form kholo
      _completeVerification();
    } else {
      // Complete ho to verification status show karo
      _openVerificationStatus();
    }
  }

  // ============================================
  // REUSABLE PROFILE MENU CARD
  // ============================================

  Widget buildMenuCard({
    required String title,
    required String subInfo,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ProfileMenuTile(
        title: title,
        subInfo: subInfo,
        icon: icon,
        onTap:
            onTap ??
            () {
              debugPrint('$title clicked');
            },
      ),
    );
  }

  // ============================================
  // RIDER SUMMARY CARD
  // ============================================

  Widget buildRiderSummaryCard() {
    final missing = [
      if (_account.fullName.trim().isEmpty) 'Name',
      if (_account.email.trim().isEmpty) 'Email',
      if (_account.gender == null || _account.gender!.isEmpty) 'Gender',
      if (_account.phoneNumber == null || _account.phoneNumber!.isEmpty)
        'Phone number',
      if (_account.emergencyContacts.isEmpty) 'Emergency contact',
    ];
    final completion = (5 - missing.length) * 20;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Completion',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          SizedBox(height: 12),

          Text(
            '$completion% Complete',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.orange,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 8),

          Text(
            missing.isEmpty
                ? 'Your profile is complete.'
                : 'Missing: ${missing.join(' · ')}',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
  // ============================================
  // Logut
  // ============================================

  Future<void> _loadProfile() async {
    try {
      final data = await _api.request('GET', '/api/profile/me');
      if (!mounted || !_api.isLoggedIn) return;
      final profile = Map<String, dynamic>.from(data as Map);
      _account.loadProfile(profile);
      setState(() => _isDriverVerified = profile['driverVerified'] == true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'profilescreen.dart:286',
          content: Text(
            error is ApiException ? error.message : 'Unable to load profile.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmLogout() async {
    // Pehle check karo ke Login screen ki navigation connected hai.
    if (widget.onLogout == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'profilescreen.dart:300',
          content: Text('Logout navigation is not configured.'),
        ),
      );
      return;
    }

    // User se logout ki confirmation lo.
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from HumRah?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    // Cancel karne par koi action nahi hoga.
    if (confirmed != true || !mounted) return;

    // Existing JWT token clear karo.
    try {
      await _api.logout();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'profilescreen.dart:340',
          content: Text('Could not clear saved login. Please retry.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    _account.clear();
    DriverRideSession.instance.clear();
    MockRiderRideService.instance.clear();
    IisRiderRideService.instance.clear();

    // Parent screen Login par navigate karegi.
    widget.onLogout!.call();
  }

  // ============================================
  // MAIN PROFILE SCREEN
  // ============================================

  @override
  Widget build(BuildContext context) {
    // Rider aur Driver ke liye same ProfileScreen
    final bool isDriver = widget.mode == HumRahMode.driver;

    return Scaffold(
      backgroundColor: AppColors.cream,

      // ============================================
      // STICKY SWITCH MODE BUTTON
      // ============================================
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () {
              if (widget.onSwitchMode != null) {
                widget.onSwitchMode!();
              } else {
                switchHumRahMode(
                  context,
                  isDriver ? HumRahMode.rider : HumRahMode.driver,
                  riderService: widget.riderService,
                );
              }
            },

            icon: const Icon(Icons.swap_horiz, color: Colors.white),

            label: Text(
              isDriver ? 'Switch to Rider Mode' : 'Switch to Driver Mode',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),

      // ============================================
      // MAIN CONTENT
      // ============================================
      body: SafeArea(
        child: Column(
          children: [
            // EXISTING HUMRAH HEADER
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: true,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  HumrahSnackBar(
                    source: 'profilescreen.dart:430',
                    content: Text('Safety screen will be connected later'),
                  ),
                );
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ====================================
                    // PROFILE TITLE
                    // ====================================

                    const Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ====================================
                    // COMMON PROFILE HEADER
                    // ====================================
                    Profileheadercard(
                      userName: _account.fullName,
                      userEmail: _account.email,
                      mode: widget.mode,
                    ),

                    const SizedBox(height: 16),

                    // ====================================
                    // DRIVER ELIGIBILITY
                    // ====================================
                    if (isDriver)
                      DriverEligibilityCard(
                        // Latest verification status
                        isVerified: _isDriverVerified,

                        // Sirf existing card ka CTA use hoga
                        // Duplicate button nahi banayenge
                        onViewVerification: _handleEligibilityTap,
                      )
                    else
                      buildRiderSummaryCard(),

                    const SizedBox(height: 24),

                    // ====================================
                    // ACCOUNT SETTINGS
                    // ====================================
                    const Text(
                      'Account settings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ====================================
                    // COMMON PROFILE CARDS
                    // ====================================
                    buildMenuCard(
                      title: 'Personal Information',
                      subInfo: 'Full legal name and gender',
                      icon: Icons.person_outline,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PersonalInformationScreen(
                              fullName: _account.fullName,
                              gender: _account.gender,
                              onChanged: _account.updatePersonal,
                              api: _api,
                            ),
                          ),
                        );
                      },
                    ),

                    buildMenuCard(
                      title: 'Contact Information',
                      subInfo: 'Email, phone and emergency contacts',
                      icon: Icons.contact_phone_outlined,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ContactInformationScreen(
                              email: _account.email,
                              phoneNumber: _account.phoneNumber,
                              isEmailVerified: _account.isEmailVerified,
                              isPhoneVerified: _account.isPhoneVerified,
                              initialEmergencyContacts:
                                  _account.emergencyContacts,
                              onChanged: _account.updateContact,
                            ),
                          ),
                        );
                      },
                    ),

                    // ====================================
                    // DRIVER SPECIFIC CARDS
                    // ====================================
                    if (isDriver) ...[
                      buildMenuCard(
                        title: 'Driver Verification',
                        subInfo: 'Identity and verification status',
                        icon: Icons.verified_user_outlined,
                        onTap: _openVerificationStatus,
                      ),

                      buildMenuCard(
                        title: 'My Vehicles',
                        subInfo: 'Registered vehicles and management',
                        icon: Icons.directions_car_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MyVehiclesScreen(),
                            ),
                          );
                        },
                      ),

                      buildMenuCard(
                        title: 'Documents & Licenses',
                        subInfo: 'CNIC, license and vehicle documents',
                        icon: Icons.description_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const DriverDocumentsScreen(),
                            ),
                          );
                        },
                      ),

                      buildMenuCard(
                        title: 'Driving Preferences',
                        subInfo: 'Detour and luggage preferences',
                        icon: Icons.tune_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const DrivingPreferencesScreen(),
                            ),
                          );
                        },
                      ),

                      buildMenuCard(
                        title: 'Driver Activity & Ratings',
                        subInfo: 'Completed rides and rider feedback',
                        icon: Icons.star_outline,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DriverActivityRatingsScreen(
                                driverRides:
                                    DriverRideSession.instance.historyData,
                              ),
                            ),
                          );
                        },
                      ),
                    ],

                    // ====================================
                    // RIDER SPECIFIC CARDS
                    // ====================================
                    if (!isDriver) ...[
                      buildMenuCard(
                        title: 'Rider Preferences',
                        subInfo: 'Manage your ride preferences',
                        icon: Icons.tune,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RiderPreferencesScreen(
                              service:
                                  widget.riderService ??
                                  IisRiderRideService.instance,
                            ),
                          ),
                        ),
                      ),

                      buildMenuCard(
                        title: 'Ride Activity & Ratings',
                        subInfo: 'Ride history, completed rides and ratings',
                        icon: Icons.star_outline,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RiderActivityScreen(
                              service:
                                  widget.riderService ??
                                  IisRiderRideService.instance,
                            ),
                          ),
                        ),
                      ),
                    ],

                    // ====================================
                    // COMMON SAFETY & SECURITY
                    // ====================================
                    buildMenuCard(
                      title: 'Safety & Security',
                      subInfo: 'Account security and safety settings',
                      icon: Icons.shield_outlined,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SafetySecurityScreen(
                              email: _account.email,
                              isEmailVerified: _account.isEmailVerified,
                              phoneNumber: _account.phoneNumber,
                              isPhoneVerified: _account.isPhoneVerified,
                              initialEmergencyContacts:
                                  _account.emergencyContacts,
                              onEmergencyContactsChanged:
                                  _account.updateEmergencyContacts,
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // ====================================
                    // COMMON LOGOUT - RIDER AUR DRIVER
                    // ====================================
                    const SizedBox(height: 10),

                    buildMenuCard(
                      title: 'Logout',
                      subInfo: 'Sign out of your HumRah account',
                      icon: Icons.logout,
                      onTap: _confirmLogout,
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
