import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/core/time/clock.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';

import 'harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'sign-up, pick a plan, trial countdown, expiry, demo checkout, '
    'everything unlocked',
    (tester) async {
      final clock = FakeClock(DateTime.utc(2026, 12, 3, 9));
      await launchApp(
        tester,
        overrides: [
          clockProvider.overrideWithValue(clock),
          demoPolicyProvider.overrideWithValue(
            const DemoPolicy(adminOnSignUp: false),
          ),
        ],
      );

      // Sign up and onboard.
      await openRoute(tester, '/register');
      await typeInto(tester, 0, 'Test Recruit');
      await typeInto(tester, 1, 'recruit@maxx.app');
      await typeInto(tester, 2, 'Recruit123!');
      await tapText(tester, 'CONTINUE');
      await tapText(tester, 'CONTINUE');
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
      await tapText(tester, 'Intermediate');
      await tapText(tester, 'I agree to Terms and Privacy Policy');
      await tapText(tester, 'CONTINUE');
      await tapText(tester, 'Bad posture / hunched');
      await tapText(tester, 'CONTINUE');
      await tapText(tester, 'CONTINUE');

      // Pick a plan: the first card is GRIND.
      expect(find.text('CHOOSE YOUR PATH'), findsWidgets);
      await tapText(tester, 'START 7-DAY FREE TRIAL');

      // Countdown on Home.
      expect(find.text('MISSION CONTROL'), findsOneWidget);
      expect(find.text('GRIND · FREE TRIAL'), findsOneWidget);
      expect(find.text('7d 0h left'), findsOneWidget);

      // GRIND does not include the stack builder.
      await openRoute(tester, '/stack-builder');
      expect(find.byType(LockedFeature), findsOneWidget);
      expect(find.text('INCLUDED IN SIGMA'), findsOneWidget);
      await openRoute(tester, '/home');

      // Three days later the countdown moved.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaxxApp)),
      );
      clock.advance(const Duration(days: 3, hours: 2));
      container.read(clockTickProvider.notifier).bump();
      await settle(tester);
      expect(find.text('3d 22h left'), findsOneWidget);

      // Trial over: the app sends the user to checkout.
      clock.advance(const Duration(days: 4));
      container.read(clockTickProvider.notifier).bump();
      await settle(tester);
      expect(
        find.text('Your free trial has ended. Choose a plan to keep going.'),
        findsOneWidget,
      );
      expect(find.text('DEMO CHECKOUT'), findsOneWidget);

      // Gated pages stay closed until a plan is active.
      await openRoute(tester, '/train');
      expect(find.text('DEMO CHECKOUT'), findsOneWidget);

      // Demo-activate the top plan.
      await tapText(tester, 'SIGMA');
      await tapText(tester, 'ACTIVATE DEMO PLAN');
      expect(find.text('Demo plan active'), findsOneWidget);
      await tapText(tester, 'START TRAINING');
      expect(find.text("The Captain's Gym"), findsOneWidget);

      // Everything is unlocked.
      for (final route in [
        '/stack-builder',
        '/supplements',
        '/calculator?type=calorie',
        '/library-video?id=podcast-1',
        '/track',
        '/focus',
      ]) {
        await openRoute(tester, route);
        expect(find.byType(LockedFeature), findsNothing, reason: route);
      }
      await openRoute(tester, '/home');
      expect(find.text('SIGMA PLAN ACTIVE'), findsOneWidget);
      expect(find.textContaining('left'), findsNothing);
    },
  );
}
