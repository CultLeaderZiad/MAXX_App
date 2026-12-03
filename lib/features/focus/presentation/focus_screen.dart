import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/network/backend_api.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/plans/domain/plan_gate.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({this.initialTab, this.scenario, super.key});

  final String? initialTab;
  final String? scenario;

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  late String _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.scenario == null
        ? (widget.initialTab ?? 'Wisdom')
        : 'Convo Lab';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.maxx.bgPrimary,
      appBar: AppBar(
        title: const Text('Focus'),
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
                  'Convo Lab',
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
              'Convo Lab' => _ConvoTab(initialScenario: widget.scenario),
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
    });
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gate = PlanGate(ref.watch(authControllerProvider).profile);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final module in confidenceModules)
          ListTile(
            title: Text(module.title),
            subtitle: Text(
              '${module.duration} · ${module.plan} · +${module.xp} XP',
            ),
            onTap: () {
              final blocked = gate.gateMessage(module.plan);
              if (blocked != null) {
                ref.read(premiumPromptProvider.notifier).show(blocked);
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

class _ConvoTab extends ConsumerStatefulWidget {
  const _ConvoTab({this.initialScenario});

  final String? initialScenario;

  @override
  ConsumerState<_ConvoTab> createState() => _ConvoTabState();
}

class _ConvoTabState extends ConsumerState<_ConvoTab> {
  String _filter = 'all';
  ScenarioData? _scenario;
  final _messages = <JsonMap>[];
  final _input = TextEditingController();
  final _apiKey = TextEditingController();
  var _model = 'gemini-2.0-flash';
  var _sending = false;

  @override
  void initState() {
    super.initState();
    final storedKey = ref
        .read(keyValueStoreProvider)
        .getString('maxx_convo_api_key');
    final storedModel = ref
        .read(keyValueStoreProvider)
        .getString('maxx_convo_model');
    if (storedKey != null) _apiKey.text = storedKey;
    if (storedModel != null && storedModel.isNotEmpty) _model = storedModel;
    if (widget.initialScenario != null) {
      for (final scenario in convoScenarios) {
        if (scenario.id == widget.initialScenario) _scenario = scenario;
      }
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _apiKey.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final scenario = _scenario;
    if (scenario == null || text.trim().isEmpty) return;
    final gate = PlanGate(ref.read(authControllerProvider).profile);
    final blocked = gate.gateMessage('convo_lab');
    if (blocked != null && !gate.canAccess('convo_lab')) {
      ref.read(premiumPromptProvider.notifier).show(blocked);
      return;
    }
    setState(() => _sending = true);
    final history = [
      for (final message in _messages)
        {
          'role': readString(message, 'role'),
          'content': readString(message, 'content'),
        },
    ];
    setState(() {
      _messages.add({'role': 'user', 'content': text.trim()});
    });
    _input.clear();
    try {
      final session = ref.read(authRepositoryProvider).currentSession();
      final api = BackendApi(token: session?.accessToken);
      final reply = await api.post('/api/conversation', {
        'scenario': scenario.id,
        'messages': history,
        'user_message': text.trim(),
        'api_key': _apiKey.text.isEmpty ? null : _apiKey.text,
        'model': _model,
      });
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': readString(
            reply,
            'reply',
            fallback: readString(
              reply,
              'message',
              fallback: 'Let me think about that...',
            ),
          ),
        });
      });
    } on BackendException catch (error) {
      setState(() {
        _messages.add({'role': 'assistant', 'content': error.message});
      });
    } on Exception {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': 'Let me think about that...',
        });
      });
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final scenario = _scenario;
    if (scenario == null) {
      final visible = convoScenarios.where(
        (item) => _filter == 'all' || item.category == _filter,
      );
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('AI ENGINE SETTINGS'),
          MaxxField(label: 'OPTIONAL GEMINI KEY', controller: _apiKey),
          const SizedBox(height: 8),
          DropdownButton<String>(
            value: _model,
            items: const [
              DropdownMenuItem(
                value: 'gemini-2.0-flash',
                child: Text('gemini-2.0-flash'),
              ),
              DropdownMenuItem(
                value: 'gemini-1.5-pro',
                child: Text('gemini-1.5-pro'),
              ),
            ],
            onChanged: (value) => setState(() => _model = value ?? _model),
          ),
          TextButton(
            onPressed: () async {
              final store = ref.read(keyValueStoreProvider);
              await store.setString('maxx_convo_api_key', _apiKey.text);
              await store.setString('maxx_convo_model', _model);
            },
            child: const Text('SAVE CONFIGURATION'),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final filter in const [
                'all',
                'mentor',
                'dating',
                'social',
                'professional',
              ])
                GestureDetector(
                  onTap: () => setState(() => _filter = filter),
                  child: BadgeChip(label: filter, active: _filter == filter),
                ),
            ],
          ),
          for (final item in visible)
            ListTile(
              title: Text(item.title),
              subtitle: Text(
                '${item.difficulty} · ${item.plan} · ${item.description}',
              ),
              onTap: () => setState(() => _scenario = item),
            ),
        ],
      );
    }
    return Column(
      children: [
        ListTile(
          title: Text(scenario.title),
          trailing: IconButton(
            onPressed: () => setState(() {
              _scenario = null;
              _messages.clear();
            }),
            icon: const Icon(Icons.close),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final message in _messages)
                Align(
                  alignment: readString(message, 'role') == 'user'
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    color: context.maxx.bgSurface,
                    child: Text(readString(message, 'content')),
                  ),
                ),
              if (_sending) const LoadingSpinner(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  decoration: const InputDecoration(
                    hintText: 'Message Agent...',
                  ),
                ),
              ),
              IconButton(
                onPressed: () async {
                  final file = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 50,
                  );
                  if (file == null) return;
                  final bytes = await file.readAsBytes();
                  await _send('See the attached image.');
                  if (!mounted) return;
                  setState(() {
                    _messages.add({
                      'role': 'user',
                      'content': base64Encode(bytes).substring(0, 12),
                    });
                  });
                },
                icon: const Icon(Icons.image_outlined),
              ),
              IconButton(
                onPressed: _sending ? null : () => _send(_input.text),
                icon: const Icon(Icons.send),
              ),
            ],
          ),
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
    _load();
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
                _load();
              },
              child: const Text('VIDEOS'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _videos = false);
                _load();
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
                          context.push(
                            _videos
                                ? '/library-video?id=$id'
                                : '/library-book?id=$id',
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
