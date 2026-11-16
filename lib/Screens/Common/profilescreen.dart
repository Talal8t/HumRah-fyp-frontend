import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/contact_information_screen.dart';
import 'package:fyp/Screens/Common/personalinformationscreen.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/drivereligibilitycard.dart';

import 'package:fyp/widgets/profileheadercard.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/drawer.dart';
import 'package:fyp/widgets/profilemenutile.dart';

class ProfileScreen extends StatelessWidget {
  final HumRahMode mode;
  final String userName;
  final String userEmail;

  const ProfileScreen({
    super.key,
    required this.mode,
    required this.userName,
    required this.userEmail,
  });

  // Reusable card helper
  // Har card ke baad same spacing automatically add hogi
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

  // Rider aur Driver dono ke liye summary card
  Widget buildSummaryCard(bool isDriver) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDD8D1)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDriver ? 'Driver Eligibility' : 'Profile Completion',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 12),

          Text(
            isDriver ? 'Verification Required' : 'Complete Your Profile',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFE86A2A),
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            isDriver
                ? 'Complete driver verification to publish rides.'
                : 'Add missing personal information to complete your profile.',
            style: const TextStyle(fontSize: 12, color: Color(0xFF6F6B66)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mode ke mutabiq decide hoga kaunse cards show honge
    final bool isDriver = mode == HumRahMode.driver;

    return Scaffold(
      backgroundColor: AppColors.cream,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () {
              // Filhal mode switch ka click test kar rahe hain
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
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
                    const Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // COMMON - dono modes mein same header
                    Profileheadercard(
                      userName: userName,
                      userEmail: userEmail,
                      mode: mode,
                    ),

                    const SizedBox(height: 16),

                    // Sirf Driver Mode mein eligibility card show hoga
                    if (isDriver)
                      DriverEligibilityCard(
                        isVerified: false, // Abhi testing value
                        onViewVerification: () {
                          debugPrint('Open Driver Verification');
                        },
                      ),

                    const SizedBox(height: 24),

                    const Text(
                      'Account settings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ==================================
                    // COMMON CARDS
                    // Rider aur Driver dono mein visible
                    // ==================================
                    buildMenuCard(
                      title: 'Personal Information',
                      subInfo: 'Full legal name and gender',
                      icon: Icons.person_outline,
                      onTap: () {
                        // Profile se common Personal Information screen open karo
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PersonalInformationScreen(
                              fullName: userName,
                              gender: null, // Temporary, baad mein shared data se aayega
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
                        // Common contact screen open karo
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ContactInformationScreen(
                              email: userEmail,
                              phoneNumber: null,
                              isEmailVerified: false,
                              emergencyContactsCount: 0,
                              hasPrimaryContact: false,
                            ),
                          ),
                        );
                      },
                    ),

                    // ==================================
                    // DRIVER-SPECIFIC CARDS
                    // Sirf Driver Mode mein visible
                    // ==================================
                    if (isDriver) ...[
                      buildMenuCard(
                        title: 'Driver Verification',
                        subInfo: 'Identity and verification status',
                        icon: Icons.verified_user_outlined,
                      ),

                      buildMenuCard(
                        title: 'My Vehicles',
                        subInfo: 'Registered vehicles and management',
                        icon: Icons.directions_car_outlined,
                      ),

                      buildMenuCard(
                        title: 'Documents & Licenses',
                        subInfo: 'CNIC, license and vehicle documents',
                        icon: Icons.description_outlined,
                      ),

                      buildMenuCard(
                        title: 'Driving Preferences',
                        subInfo: 'Manage your driving preferences',
                        icon: Icons.tune,
                      ),

                      buildMenuCard(
                        title: 'Driver Activity & Ratings',
                        subInfo: 'Completed rides, reviews and history',
                        icon: Icons.star_outline,
                      ),
                    ],

                    // ==================================
                    // RIDER-SPECIFIC CARDS
                    // Sirf Rider Mode mein visible
                    // ==================================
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

                    // ==================================
                    // COMMON SAFETY CARD
                    // Dono modes ke liye
                    // ==================================
                    buildMenuCard(
                      title: 'Safety & Security',
                      subInfo: 'Account security and safety settings',
                      icon: Icons.shield_outlined,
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
