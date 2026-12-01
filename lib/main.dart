import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/splash.dart';

// Application yahan se start hoti hai
void main() {
  runApp(const HumRahApp());
}

// HumRah application ka main widget
class HumRahApp extends StatelessWidget {
  const HumRahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application ka naam
      title: 'HumRah',

      // Debug banner remove karna
      debugShowCheckedModeBanner: false,

      // Application ki pehli screen
      home: const Splash(),
    );
  }
}
