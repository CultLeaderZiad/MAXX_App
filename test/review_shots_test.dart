import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/state/app_providers.dart';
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

  final frames = <_Frame>[
    _Frame(
      '01_splash_light',
      const _SplashFrame(),
      find.byType(Image),
      settle: const Duration(seconds: 1),
    ),
    _Frame(
      '02_welcome_light',
      const WelcomeScreen(),
      find.text('START YOUR FREE 7 DAYS'),
      settle: const Duration(milliseconds: 1200),
    ),
    _Frame('03_login_light', const LoginScreen(), find.text('Welcome Back')),
    _Frame(
      '04_register_light',
      const RegisterScreen(),
      find.text('Create Account'),
    ),
    _Frame(
      '05_otp_light',
      const OtpScreen(email: 'brother@maxx.app', mode: 'signup'),
      find.text("Verify It's You"),
    ),
    _Frame(
      '06_forgot_password_light',
      const ForgotPasswordScreen(),
      find.text('Reset Password'),
    ),
    _Frame(
      '07_reset_password_light',
      const ResetPasswordScreen(),
      find.text('New Password'),
    ),
    _Frame('08_goals_light', const GoalsScreen(), find.text('Prime targets?')),
    _Frame(
      '09_weakspots_light',
      const WeakSpotsScreen(goals: 'Beginner'),
      find.text('Weak spots'),
    ),
    _Frame('10_stats_light', const StatsScreen(), find.text('Quick Stats')),
    _Frame('11_plans_light', const PlansScreen(), find.text('GRIND')),
    _Frame(
      '12_payment_light',
      const PaymentScreen(plan: 'alpha', price: r'$19.99'),
      find.text('Checkout'),
    ),
    _Frame(
      '13_retention_light',
      const RetentionScreen(),
      find.text('Retention Protocol'),
      auth: _signedIn,
    ),
    _Frame(
      '14_home_light',
      const HomeScreen(),
      find.text('MISSION CONTROL'),
      auth: _signedIn,
    ),
    _Frame(
      '15_train_light',
      const TrainScreen(),
      find.text("The Captain's Gym"),
      auth: _signedIn,
    ),
    _Frame(
      '16_focus_light',
      const FocusScreen(),
      find.text('Focus'),
      auth: _signedIn,
    ),
    _Frame(
      '17_social_light',
      const SocialScreen(),
      find.text('Social'),
      auth: _signedIn,
    ),
    _Frame(
      '18_profile_light',
      const ProfileScreen(),
      find.text('Profile'),
      auth: _signedIn,
    ),
    _Frame(
      '19_exercise_light',
      const ExerciseScreen(
        id: 'j1',
        name: 'Mewing Fundamentals',
        sets: 3,
        rest: 30,
        xp: 40,
      ),
      find.text('Mewing Fundamentals'),
      auth: _signedIn,
    ),
    _Frame(
      '20_emergency_light',
      const EmergencyScreen(),
      find.text("DON'T GIVE UP"),
    ),
    _Frame(
      '21_calculator_light',
      const CalculatorScreen(type: 'calorie'),
      find.text('CALORIE'),
      auth: _signedIn,
    ),
    _Frame(
      '22_supplements_light',
      const SupplementsScreen(),
      find.text('SUPPLEMENTS'),
      auth: _signedIn,
    ),
    _Frame(
      '23_supplement_detail_light',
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
    _Frame(
      '24_stack_builder_light',
      const StackBuilderScreen(),
      find.text('GENOME ANALYZER'),
      auth: _signedIn,
    ),
    _Frame(
      '25_library_light',
      const LibraryScreen(),
      find.text('THE LIBRARY'),
      auth: _signedIn,
    ),
    _Frame(
      '26_library_book_light',
      const LibraryBookScreen(id: 'book-1'),
      find.text('The Daily Protocol'),
      auth: _signedIn,
    ),
    _Frame(
      '27_library_video_light',
      const LibraryVideoScreen(id: 'video-1'),
      find.text('Mewing, the quiet version'),
      auth: _signedIn,
    ),
    _Frame(
      '28_favorites_light',
      const FavoritesScreen(),
      find.text('WISHLIST & BOOKMARKS'),
      auth: _signedIn,
    ),
    _Frame(
      '29_support_light',
      const SupportScreen(),
      find.text('SUPPORT'),
      auth: _signedIn,
    ),
    _Frame(
      '30_settings_light',
      const SettingsScreen(),
      find.text('Settings'),
      auth: _signedIn,
    ),
    _Frame(
      '31_edit_profile_light',
      const EditProfileScreen(),
      find.text('Edit Profile'),
      auth: _signedIn,
    ),
    _Frame(
      '32_change_password_light',
      const ChangePasswordScreen(),
      find.text('Change Password'),
      auth: _signedIn,
    ),
    _Frame(
      '33_admin_light',
      const AdminScreen(),
      find.text('SUPER ADMIN'),
      auth: _admin,
    ),
    _Frame(
      '34_splash_dark',
      const _SplashFrame(),
      find.byType(Image),
      light: false,
      settle: const Duration(seconds: 1),
    ),
    _Frame(
      '35_welcome_dark',
      const WelcomeScreen(),
      find.text('START YOUR FREE 7 DAYS'),
      light: false,
      settle: const Duration(milliseconds: 1200),
    ),
    _Frame(
      '36_home_dark',
      const HomeScreen(),
      find.text('MISSION CONTROL'),
      auth: _signedIn,
      light: false,
    ),
    _Frame(
      '37_train_dark',
      const TrainScreen(),
      find.text("The Captain's Gym"),
      auth: _signedIn,
      light: false,
    ),
    _Frame(
      '38_focus_dark',
      const FocusScreen(),
      find.text('Focus'),
      auth: _signedIn,
      light: false,
    ),
    _Frame(
      '39_social_dark',
      const SocialScreen(),
      find.text('Social'),
      auth: _signedIn,
      light: false,
    ),
    _Frame(
      '40_profile_dark',
      const ProfileScreen(),
      find.text('Profile'),
      auth: _signedIn,
      light: false,
    ),
    _Frame(
      '41_plans_dark',
      const PlansScreen(),
      find.text('GRIND'),
      light: false,
    ),
    _Frame(
      '42_settings_dark',
      const SettingsScreen(),
      find.text('Settings'),
      auth: _signedIn,
      light: false,
    ),
  ];

  for (final frame in frames) {
    testWidgets(frame.file, (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _host(frame.child, auth: frame.auth, light: frame.light),
      );
      await tester.pump();
      await tester.pump(frame.settle);
      expect(frame.marker, findsWidgets);
      final images = find.byType(Image);
      if (images.evaluate().isNotEmpty) {
        final provider = tester.widget<Image>(images.first).image;
        await tester.runAsync(() async {
          await precacheImage(provider, tester.element(images.first));
        });
        await tester.pump();
      }
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('review_shots/${frame.file}.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

class _SplashFrame extends StatelessWidget {
  const _SplashFrame();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.maxx.bgPrimary,
      body: const Center(
        child: Image(
          image: AssetImage('assets/images/icon.png'),
          width: 160,
          height: 160,
        ),
      ),
    );
  }
}

class _Frame {
  const _Frame(
    this.file,
    this.child,
    this.marker, {
    this.auth,
    this.light = true,
    this.settle = const Duration(milliseconds: 50),
  });

  final String file;
  final Widget child;
  final Finder marker;
  final AuthSnapshot? auth;
  final bool light;
  final Duration settle;
}

Widget _host(Widget child, {required bool light, AuthSnapshot? auth}) {
  final colors = light ? MaxxColors.light : MaxxColors.dark;
  return ProviderScope(
    overrides: [
      themeControllerProvider.overrideWithValue(
        light ? ThemeChoice.light : ThemeChoice.dark,
      ),
      if (auth != null) authControllerProvider.overrideWithValue(auth),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: maxxThemeData(colors),
      home: RepaintBoundary(child: child),
    ),
  );
}
