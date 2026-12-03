import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/features/admin/presentation/admin_screen.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/auth/presentation/login_screen.dart';
import 'package:maxx/features/auth/presentation/otp_screen.dart';
import 'package:maxx/features/auth/presentation/password_screens.dart';
import 'package:maxx/features/auth/presentation/register_screen.dart';
import 'package:maxx/features/calculator/presentation/calculator_screen.dart';
import 'package:maxx/features/emergency/presentation/emergency_screen.dart';
import 'package:maxx/features/exercise/presentation/exercise_screen.dart';
import 'package:maxx/features/focus/presentation/focus_screen.dart';
import 'package:maxx/features/home/presentation/home_screen.dart';
import 'package:maxx/features/library/presentation/library_screens.dart';
import 'package:maxx/features/onboarding/presentation/onboarding_screens.dart';
import 'package:maxx/features/plans/presentation/plan_screens.dart';
import 'package:maxx/features/profile/presentation/profile_screen.dart';
import 'package:maxx/features/settings/presentation/settings_screens.dart';
import 'package:maxx/features/social/presentation/social_screen.dart';
import 'package:maxx/features/supplements/presentation/supplement_screens.dart';
import 'package:maxx/features/train/presentation/train_screen.dart';
import 'package:maxx/features/welcome/presentation/welcome_screen.dart';

const _signedIn = AuthSnapshot(
  userId: 'user-1',
  email: 'brother@maxx.app',
  configured: true,
  profile: Profile(
    id: 'user-1',
    fullName: 'Ziad',
    onboardingCompleted: true,
    xp: 640,
    plan: 'alpha',
    powerLevel: 420,
  ),
);

