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
import 'package:maxx/features/social/presentation/social_screen.dart';
import 'package:maxx/features/supplements/presentation/supplement_screens.dart';
import 'package:maxx/features/train/presentation/train_screen.dart';
import 'package:maxx/features/welcome/presentation/welcome_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

const _public = {'/', '/login', '/register', '/otp', '/forgot-password'};
const _onboarding = {'/goals', '/weakspots', '/stats', '/plans', '/payment'};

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
      final recovery =
          path == '/otp' && state.uri.queryParameters['mode'] == 'recovery';
      if (recovery) return null;
      if (auth.loading && auth.profile == null) return null;
      if (isReset) return null;
      final done = auth.profile?.onboardingCompleted ?? false;
      if (!done && !isOnboarding) return '/goals';
      if (done && (isPublic || isOnboarding)) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            maxxTransition(state, const WelcomeScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            maxxTransition(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) =>
            maxxTransition(state, const RegisterScreen()),
      ),
      GoRoute(
        path: '/otp',
        pageBuilder: (context, state) => maxxTransition(
          state,
          OtpScreen(
            email: state.uri.queryParameters['email'] ?? '',
            mode: state.uri.queryParameters['mode'] ?? 'signup',
          ),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (context, state) =>
            maxxTransition(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: '/reset-password',
        pageBuilder: (context, state) =>
            maxxTransition(state, const ResetPasswordScreen()),
      ),
      GoRoute(
        path: '/goals',
        pageBuilder: (context, state) =>
            maxxTransition(state, const GoalsScreen()),
      ),
      GoRoute(
        path: '/weakspots',
        pageBuilder: (context, state) => maxxTransition(
          state,
          WeakSpotsScreen(goals: state.uri.queryParameters['goals'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/stats',
        pageBuilder: (context, state) =>
            maxxTransition(state, const StatsScreen()),
      ),
      GoRoute(
        path: '/plans',
        pageBuilder: (context, state) =>
            maxxTransition(state, const PlansScreen()),
      ),
      GoRoute(
        path: '/payment',
        pageBuilder: (context, state) => maxxTransition(
          state,
          PaymentScreen(
            plan: state.uri.queryParameters['plan'] ?? 'grind',
            price: state.uri.queryParameters['price'] ?? r'$9.99',
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) =>
                    maxxTransition(state, const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/train',
                pageBuilder: (context, state) =>
                    maxxTransition(state, const TrainScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/focus',
                pageBuilder: (context, state) => maxxTransition(
                  state,
                  FocusScreen(
                    initialTab: state.uri.queryParameters['tab'],
                    scenario: state.uri.queryParameters['scenario'],
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/social',
                pageBuilder: (context, state) =>
                    maxxTransition(state, const SocialScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) =>
                    maxxTransition(state, const ProfileScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/exercise',
        pageBuilder: (context, state) {
          String q(String key) =>
              Uri.decodeComponent(state.uri.queryParameters[key] ?? '');
          return maxxTransition(
            state,
            ExerciseScreen(
              id: q('id'),
              name: q('name').isEmpty ? 'Exercise' : q('name'),
              sets: int.tryParse(q('sets')) ?? 3,
              rest: int.tryParse(q('rest')) ?? 30,
              xp: int.tryParse(q('xp')) ?? 30,
              hold: int.tryParse(q('hold')) ?? 45,
              youtubeId: q('youtube'),
              description: q('description'),
              coachNote: q('coach'),
              proTip: q('tip'),
              gifUrl: q('gif'),
            ),
          );
        },
      ),
      GoRoute(
        path: '/emergency',
        pageBuilder: (context, state) =>
            maxxTransition(state, const EmergencyScreen()),
      ),
      GoRoute(
        path: '/retention',
        pageBuilder: (context, state) =>
            maxxTransition(state, const RetentionScreen()),
      ),
      GoRoute(
        path: '/calculator',
        pageBuilder: (context, state) => maxxTransition(
          state,
          CalculatorScreen(
            type: state.uri.queryParameters['type'] ?? 'calorie',
          ),
        ),
      ),
      GoRoute(
        path: '/supplements',
        pageBuilder: (context, state) =>
            maxxTransition(state, const SupplementsScreen()),
      ),
      GoRoute(
        path: '/supplement-detail',
        pageBuilder: (context, state) => maxxTransition(
          state,
          SupplementDetailScreen(item: asJsonMap(state.extra) ?? const {}),
        ),
      ),
      GoRoute(
        path: '/stack-builder',
        pageBuilder: (context, state) =>
            maxxTransition(state, const StackBuilderScreen()),
      ),
      GoRoute(
        path: '/library',
        pageBuilder: (context, state) =>
            maxxTransition(state, const LibraryScreen()),
      ),
      GoRoute(
        path: '/library-book',
        pageBuilder: (context, state) => maxxTransition(
          state,
          LibraryBookScreen(id: state.uri.queryParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/library-video',
        pageBuilder: (context, state) => maxxTransition(
          state,
          LibraryVideoScreen(id: state.uri.queryParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/favorites',
        pageBuilder: (context, state) =>
            maxxTransition(state, const FavoritesScreen()),
      ),
      GoRoute(
        path: '/support',
        pageBuilder: (context, state) =>
            maxxTransition(state, const SupportScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            maxxTransition(state, const SettingsScreen()),
      ),
      GoRoute(
        path: '/settings/edit-profile',
        pageBuilder: (context, state) =>
            maxxTransition(state, const EditProfileScreen()),
      ),
      GoRoute(
        path: '/settings/change-password',
        pageBuilder: (context, state) =>
            maxxTransition(state, const ChangePasswordScreen()),
      ),
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) =>
            maxxTransition(state, const AdminScreen()),
      ),
    ],
  );
}

CustomTransitionPage<void> maxxTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
