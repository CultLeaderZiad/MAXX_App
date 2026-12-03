import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/time/clock.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'entitlement.g.dart';

/// The signed-in user's access right now. Recomputed when the profile
/// changes and once a minute (see [ClockTick]).
@Riverpod(keepAlive: true)
Entitlement entitlement(Ref ref) {
  ref.watch(clockTickProvider);
  final profile = ref.watch(authControllerProvider).profile;
  return Entitlement.of(profile, ref.watch(clockProvider).now());
}

/// Shows [child] when the user's plan includes [feature], otherwise a clean
/// locked state with the plan that unlocks it.
class FeatureGate extends ConsumerWidget {
  const FeatureGate({
    required this.feature,
    required this.child,
    this.standalone = false,
    super.key,
  });

  final Feature feature;
  final Widget child;

  /// True for full pages (adds an app bar with a back button); false for
  /// tab screens and sections inside a page.
  final bool standalone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(entitlementProvider);
    if (access.can(feature)) return child;
    final locked = LockedFeature(feature: feature, access: access);
    if (standalone) return MaxxPage(title: 'LOCKED', body: locked);
    return ColoredBox(
      color: context.maxx.bgPrimary,
      child: SafeArea(child: locked),
    );
  }
}

class LockedFeature extends StatelessWidget {
  const LockedFeature({required this.feature, required this.access, super.key});

  final Feature feature;
  final Entitlement access;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final tier = feature.minimumTier;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.bgSurface,
            borderRadius: BorderRadius.circular(MaxxRadius.xl),
            border: Border.all(color: colors.gold.withValues(alpha: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.gold.withValues(alpha: 0.12),
                ),
                child: Icon(Icons.lock_outline, color: colors.gold, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                feature.label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Cinzel', fontSize: 20),
              ),
              const SizedBox(height: 8),
              BadgeChip(label: 'INCLUDED IN ${tier.label}', active: true),
              const SizedBox(height: 12),
              Text(
                access.upgradeMessage(tier),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textSecondary),
              ),
              const SizedBox(height: 20),
              MaxxButton(
                title: access.needsPlan ? 'CHOOSE A PLAN' : 'UPGRADE',
                onPressed: () => context.push(
                  access.needsPlan ? '/plans' : '/payment?plan=${tier.name}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plan status card: the trial countdown while trialing, the active plan
/// otherwise. Shows nothing when the user has no plan (the router sends
/// them to checkout).
class PlanStatusCard extends ConsumerWidget {
  const PlanStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(entitlementProvider);
    final colors = context.maxx;
    final tier = access.tier;
    if (tier == null) return const SizedBox.shrink();
    final left = access.trialRemaining;
    final trialing = left != null;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(MaxxRadius.lg),
        border: Border.all(
          color: trialing ? colors.gold : colors.border,
          width: trialing ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            trialing ? Icons.hourglass_bottom_rounded : Icons.verified_outlined,
            color: colors.gold,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trialing
                      ? '${tier.label} · FREE TRIAL'
                      : access.isAdmin
                      ? 'ADMIN ACCESS'
                      : '${tier.label} PLAN ACTIVE',
                  style: TextStyle(
                    color: colors.gold,
                    fontSize: 12,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  trialing
                      ? '${countdownLabel(left)} left'
                      : access.isAdmin
                      ? 'Everything unlocked'
                      : 'Everything in ${tier.label} is unlocked',
                  key: const Key('plan-status-text'),
                  style: TextStyle(
                    fontSize: trialing ? 22 : 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (trialing || tier != PlanTier.top)
            TextButton(
              onPressed: () => context.push('/payment?plan=${tier.name}'),
              child: Text(trialing ? 'Choose plan' : 'Upgrade'),
            ),
        ],
      ),
    );
  }
}
