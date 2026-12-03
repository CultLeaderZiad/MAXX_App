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

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({this.initialTab, super.key});

  final String? initialTab;

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  late String _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab ?? 'Wisdom';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.maxx.bgPrimary,
      appBar: AppBar(
        title: const Text('Mind'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final tab in const [
                  'Wisdom',
                  'Confidence',
                  'Library',
                ])
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: GestureDetector(
                      onTap: () => setState(() => _tab = tab),
                      child: BadgeChip(label: tab, active: _tab == tab),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: switch (_tab) {
              'Confidence' => const _ConfidenceTab(),
              'Library' => const _LibraryTab(),
              _ => const _WisdomTab(),
            },
          ),
        ],
      ),
    );
  }
}

class _WisdomTab extends ConsumerStatefulWidget {
  const _WisdomTab();

  @override
  ConsumerState<_WisdomTab> createState() => _WisdomTabState();
}

class _WisdomTabState extends ConsumerState<_WisdomTab> {
  JsonMap? _card;
  List<JsonMap> _mentors = const [];
  List<JsonMap> _recent = const [];

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        final repo = ref.read(contentRepositoryProvider);
        final day = DateTime.now().toIso8601String().split('T').first;
        final card = await repo.wisdomFor(day);
        final mentors = await repo.mentors();
        final recent = await repo.recentWisdom();
        if (!mounted) return;
        setState(() {
          _card = card;
          _mentors = mentors;
          _recent = recent;
        });
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quote = readString(
      _card ?? const {},
      'quote',
      fallback: 'Discipline is not punishment. It is self-respect.',
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(title: "TODAY'S WISDOM DROP"),
        Text(quote, style: const TextStyle(fontSize: 18)),
        Text(
          readString(_card ?? const {}, 'author', fallback: 'MAXX Doctrine'),
        ),
        if (readString(_card ?? const {}, 'action_today').isNotEmpty)
          CaptainCard(child: Text(readString(_card!, 'action_today'))),
        TextButton(
          onPressed: () async {
            final id = readString(_card ?? const {}, 'id');
            final userId = ref.read(authControllerProvider).userId;
            if (id.isEmpty || userId == null) return;
            await ref
                .read(contentRepositoryProvider)
                .saveWisdomFavorite(userId, id);
          },
          child: const Text('Bookmark'),
        ),
        const SectionHeader(title: 'MENTOR PROFILES'),
        for (final mentor in _mentors)
          ListTile(
            title: Text(readString(mentor, 'name')),
            subtitle: Text(readString(mentor, 'title')),
            leading: Text(readString(mentor, 'avatar_emoji', fallback: '👤')),
          ),
        const SectionHeader(title: 'RECENT DROPS'),
        for (final card in _recent)
          ListTile(
            title: Text(readString(card, 'quote')),
            subtitle: Text(readString(card, 'author')),
          ),
      ],
    );
  }
}

class _ConfidenceTab extends ConsumerWidget {
  const _ConfidenceTab();

  /// The plan a module really needs: its own tier, but never below the
  /// tier that unlocks confidence modules at all.
  static PlanTier _needed(ModuleData module) {
    final feature = Feature.confidenceModules.minimumTier;
    return module.plan.includes(feature) ? module.plan : feature;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(entitlementProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final module in confidenceModules)
          ListTile(
            title: Text(module.title),
            subtitle: Text(
              '${module.duration} · ${_needed(module).label} · '
              '+${module.xp} XP',
            ),
            onTap: () {
              final needed = _needed(module);
              if (!access.canOpen(needed.name)) {
                ref
                    .read(premiumPromptProvider.notifier)
                    .show(access.upgradeMessage(needed));
                return;
              }
              showModalBottomSheet<void>(
                context: context,
                backgroundColor: context.maxx.bgSurface,
                builder: (context) => Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    children: [
                      Text(
                        module.title,
                        style: const TextStyle(
                          fontFamily: 'Cinzel',
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(module.content),
                      const SizedBox(height: 12),
                      Text('CHALLENGE\n${module.challenge}'),
                      const SizedBox(height: 12),
                      MaxxButton(
                        title: 'MARK COMPLETE · +${module.xp} XP',
                        onPressed: () async {
                          final userId = ref
                              .read(authControllerProvider)
                              .userId;
                          if (userId != null) {
                            await ref
                                .read(contentRepositoryProvider)
                                .logXp(
                                  userId: userId,
                                  amount: module.xp,
                                  reason: module.title,
                                );
                          }
                          if (context.mounted) Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _LibraryTab extends ConsumerStatefulWidget {
  const _LibraryTab();

  @override
  ConsumerState<_LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends ConsumerState<_LibraryTab> {
  var _videos = true;
  List<JsonMap> _items = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final repo = ref.read(contentRepositoryProvider);
    final rows = _videos ? await repo.activeVideos() : await repo.activeBooks();
    if (mounted) setState(() => _items = rows);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            TextButton(
              onPressed: () {
                setState(() => _videos = true);
                unawaited(_load());
              },
              child: const Text('VIDEOS'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _videos = false);
                unawaited(_load());
              },
              child: const Text('BOOKS'),
            ),
          ],
        ),
        Expanded(
          child: _items.isEmpty
              ? EmptyState(
                  message: _videos
                      ? 'No videos match this filter.'
                      : 'No books match this filter.',
                )
              : ListView(
                  children: [
                    for (final item in _items)
                      ListTile(
                        title: Text(readString(item, 'title')),
                        subtitle: Text(
                          readString(item, _videos ? 'creator' : 'author'),
                        ),
                        onTap: () {
                          final id = readString(item, 'id');
                          unawaited(
                            context.push(
                              _videos
                                  ? '/library-video?id=$id'
                                  : '/library-book?id=$id',
                            ),
                          );
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
