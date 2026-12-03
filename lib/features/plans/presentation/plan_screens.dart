import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/time/clock.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/payments/data/payment_providers.dart';
import 'package:maxx/features/payments/domain/payment_provider.dart';
import 'package:maxx/features/plans/data/subscription_repository.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:maxx/features/plans/domain/plan_config.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  PlanTier? _busy;

  Future<void> _startTrial(PlanTier tier) async {
    final auth = ref.read(authControllerProvider);
    final userId = auth.userId;
    if (userId == null) return;
    setState(() => _busy = tier);
    final error = await ref
        .read(subscriptionRepositoryProvider)
        .startTrial(
          userId: userId,
          tier: tier,
          now: ref.read(clockProvider).now(),
          trialUsed: (auth.profile?.trialStart ?? '').isNotEmpty,
        );
    if (error == null) {
      await ref.read(authControllerProvider.notifier).refreshProfile();
    }
    if (!mounted) return;
    setState(() => _busy = null);
    if (error != null) {
      await showMaxxAlert(
        context,
        title: 'Could not start trial',
        message: error,
      );
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final access = ref.watch(entitlementProvider);
    final canTrial = access.state == AccessState.none && !access.isAdmin;
    return MaxxPage(
      title: 'CHOOSE YOUR PATH',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (access.state == AccessState.expired)
            const _Notice(
              icon: Icons.timer_off_outlined,
              text: 'Your free trial has ended. Choose a plan to keep going.',
            )
          else if (canTrial)
            Text(
              'Pick a plan. Your ${PlanConfig.trialDays}-day free trial starts right away and '
              'nothing is charged during the trial.',
              style: TextStyle(color: colors.textSecondary),
            )
          else
            const PlanStatusCard(),
          const SizedBox(height: 16),
          for (final plan in PlanConfig.offers)
            _PlanCard(
              plan: plan,
              current: access.tier == plan.tier && !access.isTrialing,
              busy: _busy == plan.tier,
              actionLabel: canTrial
                  ? 'START ${PlanConfig.trialDays}-DAY FREE TRIAL'
                  : 'CHOOSE ${plan.name}',
              onPressed: () {
                if (canTrial) {
                  unawaited(_startTrial(plan.tier));
                } else {
                  unawaited(context.push('/payment?plan=${plan.key}'));
                }
              },
            ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.current,
    required this.busy,
    required this.actionLabel,
    required this.onPressed,
  });

  final PlanOffer plan;
  final bool current;
  final bool busy;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: plan.popular ? colors.gold : colors.border,
          width: plan.popular ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                plan.name,
                style: const TextStyle(fontFamily: 'Cinzel', fontSize: 28),
              ),
              const Spacer(),
              if (current)
                const BadgeChip(label: 'CURRENT PLAN', active: true)
              else if (plan.popular)
                const BadgeChip(label: 'MOST POPULAR', active: true)
              else if (plan.tier == PlanTier.top)
                const BadgeChip(label: 'EVERYTHING'),
            ],
          ),
          Text(plan.tagline, style: TextStyle(color: colors.textMuted)),
          const SizedBox(height: 4),
          Text(
            '${plan.pricePerPeriod} · ${PlanConfig.trialDays} days free',
            style: TextStyle(color: colors.gold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          for (final feature in Feature.includedIn(plan.tier))
            _FeatureLine(label: feature.label, included: true),
          for (final feature in Feature.missingFrom(plan.tier))
            _FeatureLine(label: feature.label, included: false),
          const SizedBox(height: 12),
          MaxxButton(
            title: current ? 'YOUR PLAN' : actionLabel,
            loading: busy,
            enabled: !current,
            variant: plan.popular
                ? MaxxButtonVariant.primary
                : MaxxButtonVariant.secondary,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({required this.label, required this.included});

  final String label;
  final bool included;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            included ? Icons.check_rounded : Icons.lock_outline,
            size: 16,
            color: included ? colors.gold : colors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: included ? colors.textSecondary : colors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.gold.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(MaxxRadius.lg),
          border: Border.all(color: colors.gold),
        ),
        child: Row(
          children: [
            Icon(icon, color: colors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({
    required this.plan,
    this.trialEnded = false,
    super.key,
  });

  final String plan;
  final bool trialEnded;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String? _selected;
  var _busy = false;
  String? _notice;
  late PlanTier _tier = PlanTier.tryParse(widget.plan) ?? PlanTier.alpha;

  PlanOffer get _card => PlanConfig.offerFor(_tier);

  CheckoutRequest get _request =>
      CheckoutRequest(planKey: _tier.name, planName: _card.name);

  Future<void> _activateDemo() async {
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) return;
    setState(() => _busy = true);
    final error = await ref
        .read(subscriptionRepositoryProvider)
        .activateDemoPlan(
          userId: userId,
          tier: _tier,
          now: ref.read(clockProvider).now(),
        );
    if (error == null) {
      await ref.read(authControllerProvider.notifier).refreshProfile();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      await showMaxxAlert(context, title: 'Could not activate', message: error);
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    await showMaxxAlert(
      context,
      title: 'Demo plan active',
      message:
          '${_card.name} is unlocked on this device. Demo only: no payment '
          'was taken. In the live app the payment provider confirms the '
          'payment and the server unlocks your plan.',
      action: 'START TRAINING',
    );
    if (mounted) context.go('/train');
  }

  Future<void> _checkout(PaymentProvider provider) async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    final result = await provider.startCheckout(_request);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = switch (result) {
        CheckoutOpened() =>
          'Finish paying on ${provider.label}. Your plan unlocks as soon as '
              '${provider.label} confirms the payment.',
        CheckoutNotConnected(:final message) => message,
        CheckoutFailed(:final message) => message,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final providers = ref.watch(paymentProvidersProvider);
    final demo = !ref.watch(remoteModeProvider);
    final request = _request;
    final selected = providers
        .where((provider) => provider.id == _selected)
        .firstOrNull;
    return MaxxPage(
      title: 'Checkout',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (widget.trialEnded) ...[
            const _Notice(
              icon: Icons.timer_off_outlined,
              text: 'Your free trial has ended. Choose a plan to keep going.',
            ),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 8,
            children: [
              for (final plan in PlanConfig.offers)
                GestureDetector(
                  onTap: () => setState(() {
                    _tier = plan.tier;
                    _notice = null;
                  }),
                  child: BadgeChip(
                    label: plan.name,
                    active: plan.tier == _tier,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _Panel(
            highlighted: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR PLAN', style: TextStyle(color: colors.gold)),
                const SizedBox(height: 6),
                Text(
                  request.planName,
                  style: const TextStyle(fontFamily: 'Cinzel', fontSize: 26),
                ),
                Text(
                  widget.trialEnded
                      ? _card.pricePerPeriod
                      : '${_card.pricePerPeriod} after your free trial',
                  style: TextStyle(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                for (final feature in Feature.includedIn(_tier))
                  _FeatureLine(label: feature.label, included: true),
              ],
            ),
          ),
          if (demo) ...[
            const SizedBox(height: 16),
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DEMO CHECKOUT', style: TextStyle(color: colors.gold)),
                  const SizedBox(height: 6),
                  const Text(
                    'This is the offline demo. No payment is taken: the plan '
                    'is unlocked on this device only, so you can explore it. '
                    'Real access is granted by the server after the payment '
                    'provider confirms payment.',
                  ),
                  const SizedBox(height: 12),
                  MaxxButton(
                    title: 'Activate demo plan',
                    loading: _busy,
                    onPressed: _activateDemo,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text('PAY WITH', style: TextStyle(color: colors.textMuted)),
          const SizedBox(height: 8),
          for (final provider in providers)
            _ProviderTile(
              provider: provider,
              connected: provider.checkoutUri(request) != null,
              selected: provider.id == _selected,
              onTap: () => setState(() {
                _selected = provider.id;
                _notice = null;
              }),
            ),
          const SizedBox(height: 12),
          MaxxButton(
            title: selected == null
                ? 'Choose a provider'
                : 'Continue to ${selected.label}',
            variant: demo
                ? MaxxButtonVariant.secondary
                : MaxxButtonVariant.primary,
            enabled: selected != null && !_busy,
            onPressed: () {
              if (selected != null) unawaited(_checkout(selected));
            },
          ),
          if (_notice != null) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(_notice!, textAlign: TextAlign.center),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            "Payments happen on the provider's own secure page. MAXX never "
            'sees your card details.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({
    required this.provider,
    required this.connected,
    required this.selected,
    required this.onTap,
  });

  final PaymentProvider provider;
  final bool connected;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label:
            '${provider.label}, ${connected ? 'connected' : 'not connected'}',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(MaxxRadius.lg),
          child: _Panel(
            highlighted: selected,
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? colors.gold : colors.textMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.label,
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        provider.description,
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
                BadgeChip(
                  label: connected ? 'Connected' : 'Not connected',
                  active: connected,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.highlighted = false});

  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(MaxxRadius.lg),
        border: Border.all(color: highlighted ? colors.gold : colors.border),
      ),
      child: child,
    );
  }
}

class RetentionScreen extends ConsumerWidget {
  const RetentionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(entitlementProvider);
    final colors = context.maxx;
    return MaxxPage(
      title: 'Your plan',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PlanStatusCard(),
          const SizedBox(height: 8),
          const Text('WHAT EACH PLAN UNLOCKS'),
          for (final tier in PlanTier.values) ...[
            const SizedBox(height: 12),
            Text(
              tier.label,
              style: TextStyle(
                color: access.tier == tier ? colors.gold : null,
                fontFamily: 'Cinzel',
                fontSize: 18,
              ),
            ),
            for (final feature in Feature.values)
              if (feature.minimumTier == tier)
                _FeatureLine(
                  label: feature.label,
                  included: access.can(feature),
                ),
          ],
          const SizedBox(height: 16),
          MaxxButton(
            title: 'COMPARE PLANS',
            onPressed: () => context.push('/plans'),
          ),
        ],
      ),
    );
  }
}
