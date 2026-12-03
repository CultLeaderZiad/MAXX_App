import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/locale/locale_controller.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/l10n/l10n.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _letters;
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _letters = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _letters.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = lookupAppLocalizations(ref.watch(localeControllerProvider));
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
          AnimatedBuilder(
            animation: _float,
            builder: (context, _) {
              return Stack(
                children: [
                  for (var i = 0; i < 6; i++)
                    Positioned(
                      left: 24.0 + i * 52,
                      bottom: 40 + ((_float.value + i / 6) % 1) * 520,
                      child: Container(
                        width: 3 + (i % 3),
                        height: 3 + (i % 3),
                        decoration: BoxDecoration(
                          color: colors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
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
                  AnimatedBuilder(
                    animation: _letters,
                    builder: (context, _) {
                      const chars = ['M', 'A', 'X', 'X'];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < chars.length; i++)
                            Opacity(
                              opacity: ((_letters.value * chars.length) - i)
                                  .clamp(0, 1),
                              child: Text(
                                chars[i],
                                style: TextStyle(
                                  fontFamily: 'Cinzel',
                                  fontSize: 72,
                                  color: colors.gold,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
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
                      title: strings.startTrial,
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
                    title: strings.haveAccount,
                    variant: MaxxButtonVariant.secondary,
                    onPressed: () => context.push('/login'),
                  ),
                  if (!Env.useRemote || !auth.configured)
                    TextButton(
                      onPressed: () async {
                        await ref
                            .read(authControllerProvider.notifier)
                            .enterDemo();
                        if (context.mounted) context.go('/home');
                      },
                      child: Text(strings.exploreDemo),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    'Developed by Ziad Sabry',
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
