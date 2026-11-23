import 'package:fyp/services/humrah_api.dart';
import 'package:fyp/Screens/Common/choosemode.dart';
import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/Screens/Common/splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final signedIn = await HumrahApi.instance.restoreSession();
  runApp(HumRahApp(signedIn: signedIn));
}

class HumRahApp extends StatelessWidget {
  final bool signedIn;
  const HumRahApp({super.key, this.signedIn = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.orange,
          primary: AppColors.orange,
          surface: AppColors.cream,
        ),
        dialogTheme: const DialogThemeData(backgroundColor: AppColors.cream),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.cream,
          showDragHandle: true,
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.orange),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: signedIn ? const ChooseModeScreen() : const Splash(),
    );
  }
}
