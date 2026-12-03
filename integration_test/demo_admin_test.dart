import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';

import 'harness.dart';

/// Demo policy: whoever signs up in the offline demo is an admin with
/// everything unlocked, and `123456` is a valid password.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'sign up ziad@gmail.com / 123456 / code 123456 → admin, every screen open',
    (tester) async {
      await launchApp(tester);
      await openRoute(tester, '/register');
      await typeInto(tester, 0, 'Ziad');
      await typeInto(tester, 1, 'ziad@gmail.com');
      await typeInto(tester, 2, '123456');
      await tapText(tester, 'CONTINUE');
      expect(find.textContaining('at least 6 characters'), findsNothing);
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

      // No trial gate: the plans page just shows admin access.
      expect(find.text('ADMIN ACCESS'), findsOneWidget);
      await openRoute(tester, '/home');
      expect(find.text('MISSION CONTROL'), findsOneWidget);
      expect(find.text('ADMIN ACCESS'), findsOneWidget);
      expect(find.textContaining('left'), findsNothing);

      // Every screen is reachable and nothing is locked.
      for (final route in [
        '/train',
        '/focus',
        '/track',
        '/profile',
        '/calculator?type=calorie',
        '/supplements',
        '/stack-builder',
        '/library',
        '/library-video?id=podcast-1',
        '/library-book?id=book-1',
        '/favorites',
        '/retention',
        '/settings',
        '/support',
        '/emergency',
      ]) {
        await openRoute(tester, route);
        expect(find.byType(LockedFeature), findsNothing, reason: route);
        expect(find.text('DEMO CHECKOUT'), findsNothing, reason: route);
      }
      await openRoute(tester, '/library');
      await tapText(tester, 'WATCHING');
      expect(find.byType(LockedFeature), findsNothing);

      // Admin console is open.
      await openRoute(tester, '/settings');
      expect(find.text('Admin dashboard'), findsOneWidget);
      await openRoute(tester, '/admin');
      expect(find.text('ACCESS DENIED'), findsNothing);
      expect(find.text('SUPER ADMIN'), findsWidgets);

      // Signing in again later works with the same simple password.
      await openRoute(tester, '/settings');
      await tapText(tester, 'SIGN OUT');
      await tapText(tester, 'I ALREADY HAVE AN ACCOUNT');
      await typeIntoField(tester, 'EMAIL', 'ziad@gmail.com');
      await typeIntoField(tester, 'PASSWORD', '123456');
      await tapText(tester, 'SIGN IN');
      expect(find.text('MISSION CONTROL'), findsOneWidget);
    },
  );
}
