import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/home/domain/progress.dart';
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
  var _method = 'apple_pay';
  var _loading = false;

  Future<void> _start() async {
    setState(() => _loading = true);
    final userId = ref.read(authControllerProvider).userId;
    if (userId != null) {
      await ref.read(authControllerProvider.notifier).updateProfile({
        'plan': widget.plan.toLowerCase(),
        'trial_start': DateTime.now().toIso8601String(),
        'trial_end': DateTime.now()
            .add(const Duration(days: 7))
            .toIso8601String(),
      });
    }
    if (!mounted) return;
    setState(() => _loading = false);
    unawaited(HapticFeedback.mediumImpact());
    await showMaxxAlert(
      context,
      title: 'Welcome to MAXX',
      message:
          'Your 7-day free trial for ${widget.plan.toUpperCase()} has started!',
      action: 'START TRAINING',
    );
    if (mounted) context.go('/train');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return MaxxPage(
      title: 'Checkout',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Selected Plan  ${widget.plan.toUpperCase()}  ${widget.price}'),
          const SizedBox(height: 8),
          const Text(
            '7-Day Free Trial. No card is charged in this build. Billing starts after 7 days once a real processor is connected.',
          ),
          const SizedBox(height: 16),
          const Text('PAYMENT METHOD'),
          RadioGroup<String>(
            onChanged: (value) => setState(() => _method = value ?? _method),
            groupValue: _method,
            child: Column(
              children: [
                for (final method in const [
                  ('apple_pay', 'Apple Pay', 'Recommended'),
                  ('stripe', 'Stripe', ''),
                  ('paypal', 'PayPal', ''),
                ])
                  RadioListTile<String>(
                    value: method.$1,
                    title: Text(method.$2),
                    subtitle: method.$3.isEmpty ? null : Text(method.$3),
                  ),
              ],
            ),
          ),
          const Text('SSL Encrypted · Secure Payments · Cancel Anytime'),
          const SizedBox(height: 16),
          MaxxButton(
            title: _loading ? 'ACTIVATING...' : 'START MY 7 FREE DAYS',
            loading: _loading,
            onPressed: _start,
          ),
          const SizedBox(height: 8),
          Text(
            'By clicking Start Trial, you agree to the Terms of Service. Selected method $_method is recorded only in the UI.',
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
        ],
      ),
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
      title: 'Retention Protocol',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('FREE TRIAL TIME REMAINING'),
          Text(
            '${clock.days} DAYS  ${clock.hoursLabel} HRS  ${clock.minutesLabel} MIN  ${clock.secondsLabel} SEC',
            style: TextStyle(color: context.maxx.gold, fontSize: 18),
          ),
          const SizedBox(height: 16),
          const Text('DAILY PLAN CHECKLISTS'),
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
