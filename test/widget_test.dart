import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:fyp/Screens/Common/loginscreen.dart';
import 'package:fyp/Screens/Common/registrationscreen.dart';
import 'package:fyp/Screens/Common/splash.dart';
import 'package:fyp/main.dart';

void main() {
  // Flutter testing environment initialize karo
  TestWidgetsFlutterBinding.ensureInitialized();

  // Har test se pehle empty secure storage create karo
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  // ==========================================
  // TEST 1 — SPLASH TO LOGIN
  // ==========================================

  testWidgets('HumRah opens on the splash screen and then shows login', (
    tester,
  ) async {
    // Complete HumRah application open karo
    await tester.pumpWidget(const HumRahApp());

    // Initially splash screen available honi chahiye
    expect(find.byType(Splash), findsOneWidget);

    // Login screen abhi available nahi honi chahiye
    expect(find.byType(Loginscreen), findsNothing);

    // Splash animation complete karo
    await tester.pump(const Duration(seconds: 5));

    // Session checking aur navigation complete karo
    await tester.pumpAndSettle();

    // Splash screen remove ho jani chahiye
    expect(find.byType(Splash), findsNothing);

    // Login screen open honi chahiye
    expect(find.byType(Loginscreen), findsOneWidget);

    // Login screen ka heading verify karo
    expect(find.text('Welcome back'), findsOneWidget);
  });

  // ==========================================
  // TEST 2 — PHONE AND EMAIL LOGIN
  // ==========================================

  testWidgets('Login switches between phone and email fields', (tester) async {
    // Login screen open karo
    await tester.pumpWidget(const MaterialApp(home: Loginscreen()));

    // Default phone login verify karo
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);

    // Email option select karo
    await tester.tap(find.text('Email'));

    await tester.pumpAndSettle();

    // Email field available honi chahiye
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Phone Number'), findsNothing);

    // Dobara phone login select karo
    await tester.tap(find.text('Phone number'));

    await tester.pumpAndSettle();

    // Phone field dobara available honi chahiye
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);
  });

  // ==========================================
  // TEST 3 — REGISTRATION NAVIGATION
  // ==========================================

  testWidgets('Create One opens registration and back returns to login', (
    tester,
  ) async {
    // Login screen open karo
    await tester.pumpWidget(const MaterialApp(home: Loginscreen()));

    // Registration button retrieve karo
    final createAccount = find.text('Create One!');

    // Button visible karo
    await tester.ensureVisible(createAccount);

    // Registration screen open karo
    await tester.tap(createAccount);

    await tester.pumpAndSettle();

    // Registration screen verify karo
    expect(find.byType(RegistrationAccountScreen), findsOneWidget);

    // Device ka back button simulate karo
    await tester.binding.handlePopRoute();

    await tester.pumpAndSettle();

    // Login screen dobara available honi chahiye
    expect(find.byType(Loginscreen), findsOneWidget);
  });
}
