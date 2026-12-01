import 'package:flutter/material.dart';

import 'package:fyp/Screens/Common/choosemode.dart';
import 'package:fyp/Screens/Driver/driverhome.dart';
import 'package:fyp/Screens/Rider/riderhome.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/mode_service.dart';

import 'package:fyp/theme/app_colors.dart';

class ModeLoadingScreen extends StatefulWidget {
  const ModeLoadingScreen({super.key});

  @override
  State<ModeLoadingScreen> createState() => _ModeLoadingScreenState();
}

class _ModeLoadingScreenState extends State<ModeLoadingScreen> {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final modeService = ModeService(protectedApi: protectedApi);

  // ==========================================
  // SCREEN STATE
  // ==========================================

  bool isLoading = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadMode();
  }

  // ==========================================
  // RETRIEVE SAVED MODE
  // ==========================================

  Future<void> loadMode() async {
    // Duplicate API requests prevent karo
    if (isLoading || !mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Backend se current mode hasil karo
      final mode = await modeService.getMode();

      if (!mounted) return;

      Widget nextScreen;

      // Driver mode already selected hai
      if (mode == 'Driver') {
        nextScreen = const DriverHomeScreen();

        // Rider mode already selected hai
      } else if (mode == 'Rider') {
        nextScreen = const RiderHomeScreen();

        // User ne abhi mode select nahi kiya
      } else {
        nextScreen = const ChooseModeScreen();
      }

      // Purani screens navigation history se remove karo
      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(builder: (_) => nextScreen),

        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      // API failure par Choose Mode open nahi karni
      setState(() {
        isLoading = false;

        errorMessage = e is StateError
            ? e.message.toString()
            : 'Unable to retrieve your saved mode.';
      });
    }
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // ==========================================
  // SCREEN UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Icon(
                    Icons.handshake_outlined,
                    color: AppColors.orange,
                    size: 80,
                  ),

                  const SizedBox(height: 24),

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

                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 24),

                  if (errorMessage == null) ...[
                    const CircularProgressIndicator(color: AppColors.orange),

                    const SizedBox(height: 16),

                    const Text(
                      'Loading your profile...',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  ],

                  if (errorMessage != null) ...[
                    Text(
                      errorMessage!,

                      textAlign: TextAlign.center,

                      style: const TextStyle(color: Colors.redAccent),
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: loadMode,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        foregroundColor: Colors.white,
                      ),

                      child: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
