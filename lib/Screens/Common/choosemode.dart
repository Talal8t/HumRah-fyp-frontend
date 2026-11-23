import 'package:flutter/material.dart';
import 'package:fyp/Screens/Rider/riderhome.dart';
import 'package:fyp/Screens/Driver/driverhome.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';

class ChooseModeScreen extends StatefulWidget {
  const ChooseModeScreen({super.key});

  @override
  State<ChooseModeScreen> createState() => _ChooseModeScreenState();
}

class _ChooseModeScreenState extends State<ChooseModeScreen> {
  String? selectedMode;

  // Reusable card for Rider and Driver
  Widget buildModeCard({
    required String mode,
    required String title,
    required String description,
    bool isDriver = false,
  }) {
    bool isSelected = selectedMode == mode;

    return GestureDetector(
      onTap: () {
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
                'Verification required',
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

  // Continue button action
  void continueWithMode() {
    if (selectedMode == 'Rider') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const RiderHomeScreen()),
        (_) => false,
      );
    }
    if (selectedMode == 'Driver') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // FIXED TOP HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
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

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text.rich(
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

                          const Text(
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
                      "You can use both modes after completing "
                      "the required verification.",
                      style: TextStyle(fontSize: 14, color: AppColors.grey),
                    ),

                    const SizedBox(height: 24),

                    // Rider Card
                    buildModeCard(
                      mode: 'Rider',
                      title: 'Find Rides',
                      description:
                          'Join drivers whose journeys match your route.',
                    ),

                    const SizedBox(height: 16),

                    // Driver Card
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),

              decoration: const BoxDecoration(
                color: AppColors.cream,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: 'Continue',
                height: 48,
                onPressed: selectedMode == null ? null : continueWithMode,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
