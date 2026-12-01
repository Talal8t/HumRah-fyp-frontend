import 'package:flutter/material.dart';

import 'package:fyp/Screens/Common/contact_information_screen.dart';
import 'package:fyp/Screens/Common/personalinformationscreen.dart';
import 'package:fyp/Screens/Common/safety_security_screen.dart';
import 'package:fyp/Screens/Rider/rider_preferences_screen.dart';

import 'package:fyp/Screens/Driver/driver_activity_ratings_screen.dart';
import 'package:fyp/Screens/Driver/driververification.dart';
import 'package:fyp/Screens/Driver/driver_activity_ratings_screen.dart';
import 'package:fyp/Screens/Driver/driver_documents_screen.dart';
import 'package:fyp/Screens/Driver/driver_verification_status_screen.dart';
import 'package:fyp/Screens/Driver/driving_preferences_screen.dart';
import 'package:fyp/Screens/Driver/my_vehicles_screen.dart';
import 'package:fyp/models/user_profile.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';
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
  // Account settings section ko locate karne ke liye key
  final GlobalKey _accountSettingsKey = GlobalKey();
  // Profile screen ki current verification status
  late bool _isDriverVerified;
  // Backend communication ke liye services
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Backend se received profile information
  UserProfile? _profile;

  // Screen ki loading aur error states
  bool _isLoading = false;
  String? _errorMessage;
  // Backend field names ko readable text mein convert karo
  String getFieldLabel(String field) {
    switch (field) {
      case 'fullName':
        return 'Full name';

      case 'email':
        return 'Email';

      case 'phoneNumber':
        return 'Phone number';

      case 'gender':
        return 'Gender';

      case 'emergencyContacts':
        return 'Emergency contacts';

      default:
        return field;
    }
  }

  // Backend se logged-in user ki profile hasil karo
  Future<void> loadProfile() async {
    // Multiple requests prevent karo
    if (_isLoading) return;

    // Loading start karo
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Backend se actual profile hasil karo
      final result = await profileService.getMyProfile();

      // Check karo screen abhi active hai
      if (!mounted) return;

      // Received data screen ki state mein save karo
      setState(() {
        _profile = result;
        _isDriverVerified = result.driverVerified;
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        _profile = null;
        _errorMessage = e.message.toString();
      });
    } catch (e) {
      if (!mounted) return;

      // Profile load nahi hui
      setState(() {
        _profile = null;
        _errorMessage = 'Unable to load profile. Please try again.';
      });
    } finally {
      // Loading band karo
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();

    // Screen open hote hi actual profile load karo
    loadProfile();
  }

  // ============================================
  // VERIFICATION STATUS UPDATE
  // ============================================

  // Backend se latest verification status hasil karo
  Future<void> _updateVerificationStatus() async {
    await loadProfile();

    if (!mounted || _profile == null) return;

    // Parent ko backend ka actual status bhejo
    widget.onVerificationChanged?.call(_profile!.driverVerified);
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
        builder: (context) => const DriverVerificationStatusScreen(),
      ),
    );

    if (!mounted) return;

    // Actual backend profile refresh karo
    await loadProfile();

    if (!mounted) return;

    // Driver Home ko latest backend status do
    widget.onVerificationChanged?.call(_isDriverVerified);
  }

  // ============================================
  // DRIVER ELIGIBILITY CARD BUTTON
  // ============================================

  void _handleEligibilityTap() {
    _openVerificationStatus();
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

  // Backend data se Rider profile completion card banao
  Widget buildRiderSummaryCard(UserProfile profile) {
    // Backend se received percentage
    final int percentage = profile.profileCompletion.percentage;

    // Backend se received missing fields
    final List<String> missingFields = profile.profileCompletion.missingFields;

    // Readable field names ki list
    List<String> missingLabels = [];

    for (String field in missingFields) {
      missingLabels.add(getFieldLabel(field));
    }

    // Check karo profile complete hai ya nahi
    final bool isComplete = percentage == 100;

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
          const Text(
            'Profile Completion',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 12),

          // Actual completion percentage
          Text(
            '$percentage% Complete',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isComplete ? Colors.green : AppColors.orange,
            ),
          ),

          const SizedBox(height: 12),

          // Actual completion progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: percentage.clamp(0, 100) / 100,
              minHeight: 7,
              backgroundColor: AppColors.border,
              color: isComplete ? Colors.green : AppColors.orange,
            ),
          ),

          const SizedBox(height: 12),

          // Profile complete ya missing fields show karo
          Text(
            isComplete
                ? 'Your profile is complete.'
                : 'Missing: ${missingLabels.join(', ')}',

            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),

          // Incomplete profile par button show karo
          if (!isComplete) ...[
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,

              child: OutlinedButton(
                onPressed: () {
                  // Account settings section tak scroll karo
                  final settingsContext = _accountSettingsKey.currentContext;

                  if (settingsContext != null) {
                    Scrollable.ensureVisible(
                      settingsContext,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  }
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.orange,
                  side: const BorderSide(color: AppColors.orange),
                  minimumSize: const Size(double.infinity, 44),
                ),

                child: const Text('Complete Profile'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    // HTTP client ke resources release karo
    api.close();

    super.dispose();
  }
  // ============================================
  // MAIN PROFILE SCREEN
  // ============================================

  @override
  Widget build(BuildContext context) {
    // Jab tak backend response nahi aata loading dikhao
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(child: CircularProgressIndicator(color: AppColors.orange)),
      );
    }

    // Agar profile load nahi hui to error dikhao
    if (_profile == null) {
      return Scaffold(
        backgroundColor: AppColors.cream,

        appBar: AppBar(
          title: const Text('Profile'),
          backgroundColor: AppColors.cream,
        ),

        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppColors.orange,
                ),

                const SizedBox(height: 16),

                Text(
                  _errorMessage ?? 'Profile not available.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: loadProfile,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Ab confirm hai ke profile available hai
    final profile = _profile!;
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
                      key: ValueKey(profile.userId),
                      userName: profile.fullName ?? 'Name not added',

                      userEmail:
                          profile.email ??
                          profile.phoneNumber ??
                          'Contact not added',

                      mode: widget.mode,
                      createdAt: profile.createdAt,
                    ),

                    const SizedBox(height: 16),

                    // ====================================
                    // DRIVER ELIGIBILITY
                    // ====================================
                    if (isDriver)
                      DriverEligibilityCard(
                        // Backend se complete eligibility data pass karo
                        eligibility: profile.driverEligibility,

                        onViewVerification: _handleEligibilityTap,
                      )
                    else
                      buildRiderSummaryCard(profile),
                    const SizedBox(height: 24),

                    // ====================================
                    // ACCOUNT SETTINGS
                    // ====================================
                    Text(
                      'Account settings',
                      key: _accountSettingsKey,
                      style: const TextStyle(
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
                      onTap: () async {
                        // Personal Information screen open karo
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PersonalInformationScreen(
                              fullName: profile.fullName ?? '',
                              gender: profile.gender,
                            ),
                          ),
                        );

                        if (!mounted) return;

                        // Wapas aane par latest database profile load karo
                        await loadProfile();
                      },
                    ),

                    buildMenuCard(
                      title: 'Contact Information',
                      subInfo: 'Email, phone and emergency contacts',
                      icon: Icons.contact_phone_outlined,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ContactInformationScreen(
                              email: profile.email ?? '',
                              phoneNumber: profile.phoneNumber,
                              isEmailVerified: profile.emailVerified,
                              emergencyContactsCount:
                                  profile.emergencyContactCount,
                            ),
                          ),
                        );

                        if (!mounted) return;

                        // Wapas aane par latest profile retrieve karo
                        await loadProfile();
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
                        onTap: () {
                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => const RiderPreferencesScreen(),
                            ),
                          );
                        },
                      ),

                      buildMenuCard(
                        title: 'Ride Activity & Ratings',
                        subInfo: 'Ride history, completed rides and ratings',
                        icon: Icons.star_outline,
                        onTap: () {
                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => DriverActivityRatingsScreen(
                                isRider: widget.mode == HumRahMode.rider,
                              ),
                            ),
                          );
                        },
                      ),
                    ],

                    // ====================================
                    // COMMON SAFETY & SECURITY
                    // ====================================
                    buildMenuCard(
                      title: 'Safety & Security',
                      subInfo: 'Account security and safety settings',
                      icon: Icons.shield_outlined,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SafetySecurityScreen(),
                          ),
                        );

                        if (!mounted) return;

                        // Latest profile aur completion status retrieve karo
                        await loadProfile();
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
