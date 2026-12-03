import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/home/domain/progress.dart';
import 'package:maxx/features/track/domain/habit_streak.dart';

/// Streaks and progress: NoFap, training, XP and badges.
class TrackScreen extends ConsumerStatefulWidget {
  const TrackScreen({super.key});

  @override
  ConsumerState<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends ConsumerState<TrackScreen> {
  var _loading = true;
  String? _error;
  HabitStreak _nofap = const HabitStreak();
  JsonMap? _training;
  var _workouts = 0;
  List<JsonMap> _badges = const [];

  @override
  void initState() {
    super.initState();
    unawaited(Future<void>.microtask(_load));
  }

  Future<void> _load() async {
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) return;
    final repo = ref.read(contentRepositoryProvider);
    try {
      final nofap = await repo.streak(userId, 'nofap');
      final training = await repo.streak(userId, 'daily');
      final workouts = await repo.workoutCount(userId);
      final badges = await repo.badges(userId);
      if (!mounted) return;
      setState(() {
        _nofap = HabitStreak.fromRow(nofap);
        _training = training;
        _workouts = workouts;
        _badges = badges;
        _loading = false;
        _error = null;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load your progress. $error';
      });
    }
  }

  Future<void> _restart({required bool confirm}) async {
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) return;
    if (confirm) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: context.maxx.bgSurface,
          title: const Text('Start over?'),
          content: const Text(
            'Your current count goes back to day 0. Your best run is kept.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep going'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Start over'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    await ref
        .read(contentRepositoryProvider)
        .saveStreak(userId, 'nofap', _nofap.restartRow(DateTime.now()));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final profile = ref.watch(authControllerProvider).profile;
    final rank = rankAt(profile?.xp ?? 0, homeRankTiers);
    return Scaffold(
      backgroundColor: colors.bgPrimary,
      appBar: AppBar(
        title: const Text('Track'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const LoadingSpinner()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null)
                    ErrorMessage(message: _error!, onRetry: _load),
                  _NoFapCard(
                    streak: _nofap,
                    onStart: () => _restart(confirm: false),
                    onReset: () => _restart(confirm: true),
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    label: 'TRAINING STREAK',
                    value:
                        '${readInt(_training ?? const {}, 'current_streak')}'
                        ' days',
                    detail:
                        'Best ${readInt(_training ?? const {}, 'longest_streak')}'
                        ' days · $_workouts workouts logged',
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    label: 'RANK',
                    value: rank.name,
                    detail:
                        '${profile?.xp ?? 0} XP · next: ${rank.nextName} at '
                        '${rank.nextXp} XP',
                    progress: rank.progress,
                  ),
                  const SectionHeader(title: 'BADGES'),
                  if (_badges.isEmpty)
                    const EmptyState(
                      message: 'Finish a workout to earn your first badge.',
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final badge in _badges)
                          BadgeChip(
                            label: readString(
                              badge,
                              'name',
                              fallback: readString(badge, 'title'),
                            ),
                            active: true,
                          ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}

class _NoFapCard extends StatelessWidget {
  const _NoFapCard({
    required this.streak,
    required this.onStart,
    required this.onReset,
  });

  final HabitStreak streak;
  final VoidCallback onStart;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final now = DateTime.now();
    final days = streak.daysAt(now);
    final next = streak.nextMilestone(now);
    final since = streak.startedAt;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NOFAP STREAK', style: TextStyle(color: colors.gold)),
          const SizedBox(height: 8),
          Semantics(
            label: '$days days clean',
            child: Text(
              streak.isActive ? '$days ${days == 1 ? 'day' : 'days'}' : '—',
              style: const TextStyle(fontFamily: 'Cinzel', fontSize: 40),
            ),
          ),
          if (since != null)
            Text(
              'Since ${DateFormat.yMMMd().format(since)} · '
              'best ${streak.bestAt(now)} days',
              style: TextStyle(color: colors.textSecondary),
            ),
          if (streak.isActive && next != null) ...[
            const SizedBox(height: 12),
            GoldProgress(value: streak.progressAt(now)),
            const SizedBox(height: 4),
            Text(
              'Next milestone: $next days',
              style: TextStyle(color: colors.textMuted),
            ),
          ],
          const SizedBox(height: 16),
          if (streak.isActive)
            MaxxButton(
              title: 'Start over',
              variant: MaxxButtonVariant.secondary,
              onPressed: onReset,
            )
          else
            MaxxButton(title: 'Start today', onPressed: onStart),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => context.push('/emergency'),
              icon: const Icon(Icons.sos_outlined),
              label: const Text('Urge right now? Open SOS'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.detail,
    this.progress,
  });

  final String label;
  final String value;
  final String detail;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: colors.gold)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 24),
          ),
          Text(detail, style: TextStyle(color: colors.textSecondary)),
          if (progress != null) ...[
            const SizedBox(height: 10),
            GoldProgress(value: progress!),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(MaxxRadius.lg),
      ),
      child: child,
    );
  }
}
