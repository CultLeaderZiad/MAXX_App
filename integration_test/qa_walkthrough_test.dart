import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';

import 'harness.dart';

/// End-to-end QA in demo mode: one new recruit from sign-up to full use,
/// through the real screens. Uses the debug dev menu to end the trial.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('new recruit: Google sign-up, onboarding, GRIND trial, core '
      'features, dev-menu expiry, SIGMA demo checkout, full use, sign out', (
    tester,
  ) async {
    // Admin-on-sign-up is a demo policy; switch it off to test plan gating.
    await launchApp(
      tester,
      overrides: [
        demoPolicyProvider.overrideWithValue(
          const DemoPolicy(adminOnSignUp: false),
        ),
      ],
    );

    // Account through Google (demo), then onboarding.
    await tapText(tester, 'I ALREADY HAVE AN ACCOUNT');
    await tapText(tester, 'Continue with Google (demo)');
    await tapText(tester, 'Intermediate');
    await tapText(tester, 'I agree to Terms and Privacy Policy');
    await tapText(tester, 'CONTINUE');
    await tapText(tester, 'Bad posture / hunched');
    await tapText(tester, 'CONTINUE');
    await tapText(tester, 'CONTINUE');

    // Pick GRIND: trial starts, countdown on Home.
    expect(find.text('CHOOSE YOUR PATH'), findsWidgets);
    await tapText(tester, 'START 7-DAY FREE TRIAL');
    expect(find.text('MISSION CONTROL'), findsOneWidget);
    expect(find.text('GRIND · FREE TRIAL'), findsOneWidget);
    expect(find.textContaining('left'), findsWidgets);

    // GRIND features work.
    await tapText(tester, 'Train');
    expect(find.text("The Captain's Gym"), findsOneWidget);
    await tapText(tester, 'Body');
    expect(find.text('BODY CALCULATORS'), findsOneWidget);
    await openRoute(tester, '/calculator?type=hydration');
    expect(find.byType(LockedFeature), findsNothing);
    await tapText(tester, 'CALCULATE');
    expect(find.text('Analysis Complete'), findsOneWidget);
    await tapText(tester, 'OK');
    expect(find.text('YOUR DAILY OPTIMAL TARGET'), findsOneWidget);
    await openRoute(tester, '/track');
    expect(find.text('NOFAP STREAK'), findsOneWidget);
    await tapText(tester, 'START TODAY');
    expect(find.text('START OVER'), findsOneWidget);
    await openRoute(tester, '/library');
    expect(find.byType(LockedFeature), findsNothing);
    await tapText(tester, 'READING');
    await tapText(tester, 'Atomic Habits');
    expect(find.text('SYNOPSIS'), findsOneWidget);

    // ALPHA and SIGMA features are locked on GRIND.
    await openRoute(tester, '/supplements');
    expect(find.text('INCLUDED IN ALPHA'), findsOneWidget);
    await openRoute(tester, '/stack-builder');
    expect(find.text('INCLUDED IN SIGMA'), findsOneWidget);
    await openRoute(tester, '/library');
    await tapText(tester, 'WATCHING');
    expect(find.text('INCLUDED IN ALPHA'), findsOneWidget);

    // Debug dev menu: end the trial. The app moves to checkout.
    await openRoute(tester, '/settings');
    await tapText(tester, 'Developer tools (debug only)');
    expect(find.text('DEV MENU'), findsOneWidget);
    await tapText(tester, 'END TRIAL NOW');
    expect(
      find.text('Your free trial has ended. Choose a plan to keep going.'),
      findsOneWidget,
    );
    expect(find.text('DEMO CHECKOUT'), findsOneWidget);
    await openRoute(tester, '/train');
    expect(find.text('DEMO CHECKOUT'), findsOneWidget);

    // Demo checkout for SIGMA unlocks everything.
    await tapText(tester, 'SIGMA');
    await tapText(tester, 'ACTIVATE DEMO PLAN');
    await tapText(tester, 'START TRAINING');
    expect(find.text("The Captain's Gym"), findsOneWidget);

    await openRoute(tester, '/supplements');
    expect(find.byType(LockedFeature), findsNothing);
    expect(find.text('SUPPLEMENTS'), findsWidgets);
    await openRoute(tester, '/stack-builder');
    expect(find.byType(LockedFeature), findsNothing);
    expect(find.text('What do you want to improve?'), findsOneWidget);
    await openRoute(tester, '/focus');
    await tapText(tester, 'Confidence');
    expect(find.byType(LockedFeature), findsNothing);

    // Checkout follows the plan in the link, and SIGMA costs $35.
    await openRoute(tester, '/payment?plan=alpha');
    expect(find.textContaining(r'$19.99 / month'), findsOneWidget);
    await openRoute(tester, '/payment?plan=sigma');
    expect(find.textContaining(r'$35 / month'), findsOneWidget);

    // Settings: edit profile, support ticket.
    await openRoute(tester, '/settings/edit-profile');
    await typeIntoField(tester, 'FULL NAME', 'QA Recruit');
    await tapText(tester, 'SAVE');
    await openRoute(tester, '/profile');
    expect(find.textContaining('QA Recruit'), findsWidgets);
    await openRoute(tester, '/support');
    await tapText(tester, 'SEND TRANSMISSION');
    expect(find.text('Subject and message are required.'), findsOneWidget);
    await tapText(tester, 'OK');
    await typeIntoField(tester, 'SUBJECT', 'QA');
    await typeIntoField(tester, 'MESSAGE', 'Everything works.');
    await tapText(tester, 'SEND TRANSMISSION');
    expect(find.text('Transmission Sent'), findsOneWidget);
    await tapText(tester, 'OK');
    // The form is cleared after sending.
    expect(find.text('Everything works.'), findsNothing);

    // Sign out.
    await openRoute(tester, '/settings');
    await tapText(tester, 'SIGN OUT');
    expect(find.text('I ALREADY HAVE AN ACCOUNT'), findsOneWidget);
  });
}
