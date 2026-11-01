import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/splash.dart';

void main() {
  runApp(const HumRahApp());
}

class HumRahApp extends StatelessWidget {
  const HumRahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: const Splash());
  }
}
