import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';

class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  var _tab = 'Jaw & Face';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.maxx.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "The Captain's Gym",
                style: TextStyle(fontFamily: 'Cinzel', fontSize: 22),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final tab in const [
                    'Jaw & Face',
                    'Body',
                    'Posture',
                    'Nutrition',
                    'Guides',
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GestureDetector(
                        onTap: () => setState(() => _tab = tab),
                        child: BadgeChip(label: tab, active: _tab == tab),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    return switch (_tab) {
      'Body' => const _Programs(category: 'body', calculators: true),
      'Posture' => const _Programs(category: 'posture'),
      'Nutrition' => const _Nutrition(),
      'Guides' => const _Guides(),
      _ => const _Programs(category: 'jaw_face'),
    };
  }
}

class _Programs extends ConsumerStatefulWidget {
  const _Programs({required this.category, this.calculators = false});

  final String category;
  final bool calculators;

  @override
  ConsumerState<_Programs> createState() => _ProgramsState();
}

class _ProgramsState extends ConsumerState<_Programs> {
  List<JsonMap> _programs = const [];
  Map<String, List<JsonMap>> _exercises = const {};
  var _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(Future<void>.microtask(_load));
  }

  Future<void> _load() async {
    final repo = ref.read(contentRepositoryProvider);
    final programs = await repo.programs(widget.category);
    final ids = [for (final program in programs) readString(program, 'id')];
    final exercises = await repo.exercisesFor(ids);
    final grouped = <String, List<JsonMap>>{};
    for (final exercise in exercises) {
      grouped
          .putIfAbsent(readString(exercise, 'program_id'), () => [])
          .add(exercise);
    }
    if (!mounted) return;
    setState(() {
      _programs = programs;
      _exercises = grouped;
      _loading = false;
      _error = programs.isEmpty && !repo.isReady
          ? 'Connect Supabase to load programs.'
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingSpinner();
    final profile = ref.watch(authControllerProvider).profile;
    final access = ref.watch(entitlementProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.calculators) ...[
          const SectionHeader(title: 'BODY CALCULATORS'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final calc in calculatorTypes)
                ActionChip(
                  label: Text(calc.label),
                  onPressed: () => context.push('/calculator?type=${calc.key}'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Weight ${profile?.weightKg ?? '—'} · Height ${profile?.heightCm ?? '—'}',
          ),
          TextButton(
            onPressed: () async {
              final userId = profile?.id;
              if (userId == null) return;
              await ref.read(contentRepositoryProvider).clearCalculator(userId);
              await ref.read(authControllerProvider.notifier).updateProfile({
                'height_cm': null,
                'weight_kg': null,
                'sleep_hours': null,
                'activity_level': null,
              });
            },
            child: const Text('RESET STATS'),
          ),
        ],
        if (_error != null) ErrorMessage(message: _error!, onRetry: _load),
        if (_programs.isEmpty) const EmptyState(message: 'Content coming soon'),
        for (final program in _programs) ...[
          Text(
            readString(program, 'title'),
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 18),
          ),
          Text(readString(program, 'subtitle')),
          for (final exercise
              in _exercises[readString(program, 'id')] ?? const <JsonMap>[])
            ListTile(
              title: Text(
                readString(
                  exercise,
                  'name',
                  fallback: readString(exercise, 'title'),
                ),
              ),
              subtitle: Text(
                '${readInt(exercise, 'sets', fallback: 3)} sets · +${readInt(exercise, 'xp_reward', fallback: 30)} XP',
              ),
              onTap: () {
                final requiredPlan = readString(
                  program,
                  'required_plan',
                  fallback: PlanTier.grind.name,
                );
                final locked =
                    (profile?.powerLevel ?? 0) <
                        readInt(program, 'unlock_level') ||
                    !access.canOpen(requiredPlan);
                if (locked) {
                  ref
                      .read(premiumPromptProvider.notifier)
                      .show(
                        access.upgradeMessage(PlanTier.required(requiredPlan)),
                      );
                  return;
                }
                final id = readString(exercise, 'id');
                final name = Uri.encodeComponent(
                  readString(
                    exercise,
                    'name',
                    fallback: readString(exercise, 'title'),
                  ),
                );
                unawaited(
                  context.push(
                    '/exercise?id=$id&name=$name&sets=${readInt(exercise, 'sets', fallback: 3)}&rest=${readInt(exercise, 'rest_seconds', fallback: 30)}&xp=${readInt(exercise, 'xp_reward', fallback: 30)}&youtube=${readString(exercise, 'youtube_id')}&swap=${Uri.encodeComponent(readString(exercise, 'home_swap'))}&swapYoutube=${readString(exercise, 'home_swap_youtube_id')}',
                  ),
                );
              },
            ),
        ],
        const SizedBox(height: 12),
        const Text('Natural Max — No TRT · No PEDs · No Steroids'),
      ],
    );
  }
}

class _Nutrition extends ConsumerStatefulWidget {
  const _Nutrition();

  @override
  ConsumerState<_Nutrition> createState() => _NutritionState();
}

class _NutritionState extends ConsumerState<_Nutrition> {
  List<JsonMap> _guides = const [];

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        final rows = await ref
            .read(contentRepositoryProvider)
            .guides('nutrition_guides');
        if (mounted) setState(() => _guides = rows);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(title: 'FOODS TO AVOID'),
        Text(foodsToAvoid.join(' · ')),
        const SectionHeader(title: 'FUEL YOUR BODY'),
        Text(fuelFoods.join(' · ')),
        TextButton(
          onPressed: () => context.push('/supplements'),
          child: const Text('BUILD STACK'),
        ),
        for (final guide in _guides)
          ExpansionTile(
            title: Text(readString(guide, 'title')),
            subtitle: Text(readString(guide, 'subtitle')),
            children: [Text(readString(guide, 'body_text'))],
          ),
      ],
    );
  }
}

class _Guides extends ConsumerStatefulWidget {
  const _Guides();

  @override
  ConsumerState<_Guides> createState() => _GuidesState();
}

class _GuidesState extends ConsumerState<_Guides> {
  List<JsonMap> _guides = const [];

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        final rows = await ref
            .read(contentRepositoryProvider)
            .guides('looksmaxx_guides');
        if (mounted) setState(() => _guides = rows);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Knowledge is only power if applied.'),
        if (_guides.isEmpty) const EmptyState(message: 'Content coming soon'),
        for (final guide in _guides)
          ExpansionTile(
            title: Text(readString(guide, 'title')),
            subtitle: Text(
              readString(
                guide,
                'subtitle',
                fallback: readString(guide, 'category'),
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(readString(guide, 'content')),
              ),
            ],
          ),
      ],
    );
  }
}
