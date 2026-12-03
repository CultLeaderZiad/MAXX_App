import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/home/domain/progress.dart';
import 'package:maxx/features/payments/data/payment_providers.dart';
import 'package:maxx/features/payments/domain/payment_provider.dart';
import 'package:maxx/features/plans/domain/plan_gate.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return MaxxPage(
      title: 'CHOOSE YOUR PATH',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final plan in planCards)
            Container(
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
                  if (plan.popular)
                    const BadgeChip(label: 'MOST POPULAR', active: true),
                  Text(
                    plan.name,
                    style: const TextStyle(fontFamily: 'Cinzel', fontSize: 28),
                  ),
                  Text(plan.tagline, style: TextStyle(color: colors.textMuted)),
                  Text(
                    '${plan.price} / month',
                    style: TextStyle(color: colors.gold, fontSize: 20),
                  ),
                  const Text('7 DAYS FREE'),
                  for (final feature in plan.features)
                    Text(
                      '• $feature',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  for (final missing in plan.excluded)
                    Text(
                      '• $missing',
                      style: TextStyle(
                        color: colors.textMuted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  const SizedBox(height: 12),
                  MaxxButton(
                    title: 'Start Free Trial',
                    onPressed: () {
                      unawaited(HapticFeedback.mediumImpact());
                      unawaited(
                        context.push(
                          '/payment?plan=${plan.key}&price=${Uri.encodeComponent(plan.price)}',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({required this.plan, required this.price, super.key});

  final String plan;
  final String price;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String? _selected;
  var _busy = false;
  String? _notice;

  CheckoutRequest get _request {
    final card = planCards.where((plan) => plan.key == widget.plan);
    return CheckoutRequest(
      planKey: widget.plan,
      planName: card.isEmpty ? widget.plan.toUpperCase() : card.first.name,
    );
  }

  Future<void> _activateDemo() async {
    setState(() => _busy = true);
    final error = await ref.read(authControllerProvider.notifier).updateProfile(
      {
        'plan': widget.plan.toLowerCase(),
        'trial_start': DateTime.now().toIso8601String(),
        'trial_end': DateTime.now()
            .add(const Duration(days: 7))
            .toIso8601String(),
      },
    );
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
          '${_request.planName} is unlocked on this device for 7 days. '
          'No payment was taken.',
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
                  '${widget.price} / month after a 7-day free trial',
                  style: TextStyle(color: colors.textSecondary),
                ),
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
                    'is unlocked on this device only, so you can explore it.',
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
    final profile = ref.watch(authControllerProvider).profile;
    final created = DateTime.tryParse(profile?.createdAt ?? '');
    final end = DateTime.tryParse(profile?.trialEnd ?? '');
    final clock = TrialClock.remaining(trialEnd: end, createdAt: created);
    return MaxxPage(
      title: 'Your plan',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('FREE TRIAL TIME REMAINING'),
          Text(
            '${clock.days} DAYS  ${clock.hoursLabel} HRS  ${clock.minutesLabel} MIN  ${clock.secondsLabel} SEC',
            style: TextStyle(color: context.maxx.gold, fontSize: 18),
          ),
          const SizedBox(height: 16),
          const Text('WHAT EACH PLAN UNLOCKS'),
          for (final protocol in protocols) ...[
            const SizedBox(height: 12),
            Text(protocol.label),
            for (final item in (protocol.detail ?? '').split('|'))
              Text('• $item'),
            if (protocol.key != 'trial')
              TextButton(
                onPressed: () {
                  final gate = PlanGate(
                    ref.read(authControllerProvider).profile,
                  );
                  final message = gate.gateMessage(protocol.key);
                  if (message != null) {
                    ref.read(premiumPromptProvider.notifier).show(message);
                  }
                },
                child: const Text('UPGRADE'),
              ),
          ],
          MaxxButton(
            title: 'MANAGE SUBSCRIPTION',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}