const _admin = AuthSnapshot(
  userId: 'admin-1',
  email: 'admin@maxx.app',
  configured: true,
  profile: Profile(
    id: 'admin-1',
    fullName: 'Ziad',
    role: 'admin',
    onboardingCompleted: true,
    plan: 'sigma',
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final cases = <_Shot>[
    _Shot(
      'welcome',
      const WelcomeScreen(),
      find.text('START YOUR FREE 7 DAYS'),
    ),
    _Shot(
      'login',
      const LoginScreen(),
      find.text('Welcome Back'),
      action: _tapSignIn,
    ),
    _Shot(
      'register',
      const RegisterScreen(),
      find.text('Create Account'),
      action: _tapContinueEmpty,
    ),
    _Shot(
      'otp',
      const OtpScreen(email: 'brother@maxx.app', mode: 'signup'),
      find.text("Verify It's You"),
      action: _tapVerifyEmpty,
    ),
    _Shot(
      'forgot-password',
      const ForgotPasswordScreen(),
      find.text('Reset Password'),
      action: _tapResetEmpty,
    ),
    _Shot(
      'reset-password',
      const ResetPasswordScreen(),
      find.text('New Password'),
      action: _tapUpdatePasswordEmpty,
    ),
    _Shot(
      'goals',
      const GoalsScreen(),
      find.text('Prime targets?'),
      action: _tapBeginner,
    ),
    _Shot(
      'weakspots',
      const WeakSpotsScreen(goals: 'Beginner'),
      find.text('Weak spots'),
      action: _tapWeakJaw,
    ),
    _Shot(
      'stats',
      const StatsScreen(),
      find.text('Quick Stats'),
      action: _tapHeightUnit,
    ),
    _Shot('plans', const PlansScreen(), find.text('GRIND')),
    _Shot(
      'payment',
      const PaymentScreen(plan: 'alpha', price: r'$19.99'),
      find.text('Checkout'),
      action: _assertHonestTrial,
    ),
    _Shot(
      'retention',
      const RetentionScreen(),
      find.text('Retention Protocol'),
    ),
    _Shot(
      'home',
      const HomeScreen(),
      find.text('MISSION CONTROL'),
      auth: _signedIn,
    ),
    _Shot(
      'train',
      const TrainScreen(),
      find.text("The Captain's Gym"),
      action: _tapBodyTab,
      auth: _signedIn,
    ),
    _Shot(
      'focus',
      const FocusScreen(),
      find.text('Focus'),
      action: _openConfidenceModule,
      auth: _signedIn,
    ),
    _Shot(
      'social',
      const SocialScreen(),
      find.text('Social'),
      action: _tapDatingIq,
      auth: _signedIn,
    ),
    _Shot(
      'profile',
      const ProfileScreen(),
      find.text('Profile'),
      auth: _signedIn,
    ),
    _Shot(
      'exercise',
      const ExerciseScreen(
        id: 'j1',
        name: 'Mewing Fundamentals',
        sets: 3,
        rest: 30,
        xp: 40,
      ),
      find.text('Mewing Fundamentals'),
      action: _startExercise,
      auth: _signedIn,
    ),
    _Shot(
      'emergency',
      const EmergencyScreen(),
      find.text("DON'T GIVE UP"),
      action: _checkPushUps,
    ),
    _Shot(
      'calculator',
      const CalculatorScreen(type: 'calorie'),
      find.text('CALORIE'),
      action: _tapCalculate,
      auth: _signedIn,
    ),
    _Shot(
      'supplements',
      const SupplementsScreen(),
      find.text('SUPPLEMENTS'),
      action: _tapSleepCategory,
      auth: _signedIn,
    ),
    _Shot(
      'supplement-detail',
      const SupplementDetailScreen(
        item: {
          'name': 'Zinc',
          'brand': 'MAXX',
          'what_it_does': 'Mineral support',
          'dose_text': '30mg',
          'required_plan': 'trial',
        },
      ),
      find.text('Zinc'),
      auth: _signedIn,
    ),
    _Shot(
      'stack-builder',
      const StackBuilderScreen(),
      find.text('GENOME ANALYZER'),
      action: _scanWithoutGoals,
      auth: _signedIn,
    ),
    _Shot(
      'library',
      const LibraryScreen(),
      find.text('THE LIBRARY'),
      action: _tapWatching,
      auth: _signedIn,
    ),
    _Shot(
      'library-book',
      const LibraryBookScreen(id: 'book-1'),
      find.text('The Daily Protocol'),
      auth: _signedIn,
    ),
    _Shot(
      'library-video',
      const LibraryVideoScreen(id: 'video-1'),
      find.text('Mewing, the quiet version'),
      auth: _signedIn,
    ),
    _Shot(
      'favorites',
      const FavoritesScreen(),
      find.text('WISHLIST & BOOKMARKS'),
      auth: _signedIn,
    ),
    _Shot(
      'support',
      const SupportScreen(),
      find.text('SUPPORT'),
      action: _sendEmptySupport,
      auth: _signedIn,
    ),
    _Shot(
      'settings',
      const SettingsScreen(),
      find.text('Settings'),
      action: _toggleDarkMode,
      auth: _signedIn,
    ),
    _Shot(
      'edit-profile',
      const EditProfileScreen(),
      find.text('Edit Profile'),
      auth: _signedIn,
    ),
    _Shot(
      'change-password',
      const ChangePasswordScreen(),
      find.text('Change Password'),
      action: _tapChangePasswordEmpty,
      auth: _signedIn,
    ),
    _Shot(
      'admin',
      const AdminScreen(),
      find.text('SUPER ADMIN'),
      action: _openContentTab,
      auth: _admin,
    ),
  ];

  for (final shot in cases) {
    testWidgets('${shot.name} opens', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_host(shot.child, shot.auth));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(shot.marker, findsWidgets);
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/${shot.name}.png'),
      );
      if (shot.action != null) {
        await shot.action!(tester);
        await tester.pump();
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('signed-in app opens the home tab bar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWithValue(_signedIn),
        ],
        child: const MaxxApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Train'), findsOneWidget);
    expect(find.text('MISSION CONTROL'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _Shot {
  const _Shot(this.name, this.child, this.marker, {this.action, this.auth});

  final String name;
  final Widget child;
  final Finder marker;
  final Future<void> Function(WidgetTester tester)? action;
  final AuthSnapshot? auth;
}

Widget _host(Widget child, AuthSnapshot? auth) {
  return ProviderScope(
    overrides: [
      if (auth != null) authControllerProvider.overrideWithValue(auth),
    ],
    child: MaterialApp(
      theme: maxxThemeData(MaxxColors.dark),
      home: RepaintBoundary(child: child),
    ),
  );
}

Future<void> _tapSignIn(WidgetTester tester) async {
  await tester.tap(find.text('SIGN IN'));
  await tester.pump();
  expect(find.text('Please fill in all fields'), findsOneWidget);
}

Future<void> _tapBeginner(WidgetTester tester) async {
  await tester.tap(find.text('Beginner'));
  await tester.pump();
}

Future<void> _tapCalculate(WidgetTester tester) async {
  await tester.ensureVisible(find.text('CALCULATE'));
  await tester.tap(find.text('CALCULATE'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 20));
  expect(find.textContaining('calories:'), findsOneWidget);
}

Future<void> _tapContinueEmpty(WidgetTester tester) async {
  await tester.tap(find.text('CONTINUE'));
  await tester.pump();
  expect(find.text('Name must be at least 2 characters'), findsOneWidget);
}

Future<void> _tapVerifyEmpty(WidgetTester tester) async {
  await tester.tap(find.text('VERIFY CODE'));
  await tester.pump();
  expect(find.text('Please enter the full 6-digit code'), findsOneWidget);
}

Future<void> _tapResetEmpty(WidgetTester tester) async {
  await tester.tap(find.text('SEND RESET CODE'));
  await tester.pump();
  expect(find.text('Please enter your email'), findsOneWidget);
}

Future<void> _tapUpdatePasswordEmpty(WidgetTester tester) async {
  await tester.tap(find.text('UPDATE PASSWORD'));
  await tester.pump();
  expect(find.text('Please fill in all fields.'), findsOneWidget);
}

Future<void> _tapWeakJaw(WidgetTester tester) async {
  await tester.tap(find.text('Weak jaw / no definition'));
  await tester.pump();
  final tile = tester.widget<CheckboxListTile>(
    find.widgetWithText(CheckboxListTile, 'Weak jaw / no definition'),
  );
  expect(tile.value, isTrue);
}

Future<void> _tapHeightUnit(WidgetTester tester) async {
  await tester.tap(find.text('cm'));
  await tester.pump();
  expect(find.textContaining('ft'), findsWidgets);
}

Future<void> _assertHonestTrial(WidgetTester tester) async {
  await tester.pump();
  expect(find.text('Apple Pay'), findsNothing);
  expect(find.text('Stripe'), findsNothing);
  expect(find.text('PayPal'), findsNothing);
  expect(find.text('START MY 7 FREE DAYS'), findsOneWidget);
  expect(find.textContaining('Nothing is charged'), findsOneWidget);
}

Future<void> _tapBodyTab(WidgetTester tester) async {
  await tester.tap(find.text('Body'));
  await tester.pump();
  expect(find.text('BODY CALCULATORS'), findsOneWidget);
  expect(find.text('Calorie Calculator'), findsOneWidget);
}

Future<void> _openConfidenceModule(WidgetTester tester) async {
  await tester.tap(find.text('Confidence'));
  await tester.pump();
  expect(find.text('Body Language Blueprint'), findsOneWidget);
  await tester.tap(find.text('Body Language Blueprint'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(find.textContaining('CHALLENGE'), findsOneWidget);
}

Future<void> _tapDatingIq(WidgetTester tester) async {
  await tester.tap(find.text('Dating IQ'));
  await tester.pump();
  expect(find.text('The Approach'), findsOneWidget);
  expect(find.text('First Date Logistics'), findsOneWidget);
}

Future<void> _startExercise(WidgetTester tester) async {
  await tester.tap(find.text('CONFIRM FORM & START'));
  await tester.pump();
  expect(find.text('SET 1 / 3'), findsOneWidget);
}

Future<void> _checkPushUps(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 30));
  expect(find.text('20 push-ups'), findsOneWidget);
  await tester.tap(find.text('20 push-ups'));
  await tester.pump();
  final tile = tester.widget<CheckboxListTile>(
    find.widgetWithText(CheckboxListTile, '20 push-ups'),
  );
  expect(tile.value, isTrue);
  expect(find.text('I SURVIVED (CLOSE)'), findsOneWidget);
}

Future<void> _tapSleepCategory(WidgetTester tester) async {
  await tester.tap(find.text('Sleep'));
  await tester.pump();
  expect(find.text('MAXX PHARMA'), findsOneWidget);
}

Future<void> _scanWithoutGoals(WidgetTester tester) async {
  await tester.tap(find.text('START ANALYTIC SCAN'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(find.text('Pick at least one vector.'), findsOneWidget);
}

Future<void> _tapWatching(WidgetTester tester) async {
  await tester.tap(find.text('WATCHING'));
  await tester.pump();
  expect(find.text('THE LIBRARY'), findsOneWidget);
}

Future<void> _sendEmptySupport(WidgetTester tester) async {
  await tester.ensureVisible(find.text('SEND TRANSMISSION'));
  await tester.tap(find.text('SEND TRANSMISSION'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(find.text('Subject and message are required.'), findsOneWidget);
}

Future<void> _toggleDarkMode(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Dark mode'));
  await tester.tap(find.text('Dark mode'));
  await tester.pump();
  final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
  expect(tile.value, isFalse);
}

Future<void> _tapChangePasswordEmpty(WidgetTester tester) async {
  await tester.tap(find.text('UPDATE'));
  await tester.pump();
  expect(find.text('Please fill in all fields.'), findsOneWidget);
}

Future<void> _openContentTab(WidgetTester tester) async {
  await tester.tap(find.text('Content'));
  await tester.pump();
  expect(
    find.text('Adding rows still happens in the Supabase dashboard.'),
    findsOneWidget,
  );
}
