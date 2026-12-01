import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/loginscreen.dart';
import 'package:fyp/Screens/Common/choosemode.dart';
import 'package:fyp/Screens/Common/mode_loading_screen.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  // Backend se communication ke liye
  final ApiService api = ApiService();

  // Saved JWT manage karne ke liye
  final SessionService session = SessionService();

  // Session checking ki state
  bool isChecking = false;

  // Backend unavailable hone ki state
  bool sessionUnavailable = false;
  Future<void> restoreSession() async {
    // Duplicate API requests ko roko
    if (isChecking) return;

    setState(() {
      isChecking = true;
      sessionUnavailable = false;
    });

    SessionStatus status;

    try {
      // Saved token ko backend se validate karo
      status = await session.checkSession(api);
    } catch (_) {
      // Storage ya unexpected error ki surat mein
      status = SessionStatus.unavailable;
    }

    // Check karo screen abhi active hai
    if (!mounted) return;

    setState(() {
      isChecking = false;
      sessionUnavailable = status == SessionStatus.unavailable;
    });

    // Server unavailable ho to token delete nahi karna
    if (sessionUnavailable) return;

    // Session ke mutabiq next screen select karo
    final Widget nextScreen = status == SessionStatus.authenticated
        ? const ModeLoadingScreen()
        : const Loginscreen();

    // Splash remove karke next screen kholo
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => nextScreen),
    );
  }

  @override
  void dispose() {
    // Splash screen band honay par API client close karo
    api.close();

    // Parent widget ke resources release karo
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/splashpng.png',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.handshake_outlined,
                            size: 80,
                            color: Colors.deepOrangeAccent,
                          ),

                          const SizedBox(height: 32),

                          const Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Hum',
                                  style: TextStyle(color: Color(0xFFF5F2EC)),
                                ),
                                TextSpan(
                                  text: 'Rah',
                                  style: TextStyle(color: Color(0xFFE86A2A)),
                                ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Different people. One shared journey.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xCCF5F2EC),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(seconds: 5),
                  curve: Curves.linear,

                  onEnd: restoreSession,

                  builder: (context, value, child) {
                    return Column(
                      children: [
                        LinearProgressIndicator(
                          value: value,
                          minHeight: 5,
                          backgroundColor: Colors.white24,
                          color: const Color(0xFFE86A2A),
                          borderRadius: BorderRadius.circular(10),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          '${(value * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                // Session validate ho raha ho to message show karo
                if (isChecking)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      'Checking session...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),

                // Backend unavailable ho to retry ka option do
                if (sessionUnavailable)
                  Column(
                    children: [
                      const SizedBox(height: 12),
                      const Text(
                        'Unable to verify session.',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextButton(
                        onPressed: restoreSession,
                        child: const Text(
                          'Retry',
                          style: TextStyle(color: Color(0xFFE86A2A)),
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 28),
                Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Text(
                    'A SHARED JOURNEY INITIATIVE',
                    style: TextStyle(
                      color: Color(0x66F5F2EC),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
