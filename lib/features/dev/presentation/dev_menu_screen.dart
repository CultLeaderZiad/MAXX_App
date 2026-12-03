import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/time/clock.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';

/// Developer tools for testing the free trial locally. Only reachable in
/// debug builds of the offline demo (`devToolsEnabledProvider`); the route
/// does not exist in release builds. Open it from Settings.
class DevMenuScreen extends ConsumerWidget {
  const DevMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.maxx;
    final access = ref.watch(entitlementProvider);
    final auth = ref.watch(authControllerProvider);
    final offset = ref.watch(devClockOffsetProvider);
    final clock = ref.watch(devClockOffsetProvider.notifier);
    final now = ref.watch(clockProvider).now();
    final trialEnd = access.trialEnd?.toLocal();
    final format = DateFormat('EEE d MMM, HH:mm');

    Future<void> run(Future<void> Function() action, String done) async {
      await action();
      await ref.read(authControllerProvider.notifier).refreshProfile();
      ref.read(clockTickProvider.notifier).bump();
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(done)));
      }
    }

    Future<void> moveTo(DateTime target, String done) => run(
      () => clock.set(offset + target.difference(now)),
      done,
    );

    Future<void> updateProfile(Map<String, Object?> values) async {
      await ref.read(authControllerProvider.notifier).updateProfile(values);
    }

    return MaxxPage(
      title: 'DEV MENU',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CaptainCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEBUG BUILD ONLY',
                  style: TextStyle(color: colors.orange, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text('App clock: ${format.format(now)}'),
                Text('Clock offset: ${_describe(offset)}'),
                Text('Access: ${access.state.name}'),
                Text('Plan: ${access.chosenTier?.label ?? 'none'}'),
                Text(
                  'Trial ends: '
                  '${trialEnd == null ? '-' : format.format(trialEnd)}',
                ),
                Text('Admin: ${access.isAdmin ? 'yes' : 'no'}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _Heading('TRIAL CLOCK'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, by) in const [
                ('+1 hour', Duration(hours: 1)),
                ('+1 day', Duration(days: 1)),
                ('+3 days', Duration(days: 3)),
              ])
                OutlinedButton(
                  onPressed: () =>
                      run(() => clock.advance(by), 'Clock moved $label'),
                  child: Text(label),
                ),
            ],
          ),
          const SizedBox(height: 8),
          MaxxButton(
            title: '1 minute before trial ends',
            variant: MaxxButtonVariant.secondary,
            enabled: trialEnd != null,
            onPressed: trialEnd == null
                ? null
                : () => moveTo(
                    access.trialEnd!.subtract(const Duration(minutes: 1)),
                    'One minute of trial left',
                  ),
          ),
          const SizedBox(height: 8),
          MaxxButton(
            title: 'End trial now',
            variant: MaxxButtonVariant.danger,
            enabled: trialEnd != null,
            onPressed: trialEnd == null
                ? null
                : () async {
                    await moveTo(
                      access.trialEnd!.add(const Duration(minutes: 1)),
                      'Trial ended',
                    );
                    // Home redirects to checkout now that access is gone.
                    if (context.mounted) context.go('/home');
                  },
          ),
          const SizedBox(height: 8),
          MaxxButton(
            title: 'Reset clock to real time',
            variant: MaxxButtonVariant.secondary,
            onPressed: () => run(() => clock.set(Duration.zero), 'Clock reset'),
          ),
          const SizedBox(height: 24),
          const _Heading('ACCOUNT'),
          MaxxButton(
            title: 'Restart trial (clear plan)',
            variant: MaxxButtonVariant.secondary,
            onPressed: () => run(() async {
              await clock.set(Duration.zero);
              await updateProfile({
                'plan': null,
                'subscription_status': SubscriptionStatus.none,
                'trial_start': null,
                'trial_end': null,
                'plan_source': null,
                'plan_activated_at': null,
              });
            }, 'Plan cleared. Pick a plan to start a new trial.'),
          ),
          SwitchListTile(
            title: const Text('Admin access'),
            subtitle: const Text(
              'Admins see everything. Turn off to test plan gating with '
              'the demo account.',
            ),
            value: auth.profile?.isAdmin ?? false,
            onChanged: (admin) => run(
              () => updateProfile({
                'role': admin ? UserRole.admin : UserRole.user,
              }),
              admin ? 'Admin access on' : 'Admin access off',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Demo data lives on this device. Plan, trial and role changes '
            'here only work because the demo has no server; a real backend '
            'owns these fields.',
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  static String _describe(Duration offset) {
    if (offset == Duration.zero) return 'none (real time)';
    final sign = offset.isNegative ? '-' : '+';
    final abs = offset.abs();
    return '$sign${abs.inDays}d ${abs.inHours % 24}h ${abs.inMinutes % 60}m';
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: context.maxx.textSecondary,
          fontSize: 12,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
