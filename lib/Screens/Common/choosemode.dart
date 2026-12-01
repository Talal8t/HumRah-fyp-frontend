import 'package:flutter/material.dart';

import 'package:fyp/Screens/Driver/driverhome.dart';
import 'package:fyp/Screens/Rider/riderhome.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/mode_service.dart';

class ChooseModeScreen extends StatefulWidget {
  const ChooseModeScreen({super.key});

  @override
  State<ChooseModeScreen> createState() => _ChooseModeScreenState();
}

class _ChooseModeScreenState extends State<ChooseModeScreen> {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final modeService = ModeService(protectedApi: protectedApi);

  // User ka selected mode
  String? selectedMode;

  // API request ki loading state
  bool _isSaving = false;

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // SAVE SELECTED MODE
  // ==========================================

  Future<void> continueWithMode() async {
    // Multiple requests prevent karo
    if (_isSaving || selectedMode == null) {
      return;
    }

    final mode = selectedMode!;

    setState(() {
      _isSaving = true;
    });

    try {
      // Database mein selected mode save karo
      await modeService.updateMode(mode);

      if (!mounted) return;

      // Selected mode ke according Home screen kholo
      final Widget nextScreen;

      if (mode == 'Driver') {
        nextScreen = const DriverHomeScreen();
      } else {
        nextScreen = const RiderHomeScreen();
      }

      // Purani screens navigation history se remove karo
      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(builder: (_) => nextScreen),

        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e is StateError
            ? e.message.toString()
            : 'Mode change could not be confirmed.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // REUSABLE MODE CARD
  // ==========================================

  Widget buildModeCard({
    required String mode,
    required String title,
    required String description,
    bool isDriver = false,
  }) {
    final bool isSelected = selectedMode == mode;

    return GestureDetector(
      // Saving ke waqt mode change nahi karna
      onTap: _isSaving
          ? null
          : () {
              setState(() {
                selectedMode = mode;
              });
            },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),

        width: double.infinity,

        constraints: const BoxConstraints(minHeight: 196),

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: const Color(0xFFFFFEFC),

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: isSelected ? AppColors.orange : AppColors.border,

            width: isSelected ? 2 : 1,
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  '$mode Mode',

                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),

                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.orange,
                    size: 22,
                  ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              title,

              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              description,

              style: const TextStyle(fontSize: 13, color: AppColors.grey),
            ),

            if (isDriver) ...[
              const SizedBox(height: 16),

              const Text(
                'Verification required before offering rides',

                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "You'll need to verify your identity, "
                "driving licence and vehicle before offering rides.",

                style: TextStyle(fontSize: 11, color: AppColors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
              // FIXED TOP HEADER

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,

                      child: IconButton(
                        onPressed: _isSaving
                            ? null
                            : () {
                                Navigator.maybePop(context);
                              },

                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),

                    Row(
                      children: [
                        const Icon(
                          Icons.handshake_outlined,
                          size: 64,
                          color: AppColors.orange,
                        ),

                        const SizedBox(width: 12),

                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Hum',

                                    style: TextStyle(color: AppColors.black),
                                  ),

                                  TextSpan(
                                    text: 'Rah',

                                    style: TextStyle(color: AppColors.orange),
                                  ),
                                ],
                              ),

                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              'Different people. One shared journey.',

                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // SCROLLABLE CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'How will you use HumRah?',

                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "Choose how you'd like to get started. "
                        "Driver verification is required "
                        "before offering rides.",

                        style: TextStyle(fontSize: 14, color: AppColors.grey),
                      ),

                      const SizedBox(height: 24),

                      // RIDER CARD
                      buildModeCard(
                        mode: 'Rider',

                        title: 'Find Rides',

                        description:
                            'Join drivers whose journeys '
                            'match your route.',
                      ),

                      const SizedBox(height: 16),

                      // DRIVER CARD
                      buildModeCard(
                        mode: 'Driver',

                        title: 'Offer Rides',

                        description:
                            "Share available seats when you're "
                            "already travelling somewhere.",

                        isDriver: true,
                      ),
                    ],
                  ),
                ),
              ),

              // STICKY BOTTOM BUTTON
              Container(
                width: double.infinity,

                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),

                decoration: const BoxDecoration(
                  color: AppColors.cream,

                  border: Border(top: BorderSide(color: AppColors.border)),
                ),

                child: _isSaving
                    ? const SizedBox(
                        height: 48,

                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.orange,
                          ),
                        ),
                      )
                    : AppButton(
                        title: 'Continue',

                        height: 48,

                        onPressed: selectedMode == null
                            ? null
                            : continueWithMode,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
