import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/config/app_config.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/plans/domain/plan_config.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final auth = ref.watch(authControllerProvider);
    final theme = ref.watch(themeControllerProvider);
    if (!auth.loading && auth.isSignedIn && auth.profile != null) {
      final target = auth.profile!.onboardingCompleted ? '/home' : '/goals';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(target);
      });
    }
    return Scaffold(
      backgroundColor: colors.bgPrimary,
      body: Stack(
        children: [
          const _Particles(),
          Positioned(
            top: 48,
            right: 8,
            child: ThemeToggleButton(
              dark: theme == ThemeChoice.dark,
              onPressed: () =>
                  ref.read(themeControllerProvider.notifier).toggle(),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(MaxxSpacing.lg),
              child: Column(
                children: [
                  const Spacer(),
                  Image.asset(
                    'assets/images/icon.png',
                    width: 120,
                    height: 120,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'MAXX',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      fontSize: 72,
                      color: Color(0xFFC8A96E),
                      letterSpacing: 8,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      text: 'Become the man you were ',
                      children: [
                        TextSpan(
                          text: 'built',
                          style: TextStyle(color: colors.gold),
                        ),
                        const TextSpan(text: ' to be.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.textSecondary, fontSize: 18),
                  ),
                  const Spacer(),
                  ScaleTransition(
                    scale: Tween<double>(begin: 1, end: 1.04).animate(_pulse),
                    child: MaxxButton(
                      title: 'START YOUR FREE ${PlanConfig.trialDays} DAYS',
                      onPressed: () => context.push('/register'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No charge until Day 8 · Cancel anytime',
                    style: TextStyle(color: colors.textMuted, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  MaxxButton(
                    title: 'I ALREADY HAVE AN ACCOUNT',
                    variant: MaxxButtonVariant.secondary,
                    onPressed: () => context.push('/login'),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Developed by ${AppConfig.developer}',
                    style: TextStyle(color: colors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Particles extends StatelessWidget {
  const _Particles();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: 1.2,
            colors: [Color(0x33C8A96E), Color(0x000A0A0A)],
          ),
        ),
        child: SizedBox.expand(),
      ),
    );
  }
}
