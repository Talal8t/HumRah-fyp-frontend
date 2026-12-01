import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/Screens/Common/loginscreen.dart';
import 'package:fyp/Screens/Common/registrationscreen.dart';
import 'package:fyp/Screens/Common/splash.dart';
import 'package:fyp/main.dart';

void main() {
  testWidgets('HumRah opens on the splash screen and then shows login', (
    tester,
  ) async {
    await tester.pumpWidget(const HumRahApp());
    expect(find.byType(Splash), findsOneWidget);
    expect(find.byType(Loginscreen), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(Splash), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Login switches between phone and email fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Loginscreen()));
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);

    await tester.tap(find.text('Email'));
    await tester.pumpAndSettle();
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Phone Number'), findsNothing);

    await tester.tap(find.text('Phone number'));
    await tester.pumpAndSettle();
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);
  });

  testWidgets('Create One opens registration and back returns to login', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Loginscreen()));
    final createAccount = find.text('Create One!');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationAccountScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Loginscreen), findsOneWidget);
  });
}
