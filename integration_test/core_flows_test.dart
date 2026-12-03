import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo sign-in reaches mission control', (tester) async {
    await signInWithDemo(tester);
    expect(find.text('Complete a workout'), findsOneWidget);
  });

  testWidgets(
    'new account goes through sign-up, onboarding and demo checkout',
    (
      tester,
    ) async {
      await launchApp(tester);
      await openRoute(tester, '/register');
      expect(find.text('Create Account'), findsWidgets);
      await typeInto(tester, 0, 'Test Recruit');
      await typeInto(tester, 1, 'recruit@maxx.app');
      await typeInto(tester, 2, 'Recruit123!');
      await tapText(tester, 'CONTINUE');
      expect(find.text('About You'), findsWidgets);
      await tapText(tester, 'CONTINUE');
      expect(find.text('Your Body'), findsWidgets);
      await tapText(tester, 'Ectomorph');
      await tapText(tester, 'CONTINUE');
      await tapText(tester, 'Build Muscle');
      await tapText(tester, 'The Grind');
      await tapText(tester, 'CONTINUE');
      await tapText(
        tester,
        'I agree to the Terms of Service and Privacy Policy',
      );
      await tapText(tester, 'CREATE ACCOUNT');
      for (var i = 0; i < 6; i++) {
        await typeInto(tester, i, '123456'[i]);
      }
      await tapText(tester, 'VERIFY CODE');
      expect(find.text('Prime targets?'), findsWidgets);
      await tapText(tester, 'Intermediate');
      await tapText(tester, 'I agree to Terms and Privacy Policy');
      await tapText(tester, 'CONTINUE');
      expect(find.text('Weak spots'), findsWidgets);
      await tapText(tester, 'Bad posture / hunched');
      await tapText(tester, 'CONTINUE');
      expect(find.text('Quick Stats'), findsWidgets);
      await tapText(tester, 'CONTINUE');
      expect(find.text('CHOOSE YOUR PATH'), findsWidgets);
      await tapText(tester, 'START FREE TRIAL');
      expect(find.text('DEMO CHECKOUT'), findsOneWidget);
      expect(find.text('Not connected'), findsNWidgets(2));
      await tapText(tester, 'ACTIVATE DEMO PLAN');
      expect(find.text('Demo plan active'), findsOneWidget);
      await tapText(tester, 'START TRAINING');
      expect(find.text("The Captain's Gym"), findsOneWidget);
    },
  );

  testWidgets('training opens a body calculator', (tester) async {
    await signInWithDemo(tester);
    await tapText(tester, 'Train');
    expect(find.text("The Captain's Gym"), findsOneWidget);
    await tapText(tester, 'Body');
    expect(find.text('BODY CALCULATORS'), findsOneWidget);
    await tapText(tester, 'Hydration Calculator');
    expect(find.text('HYDRATION'), findsOneWidget);
    expect(find.text('CALCULATE'), findsOneWidget);
  });

  testWidgets('mind tab shows wisdom and the seeded library', (
    tester,
  ) async {
    await signInWithDemo(tester);
    await tapText(tester, 'Mind');
    expect(find.text('MENTOR PROFILES'), findsOneWidget);
    await tapText(tester, 'Library');
    await tapText(tester, 'BOOKS');
    expect(find.text('Atomic Habits'), findsWidgets);
  });

  testWidgets('track shows the NoFap streak and can start over', (
    tester,
  ) async {
    await signInWithDemo(tester);
    await tapText(tester, 'Track');
    expect(find.text('NOFAP STREAK'), findsOneWidget);
    expect(find.text('9 days'), findsOneWidget);
    await tapText(tester, 'START OVER');
    await tapText(tester, 'Start over');
    expect(find.text('0 days'), findsOneWidget);
  });

  testWidgets('profile opens settings and signs out', (tester) async {
    await signInWithDemo(tester);
    await tapText(tester, 'Profile');
    expect(find.text('WISHLIST & BOOKMARKS'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings));
    await settle(tester);
    expect(find.text('Settings'), findsWidgets);
    await tapText(tester, 'SIGN OUT');
    expect(find.text('I ALREADY HAVE AN ACCOUNT'), findsOneWidget);
  });
}
