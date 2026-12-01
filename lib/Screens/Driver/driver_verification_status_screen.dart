import 'package:flutter/material.dart';

import 'package:fyp/Screens/Driver/driver_documents_screen.dart';
import 'package:fyp/Screens/Driver/driververification.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'package:fyp/models/user_profile.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/services/driver_verification_service.dart';

class DriverVerificationStatusScreen extends StatefulWidget {
  const DriverVerificationStatusScreen({super.key});

  @override
  State<DriverVerificationStatusScreen> createState() =>
      _DriverVerificationStatusScreenState();
}

class _DriverVerificationStatusScreenState
    extends State<DriverVerificationStatusScreen> {
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  late final verificationService = DriverVerificationService(
    protectedApi: protectedApi,
  );

  // Actual backend verification status
  bool _isVerified = false;
  bool _canSubmit = false;

  // Backend ki publishing eligibility
  DriverEligibility? _eligibility;

  bool _isLoading = true;
  String? _errorMessage;

  // Ride publish karne ki actual permission
  bool get _canPublishRide => _eligibility?.canPublishRide == true;

  @override
  void initState() {
    super.initState();

    loadVerificationStatus();
  }

  // =====================================
  // LOAD VERIFICATION STATUS
  // =====================================

  Future<void> loadVerificationStatus() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Current user ki session ID lo
      final sessionId = await session.getSessionId();

      if (sessionId == null) {
        throw StateError('Please log in again.');
      }

      // API 1: Actual verification status
      final status = await verificationService.getStatus();

      if (!mounted) return;

      // API 2: Actual publishing eligibility
      final profile = await profileService.getMyProfile();

      // Dono requests same session ki honi chahiye
      if (await session.getSessionId() != sessionId) {
        throw StateError('Session changed.');
      }

      if (!mounted) return;

      // Agar requests ke darmiyan status change ho gaya
      if (status['driverVerified'] != profile.driverVerified) {
        throw StateError('Verification status changed. Please retry.');
      }

      setState(() {
        _isVerified = status['driverVerified'] == true;

        _canSubmit = status['canSubmit'] == true;

        _eligibility = profile.driverEligibility;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        // Failure par purana status display na karo
        _isVerified = false;
        _canSubmit = false;
        _eligibility = null;

        _errorMessage = 'Unable to load verification status.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =====================================
  // VERIFICATION STATUS TEXT
  // =====================================

  String get _statusTitle {
    if (_isVerified) {
      return 'VERIFIED (OFFLINE DEMO)';
    }

    if (_canSubmit) {
      return 'VERIFICATION REQUIRED';
    }

    return 'SUBMISSION UNAVAILABLE';
  }

  String get _statusDescription {
    if (_isVerified) {
      return 'Your required driver information and '
          'documents passed HumRah offline demo validation.';
    }

    if (_canSubmit) {
      return 'Complete your identity, driving documents '
          'and vehicle information.';
    }

    return 'A new verification submission is currently '
        'unavailable. Review your existing documents.';
  }

  // =====================================
  // MISSING REQUIREMENTS LABELS
  // =====================================

  String _getRequirementLabel(String requirement) {
    switch (requirement) {
      case 'DriverVerification':
        return 'Driver verification required';

      case 'VerifiedVehicle':
        return 'Verified vehicle required';

      case 'EmergencyContact':
        return 'Emergency contact required';

      default:
        return requirement;
    }
  }

  // =====================================
  // DOCUMENTS SCREEN NAVIGATION
  // =====================================

  Future<void> _openDocuments() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DriverDocumentsScreen()),
    );

    if (!mounted) return;

    // Documents screen se wapas aane par refresh
    await loadVerificationStatus();
  }

  // =====================================
  // COMPLETE VERIFICATION
  // =====================================

  Future<void> _completeVerification() async {
    // Backend permission check karo
    if (_isLoading || _isVerified || !_canSubmit) {
      return;
    }

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const DriverVerificationScreen()),
    );

    if (!mounted) return;

    // Local true result par depend nahi karna
    // Backend se actual status retrieve karo
    await loadVerificationStatus();
  }

  // =====================================
  // REUSABLE CARD
  // =====================================

  Widget _buildCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // =====================================
  // REUSABLE DETAILS
  // =====================================

  Widget _detail({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          value,

          style: const TextStyle(
            color: AppColors.black,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // =====================================
  // IDENTITY VERIFICATION CARD
  // =====================================

  Widget _buildIdentityCard() {
    final statusColor = _isVerified
        ? const Color(0xFF20816B)
        : const Color(0xFFAD531D);

    final statusBackground = _isVerified
        ? const Color(0xFFE5F3ED)
        : const Color(0xFFFFF0E4);

    return _buildCard([
      const Text(
        'Identity Verification',

        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),

      const SizedBox(height: 13),

      // Actual verification status banner
      Container(
        width: double.infinity,

        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),

        decoration: BoxDecoration(
          color: statusBackground,
          borderRadius: BorderRadius.circular(10),
        ),

        child: Row(
          children: [
            Icon(
              _isVerified ? Icons.check_circle_outline : Icons.info_outline,

              color: statusColor,
              size: 19,
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Text(
                _statusTitle,

                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 13),

      Text(
        _statusDescription,

        style: const TextStyle(
          color: AppColors.grey,
          fontSize: 13,
          height: 1.5,
        ),
      ),

      const SizedBox(height: 13),

      _detail(
        label: 'SUBMISSION',
        value: _isVerified
            ? 'Completed'
            : _canSubmit
            ? 'Not completed'
            : 'Currently unavailable',
      ),

      const SizedBox(height: 13),

      const Divider(color: AppColors.border, height: 1),

      const SizedBox(height: 13),

      _detail(
        label: 'DOCUMENT VALIDATION',
        value: _isVerified ? 'Passed (offline demo)' : 'Not verified',
      ),

      const SizedBox(height: 13),

      _detail(
        label: 'NEW SUBMISSION',
        value: _canSubmit ? 'Available' : 'Not available',
      ),
    ]);
  }

  // =====================================
  // PUBLISHING ELIGIBILITY CARD
  // =====================================

  Widget _buildEligibilityCard() {
    final eligibility = _eligibility;

    // Backend Rider mode mein eligibility null
    // return kar sakta hai
    if (eligibility == null) {
      return _buildCard([
        const Text(
          'Publishing eligibility unavailable',

          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),

        const SizedBox(height: 8),

        const Text(
          'Driver eligibility information was not '
          'returned by the server.',

          style: TextStyle(color: AppColors.grey, fontSize: 12),
        ),
      ]);
    }

    return _buildCard([
      Text(
        _canPublishRide
            ? 'Eligible to offer rides'
            : 'Publishing currently unavailable',

        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),

      const SizedBox(height: 8),

      Text(
        _canPublishRide
            ? 'Your driver profile meets the '
                  'current publishing requirements.'
            : 'Complete the outstanding requirements '
                  'before publishing a ride.',

        style: const TextStyle(
          color: AppColors.grey,
          fontSize: 12,
          height: 1.5,
        ),
      ),

      const SizedBox(height: 14),

      _detail(
        label: 'VERIFIED VEHICLE',
        value: eligibility.hasVerifiedVehicle ? 'Available' : 'Not available',
      ),

      const SizedBox(height: 14),

      const Text(
        'OUTSTANDING REQUIREMENTS',

        style: TextStyle(
          fontSize: 11,
          color: AppColors.grey,
          fontWeight: FontWeight.w600,
        ),
      ),

      const SizedBox(height: 8),

      if (eligibility.missingRequirements.isEmpty)
        const Text('None')
      else
        // Backend ki actual missing requirements
        for (final requirement in eligibility.missingRequirements)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),

            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: AppColors.orange,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    _getRequirementLabel(requirement),

                    style: const TextStyle(fontSize: 13, color: AppColors.grey),
                  ),
                ),
              ],
            ),
          ),
    ]);
  }

  // =====================================
  // DISPOSE
  // =====================================

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // =====================================
  // MAIN SCREEN
  // =====================================

  @override
  Widget build(BuildContext context) {
    final canUseButton = !_isLoading && _errorMessage == null;

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () => Navigator.pop(context),

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Safety tools will be connected later'),
                  ),
                );
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Driver Verification',

                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Check your identity verification '
                      'and publishing eligibility.',

                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // LOADING STATE
                    if (_isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.orange,
                        ),
                      )
                    // ERROR STATE
                    else if (_errorMessage != null) ...[
                      Center(
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                      ),

                      Center(
                        child: TextButton(
                          onPressed: loadVerificationStatus,

                          child: const Text(
                            'Retry',

                            style: TextStyle(color: AppColors.orange),
                          ),
                        ),
                      ),
                    ]
                    // ACTUAL BACKEND DATA
                    else ...[
                      _buildIdentityCard(),

                      const SizedBox(height: 15),

                      _buildEligibilityCard(),

                      const SizedBox(height: 15),

                      ContactActionTile(
                        title: 'Documents & Licenses',
                        subtitle: 'Review your required documents',

                        onTap: _openDocuments,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // STICKY BOTTOM ACTION
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

          child: SizedBox(
            width: double.infinity,
            height: 54,

            child: ElevatedButton(
              onPressed: !canUseButton
                  ? null
                  : !_isVerified && _canSubmit
                  ? _completeVerification
                  : _openDocuments,

              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              child: Text(
                !_isVerified && _canSubmit
                    ? 'Complete Verification'
                    : 'View Documents & Licenses',

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
