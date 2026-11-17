import 'package:flutter/material.dart';

import 'package:fyp/screens/profile/common/contact_information_screen.dart';
import 'package:fyp/screens/profile/common/personalinformationscreen.dart';
import 'package:fyp/screens/profile/common/safety_security_screen.dart';

import 'package:fyp/screens/driver/verification/driververification.dart';
import 'package:fyp/screens/driver/activity/driver_activity_ratings_screen.dart';
import 'package:fyp/screens/driver/verification/driver_documents_screen.dart';
import 'package:fyp/screens/driver/verification/driver_verification_status_screen.dart';
import 'package:fyp/screens/driver/preferences/driving_preferences_screen.dart';
import 'package:fyp/screens/driver/vehicles/my_vehicles_screen.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/drivereligibilitycard.dart';
import 'package:fyp/widgets/profileheadercard.dart';
import 'package:fyp/widgets/profilemenutile.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/drawer.dart';

class ProfileScreen extends StatefulWidget {
  final HumRahMode mode;
  final String userName;
  final String userEmail;

  // Driver Home se initial verification status aayega
  final bool isDriverVerified;

  // Verification complete ho to Driver Home ko update karo
  final ValueChanged<bool>? onVerificationChanged;

  const ProfileScreen({
    super.key,
    required this.mode,
    required this.userName,
    required this.userEmail,
    this.isDriverVerified = false,
    this.onVerificationChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Profile screen ki current verification status
  late bool _isDriverVerified;

  @override
  void initState() {
    super.initState();

    // Home se milne wali value initialize karo
    _isDriverVerified = widget.isDriverVerified;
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
      const SnackBar(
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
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
            'Complete Your Profile',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.orange,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Add missing personal information '
            'to complete your profile.',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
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
              // Mode switching baad mein connect hoga
              debugPrint('Switch Mode clicked');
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
                  const SnackBar(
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
                      userName: widget.userName,
                      userEmail: widget.userEmail,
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
                              fullName: widget.userName,
                              gender: null,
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
                              email: widget.userEmail,
                              phoneNumber: null,
                              isEmailVerified: false,
                              emergencyContactsCount: 0,
                              hasPrimaryContact: false,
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
                              builder: (context) =>
                                  const DriverActivityRatingsScreen(),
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
                      ),

                      buildMenuCard(
                        title: 'Ride Activity & Ratings',
                        subInfo: 'Ride history, completed rides and ratings',
                        icon: Icons.star_outline,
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
                              email: widget.userEmail,
                              isEmailVerified: false,
                              phoneNumber: null,
                              isPhoneVerified: false,
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),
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
