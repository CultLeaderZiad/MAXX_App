import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/locale/locale_controller.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/home/domain/progress.dart';
import 'package:maxx/l10n/l10n.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<JsonMap> _tasks = const [
    {'id': '1', 'title': 'Complete a workout', 'xp': 40, 'completed': false},
    {'id': '2', 'title': 'Daily meditation', 'xp': 30, 'completed': false},
    {'id': '3', 'title': 'Log supplements', 'xp': 30, 'completed': false},
  ];
  String? _missionId;
  JsonMap? _wisdom;
  var _loading = true;
  int? _toast;

  Timer? _clock;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final auth = ref.read(authControllerProvider);
    final repo = ref.read(contentRepositoryProvider);
    final today = DateTime.now().toIso8601String().split('T').first;
    final userId = auth.userId;
    if (userId != null) {
      final mission = await repo.dailyMissions(userId, today);
      final tasks = mission == null ? null : mission['tasks'];
      if (tasks is List && tasks.isNotEmpty) {
        _missionId = readString(mission!, 'id');
        _tasks = asJsonList(tasks);
      }
    }
    _wisdom = await repo.wisdomFor(today);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggle(int index) async {
    final task = Map<String, Object?>.from(_tasks[index]);
    final done = readBool(task, 'completed');
    if (done) return;
    task['completed'] = true;
    setState(() {
      _tasks = [..._tasks]..[index] = task;
      _toast = readInt(task, 'xp');
    });
    final auth = ref.read(authControllerProvider);
    final userId = auth.userId;
    if (userId == null) return;
    final xp = (auth.profile?.xp ?? 0) + readInt(task, 'xp');
    await ref.read(authControllerProvider.notifier).updateProfile({'xp': xp});
    final missionId = _missionId;
    if (missionId != null && missionId.isNotEmpty) {
      await ref.read(contentRepositoryProvider).saveMissions(missionId, {
        'tasks': _tasks,
        'completed_count': _tasks
            .where((item) => readBool(item, 'completed'))
            .length,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = lookupAppLocalizations(ref.watch(localeControllerProvider));
    final colors = context.maxx;
    final profile = ref.watch(authControllerProvider).profile;
    final rank = rankAt(profile?.xp ?? 0, homeRankTiers);
    final created = DateTime.tryParse(profile?.createdAt ?? '');
    final end = DateTime.tryParse(profile?.trialEnd ?? '');
    final clock = TrialClock.remaining(trialEnd: end, createdAt: created);
    final daysLeft = trialDaysLeft(trialEnd: end, createdAt: created);
    if (_loading) {
      return const Scaffold(body: LoadingSpinner());
    }
    return Scaffold(
      backgroundColor: colors.bgPrimary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Text(
              strings.missionControl,
              style: const TextStyle(fontFamily: 'Cinzel', fontSize: 22),
            ),
            Text(profile?.displayName ?? 'OPERATIVE'),
            if (profile?.id == 'demo-user')
              Text(
                strings.demoBanner,
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
            const SizedBox(height: 12),
            Text(rank.name, style: TextStyle(color: colors.gold, fontSize: 20)),
            Text('PROGRESS TO ${rank.nextName}'),
            GoldProgress(value: rank.progress),
            Text(
              '${profile?.xp ?? 0} XP · streak ${profile?.streakDays ?? 0}d',
            ),
            const SizedBox(height: 12),
            Text(
              '7-DAY TRIAL REMAINING  ${clock.days}d ${clock.hoursLabel}:${clock.minutesLabel}:${clock.secondsLabel}',
            ),
            if (daysLeft > 0) ...[
              const SizedBox(height: 8),
              const Text('ALPHA ONBOARDING'),
              _link(
                context,
                'Complete Body Calculations',
                '/calculator?type=calorie',
                profile?.weightKg != null,
              ),
              _link(
                context,
                'Lock In Your Fitness Goals',
                '/goals',
                (profile?.goals.length ?? 0) > 0,
              ),
              _link(context, 'Watch Alpha Library Video', '/library', false),
            ],
            TrialBanner(daysLeft: daysLeft, plan: profile?.plan ?? 'trial'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _action(context, 'TRAIN', '/train'),
                _action(context, 'FOCUS', '/focus'),
                _action(context, 'SUPPS', '/supplements'),
                _action(context, 'LIBRARY', '/library'),
              ],
            ),
            const SizedBox(height: 16),
            const SectionHeader(title: 'ACTIVE MISSIONS'),
            for (var i = 0; i < _tasks.length; i++)
              CheckboxListTile(
                value: readBool(_tasks[i], 'completed'),
                title: Text(readString(_tasks[i], 'title')),
                subtitle: Text('+${readInt(_tasks[i], 'xp')} XP AWARD'),
                onChanged: (_) => _toggle(i),
              ),
            const SizedBox(height: 8),
            const SectionHeader(title: 'WISDOM OF THE ANCIENTS'),
            Text(
              readString(
                _wisdom ?? const {},
                'quote',
                fallback: readString(
                  _wisdom ?? const {},
                  'content',
                  fallback: 'Discipline is choosing what you want most.',
                ),
              ),
            ),
            Text(
              readString(
                _wisdom ?? const {},
                'author',
                fallback: 'THE ARCHITECT',
              ),
            ),
            if (_toast != null) XpToast(amount: _toast!),
          ],
        ),
      ),
    );
  }

  Widget _link(BuildContext context, String label, String path, bool done) {
    return ListTile(
      title: Text(label),
      trailing: Icon(done ? Icons.check : Icons.chevron_right),
      onTap: () => context.push(path),
    );
  }

  Widget _action(BuildContext context, String label, String path) {
    return SizedBox(
      width: 150,
      child: MaxxButton(
        title: label,
        variant: MaxxButtonVariant.secondary,
        onPressed: () => context.go(path),
      ),
    );
  }
}
