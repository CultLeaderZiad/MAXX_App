import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';

import 'harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> enterCode(WidgetTester tester, String code) async {
    for (var i = 0; i < code.length; i++) {
      await typeInto(tester, i, code[i]);
    }
    await tapText(tester, 'VERIFY CODE');
  }

  testWidgets('login validates input and refuses a wrong password', (
    tester,
  ) async {
    await launchApp(tester);
    await tapText(tester, 'I ALREADY HAVE AN ACCOUNT');
    await tapText(tester, 'SIGN IN');
    expect(find.text('Please fill in all fields.'), findsOneWidget);
    await typeIntoField(tester, 'EMAIL', 'not-an-email');
    await typeIntoField(tester, 'PASSWORD', 'whatever1');
    await tapText(tester, 'SIGN IN');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    await typeIntoField(tester, 'EMAIL', DemoAccount.email);
    await typeIntoField(tester, 'PASSWORD', 'WrongPass1');
    await tapText(tester, 'SIGN IN');
    expect(find.text('Invalid email or password.'), findsOneWidget);
    expect(find.text('MISSION CONTROL'), findsNothing);
  });

  testWidgets(
    'forgot password: code, new password, sign in, session survives a '
    'restart, sign out clears it',
    (tester) async {
      final store = MemoryStore();
      final overrides = [keyValueStoreProvider.overrideWithValue(store)];
      await launchApp(tester, overrides: overrides);
      await tapText(tester, 'I ALREADY HAVE AN ACCOUNT');
      await tapText(tester, 'Forgot Password?');
      await typeInto(tester, 0, DemoAccount.email);
      await tapText(tester, 'SEND RESET CODE');
      expect(find.text("Verify It's You"), findsOneWidget);
      await enterCode(tester, '000000');
      expect(
        find.text('Invalid code. Check your email and try again.'),
        findsOneWidget,
      );
      await enterCode(tester, DemoAccount.otp);
      expect(find.text('New Password'), findsOneWidget);
      await typeInto(tester, 0, 'NewPass123');
      await typeInto(tester, 1, 'NewPass124');
      await tapText(tester, 'UPDATE PASSWORD');
      expect(find.text('Passwords do not match.'), findsOneWidget);
      await typeInto(tester, 1, 'NewPass123');
      await tapText(tester, 'UPDATE PASSWORD');
      await tapText(tester, 'Go to Login');
      expect(find.text('Welcome Back'), findsOneWidget);

      await typeInto(tester, 0, DemoAccount.email);
      await typeInto(tester, 1, DemoAccount.password);
      await tapText(tester, 'SIGN IN');
      expect(find.text('Invalid email or password.'), findsOneWidget);
      await typeInto(tester, 1, 'NewPass123');
      await tapText(tester, 'SIGN IN');
      expect(find.text('MISSION CONTROL'), findsOneWidget);

      // Restart the app on the same storage: still signed in.
      await tester.pumpWidget(const SizedBox());
      await launchApp(tester, overrides: overrides);
      expect(find.text('MISSION CONTROL'), findsOneWidget);

      // Sign out from Settings, restart: back to the welcome screen.
      await openRoute(tester, '/settings');
      await tapText(tester, 'SIGN OUT');
      await tester.pumpWidget(const SizedBox());
      await launchApp(tester, overrides: overrides);
      expect(find.text('I ALREADY HAVE AN ACCOUNT'), findsOneWidget);
    },
  );

  testWidgets(
    'sign-up needs the email code; an unverified account is sent back to it',
    (tester) async {
      await launchApp(tester);
      await openRoute(tester, '/register');
      await tapText(tester, 'CONTINUE');
      expect(find.text('Name must be at least 2 characters.'), findsOneWidget);
      await typeInto(tester, 0, 'Late Verifier');
      await typeInto(tester, 1, 'late@maxx.app');
      await typeInto(tester, 2, 'weakpass');
      await tapText(tester, 'CONTINUE');
      expect(
        find.textContaining('include a letter and a number'),
        findsOneWidget,
      );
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
      expect(find.text("Verify It's You"), findsOneWidget);

      // Leave without verifying, then try to sign in.
      await openRoute(tester, '/login');
      await typeInto(tester, 0, 'late@maxx.app');
      await typeInto(tester, 1, 'Recruit123!');
      await tapText(tester, 'SIGN IN');
      expect(find.text("Verify It's You"), findsOneWidget);
      await enterCode(tester, DemoAccount.otp);
      // Verified and signed in: onboarding starts.
      expect(find.text('Intermediate'), findsOneWidget);
    },
  );

  testWidgets('Continue with Google (demo) creates an account and reuses it', (
    tester,
  ) async {
    await launchApp(tester);
    await tapText(tester, 'I ALREADY HAVE AN ACCOUNT');
    expect(find.text('Continue with Google (demo)'), findsOneWidget);
    await tapText(tester, 'Continue with Google (demo)');
    // New Google account: onboarding, no plan yet.
    expect(find.text('Intermediate'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaxxApp)),
    );
    final db = container.read(localDatabaseProvider);
    final users = db.select(
      'auth_users',
      (row) => row['email'] == DemoAccount.googleEmail,
    );
    expect(users, hasLength(1));

    // Sign out and back in with Google: same account.
    await container.read(authControllerProvider.notifier).signOut();
    await settle(tester);
    await openRoute(tester, '/register');
    expect(find.text('Continue with Google (demo)'), findsOneWidget);
    await tapText(tester, 'Continue with Google (demo)');
    expect(find.text('Intermediate'), findsOneWidget);
    expect(
      db.select(
        'auth_users',
        (row) => row['email'] == DemoAccount.googleEmail,
      ),
      hasLength(1),
    );
  });
}
