import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/admin/presentation/admin_screen.dart';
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
import 'package:maxx/features/shell/presentation/main_shell.dart';
import 'package:maxx/features/supplements/presentation/supplement_screens.dart';
import 'package:maxx/features/track/presentation/track_screen.dart';
import 'package:maxx/features/train/presentation/train_screen.dart';
import 'package:maxx/features/welcome/presentation/welcome_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

const _public = {'/', '/login', '/register', '/otp', '/forgot-password'};
const _onboarding = {'/goals', '/weakspots', '/stats', '/plans', '/payment'};

/// Onboarding steps that make no sense once a profile is complete. Plans and
/// payment stay reachable: onboarding ends on them and Profile links to them.
const _onboardingSteps = {'/goals', '/weakspots', '/stats'};

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(authControllerProvider, (previous, next) {
      refresh.value++;
    })
    ..onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final path = state.uri.path;
      final isPublic = _public.contains(path);
      final isOnboarding = _onboarding.contains(path);
      final isReset = path == '/reset-password';
      if (!auth.isSignedIn && !isPublic && !isReset) return '/';
      if (!auth.isSignedIn) return null;
      if (auth.loading && auth.profile == null) return null;
      if (isReset) return null;
      final done = auth.profile?.onboardingCompleted ?? false;
      if (!done && !isOnboarding) return '/goals';
      if (done && (isPublic || _onboardingSteps.contains(path))) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) => OtpScreen(
          email: state.uri.queryParameters['email'] ?? '',
          mode: state.uri.queryParameters['mode'] ?? 'signup',
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(path: '/goals', builder: (context, state) => const GoalsScreen()),
      GoRoute(
        path: '/weakspots',
        builder: (context, state) => WeakSpotsScreen(
          goals: state.uri.queryParameters['goals'] ?? '',
        ),
      ),
      GoRoute(path: '/stats', builder: (context, state) => const StatsScreen()),
      GoRoute(path: '/plans', builder: (context, state) => const PlansScreen()),
      GoRoute(
        path: '/payment',
        builder: (context, state) => PaymentScreen(
          plan: state.uri.queryParameters['plan'] ?? 'grind',
          price: state.uri.queryParameters['price'] ?? r'$9.99',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/train',
                builder: (context, state) => const TrainScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/focus',
                builder: (context, state) => FocusScreen(
                  initialTab: state.uri.queryParameters['tab'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/track',
                builder: (context, state) => const TrackScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/exercise',
        builder: (context, state) => ExerciseScreen(
          id: state.uri.queryParameters['id'] ?? '',
          name: Uri.decodeComponent(
            state.uri.queryParameters['name'] ?? 'Exercise',
          ),
          sets: int.tryParse(state.uri.queryParameters['sets'] ?? '') ?? 3,
          rest: int.tryParse(state.uri.queryParameters['rest'] ?? '') ?? 30,
          xp: int.tryParse(state.uri.queryParameters['xp'] ?? '') ?? 30,
          youtubeId: state.uri.queryParameters['youtube'],
          homeSwap: state.uri.queryParameters['swap'],
          homeSwapYoutubeId: state.uri.queryParameters['swapYoutube'],
        ),
      ),
      GoRoute(
        path: '/emergency',
        builder: (context, state) => const EmergencyScreen(),
      ),
      GoRoute(
        path: '/retention',
        builder: (context, state) => const RetentionScreen(),
      ),
      GoRoute(
        path: '/calculator',
        builder: (context, state) => CalculatorScreen(
          type: state.uri.queryParameters['type'] ?? 'calorie',
        ),
      ),
      GoRoute(
        path: '/supplements',
        builder: (context, state) => const SupplementsScreen(),
      ),
      GoRoute(
        path: '/supplement-detail',
        builder: (context, state) {
          final extra = state.extra;
          return SupplementDetailScreen(
            item: asJsonMap(extra) ?? const {},
          );
        },
      ),
      GoRoute(
        path: '/stack-builder',
        builder: (context, state) => const StackBuilderScreen(),
      ),
      GoRoute(
        path: '/library',
        builder: (context, state) => const LibraryScreen(),
      ),
      GoRoute(
        path: '/library-book',
        builder: (context, state) => LibraryBookScreen(
          id: state.uri.queryParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/library-video',
        builder: (context, state) => LibraryVideoScreen(
          id: state.uri.queryParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/settings/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/settings/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminScreen(),
      ),
    ],
  );
}
