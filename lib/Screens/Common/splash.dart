import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/loginscreen.dart';

class Splash extends StatelessWidget {
  const Splash({super.key});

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
                            'Different people. One share journey.',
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
                  duration: const Duration(seconds: 3),
                  curve: Curves.linear,

                  onEnd: () {
                    if (!context.mounted) return;

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Loginscreen(),
                      ),
                    );
                  },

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
