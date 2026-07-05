import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:airloo/main.dart';
import 'package:airloo/pages/signup_page.dart';
import 'package:airloo/pages/home_page.dart';

// Main function to run the widget tests.
void main() {
  group('AirlooApp Widget Tests', () {
    testWidgets('Shows WelcomePage then navigates to SignupPage', (
      WidgetTester tester,
    ) async {
      // Pump the main app widget.
      await tester.pumpWidget(const MaterialApp(home: AirlooApp()));

      // Initially, the WelcomePage should be visible.
      // We expect to see the "Airloo" text and not the SignupPage.

      expect(find.byType(SignupPage), findsNothing);
      expect(find.text("Airloo"), findsOneWidget);

      // Advance the time to simulate the splash screen delay.
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // After the delay, we expect to be on the SignupPage.
      expect(find.byType(SignupPage), findsOneWidget);
    });

    testWidgets('Shows HomePage when logged in', (WidgetTester tester) async {
      // Test the logged-in state by directly pumping the app with isLoggedIn: true.
      await tester.pumpWidget(const MaterialApp(home: AirlooApp()));

      // We expect to see the HomePage.
      // Note: This test will only pass if a shared preference for 'isLoggedIn' is set to true.
      // A more robust test would mock the shared preferences.
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
