import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/network/backend_api.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/result/result.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/exercise/domain/youtube_catalog.dart';
import 'package:maxx/features/plans/domain/plan_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SocialScreen extends ConsumerStatefulWidget {
  const SocialScreen({super.key});

  @override
  ConsumerState<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends ConsumerState<SocialScreen> {
  var _tab = 'Brotherhood';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.maxx.bgPrimary,
      appBar: AppBar(
        title: const Text('Social'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final tab in const ['Audit', 'Dating IQ', 'Brotherhood'])
                  TextButton(
                    onPressed: () => setState(() => _tab = tab),
                    child: Text(
                      tab,
                      style: TextStyle(
                        color: _tab == tab ? context.maxx.gold : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: switch (_tab) {
              'Audit' => const _AuditTab(),
              'Dating IQ' => const _DatingTab(),
              _ => const _FeedTab(),
            },
          ),
        ],
      ),
    );
  }
}

class _FeedTab extends ConsumerStatefulWidget {
  const _FeedTab();

  @override
  ConsumerState<_FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends ConsumerState<_FeedTab> {
  List<JsonMap> _posts = const [];
  var _oldest = false;
  var _toast = false;
  final _text = TextEditingController();
  var _type = 'win';
  String? _image;
  RealtimeChannel? _channel;
  ContentRepository? _repo;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
    _repo = ref.read(contentRepositoryProvider);
    _channel = _repo!.listen(
      name: 'brotherhood',
      table: 'community_posts',
      event: PostgresChangeEvent.insert,
      onChange: (payload) {
        final row = asJsonMap(payload.newRecord);
        if (row != null && readBool(row, 'is_flagged')) return;
        _load();
      },
    );
  }

  @override
  void dispose() {
    final channel = _channel;
    if (channel != null) {
      _repo?.stop(channel);
    }
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await ref
        .read(contentRepositoryProvider)
        .posts(oldest: _oldest);
    if (mounted) setState(() => _posts = rows);
  }

  Future<void> _post() async {
    final content = _text.text.trim();
    if (content.isEmpty) return;
    if (containsBlockedKeyword(content)) {
      await showMaxxAlert(
        context,
        title: 'Blocked',
        message: 'Keyword blocked',
      );
      return;
    }
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) return;
    final token = ref
        .read(authRepositoryProvider)
        .currentSession()
        ?.accessToken;
    if (token != null) {
      final verdict = await BackendApi(token: token)
          .post('/api/moderate-post', {
            'content': content,
          });
      if (verdict is Ok<JsonMap>) {
        final approved = verdict.value['approved'];
        if (approved is bool && !approved) {
          if (!mounted) return;
          await showMaxxAlert(
            context,
            title: 'Blocked',
            message: readString(
              verdict.value,
              'reason',
              fallback: 'Guidelines.',
            ),
          );
          return;
        }
      }
    }
    final anon = 'Alpha_${Random().nextInt(9000) + 1000}';
    await ref.read(contentRepositoryProvider).createPost({
      'user_id': userId,
      'content': content,
      'post_type': _type,
      'anon_display_name': anon,
      'respect_count': 0,
      'is_flagged': false,
      'image_url': _image,
    });
    _text.clear();
    setState(() {
      _toast = true;
      _image = null;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() => _oldest = false);
                  _load();
                },
                child: const Text('Latest'),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _oldest = true);
                  _load();
                },
                child: const Text('Oldest'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _posts.isEmpty
              ? const EmptyState(message: 'The feed is empty.')
              : ListView(
                  children: [
                    for (final post in _posts)
                      ListTile(
                        title: Text(
                          readString(
                            post,
                            'anon_display_name',
                            fallback: 'Brother',
                          ),
                        ),
                        subtitle: Text(readString(post, 'content')),
                        leading: readString(post, 'image_url').isEmpty
                            ? null
                            : const Icon(Icons.image),
                        trailing: TextButton(
                          onPressed: () async {
                            final userId = ref
                                .read(authControllerProvider)
                                .userId;
                            final id = readString(post, 'id');
                            if (userId == null || id.isEmpty) return;
                            final repo = ref.read(contentRepositoryProvider);
                            if (await repo.alreadyRespected(userId, id)) return;
                            await repo.respect(
                              userId,
                              id,
                              readInt(post, 'respect_count') + 1,
                            );
                            await _load();
                          },
                          child: Text(
                            'Respect ${readInt(post, 'respect_count')}',
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        if (_toast) const XpToast(amount: 10),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  maxLength: 500,
                  decoration: const InputDecoration(hintText: 'Broadcast'),
                ),
              ),
              DropdownButton<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'win', child: Text('win')),
                  DropdownMenuItem(
                    value: 'milestone',
                    child: Text('milestone'),
                  ),
                  DropdownMenuItem(value: 'insight', child: Text('insight')),
                ],
                onChanged: (value) => setState(() => _type = value ?? 'win'),
              ),
              IconButton(
                onPressed: () async {
                  final file = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 70,
                  );
                  if (file == null) return;
                  final bytes = await file.readAsBytes();
                  setState(
                    () => _image =
                        'data:image/jpeg;base64,${base64Encode(bytes)}',
                  );
                },
                icon: Icon(_image == null ? Icons.image_outlined : Icons.image),
              ),
              IconButton(onPressed: _post, icon: const Icon(Icons.send)),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuditTab extends ConsumerStatefulWidget {
  const _AuditTab();

  @override
  ConsumerState<_AuditTab> createState() => _AuditTabState();
}

class _AuditTabState extends ConsumerState<_AuditTab> {
  final _bio = TextEditingController();
  var _platform = 'Instagram';
  var _busy = false;
  JsonMap? _result;

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  Future<void> _analyse() async {
    setState(() => _busy = true);
    if (!Env.hasBackend) {
      setState(() {
        _result = localProfileAudit(_platform, _bio.text);
        _busy = false;
      });
      return;
    }
    final session = ref.read(authRepositoryProvider).currentSession();
    final data = await BackendApi(token: session?.accessToken)
        .post('/api/profile-audit', {
          'platform': _platform,
          'bio': _bio.text,
        });
    setState(() {
      _result = switch (data) {
        Ok(:final value) => value,
        Err(:final failure) => {
          'score': 5,
          'strengths': ['Has some personality'],
          'improvements': [failure.message],
          'rewritten_bio': _bio.text,
          'quick_wins': ['Add one specific detail'],
        },
      };
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButton<String>(
          value: _platform,
          items: const [
            DropdownMenuItem(value: 'Instagram', child: Text('Instagram')),
            DropdownMenuItem(value: 'TikTok', child: Text('TikTok')),
            DropdownMenuItem(value: 'Twitter', child: Text('Twitter')),
            DropdownMenuItem(value: 'LinkedIn', child: Text('LinkedIn')),
            DropdownMenuItem(value: 'Tinder', child: Text('Tinder')),
          ],
          onChanged: (value) => setState(() => _platform = value ?? _platform),
        ),
        MaxxField(label: 'BIO', controller: _bio, maxLines: 4),
        const SizedBox(height: 12),
        MaxxButton(
          title: _busy ? 'ANALYSING...' : 'ANALYSE PROFILE',
          loading: _busy,
          onPressed: _analyse,
        ),
        if (result != null) ...[
          Text('Profile Score ${readDouble(result, 'score')} / 10'),
          Text('Strengths: ${readStringList(result, 'strengths').join(', ')}'),
          Text(
            'Improvements: ${readStringList(result, 'improvements').join(', ')}',
          ),
          Text('Rewritten: ${readString(result, 'rewritten_bio')}'),
          Text(
            'Quick wins: ${readStringList(result, 'quick_wins').join(', ')}',
          ),
        ],
      ],
    );
  }
}

class _DatingTab extends ConsumerWidget {
  const _DatingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const lessons = [
      ('01', 'The Approach', 'cold_approach', 'trial'),
      ('02', 'Texting Game', 'texting_game', 'sigma'),
      ('03', 'First Date Logistics', 'first_date', 'trial'),
      ('04', 'Escalation', 'number_close', 'alpha'),
    ];
    final gate = PlanGate(ref.watch(authControllerProvider).profile);
    return ListView(
      children: [
        for (final lesson in lessons)
          ListTile(
            leading: Text(lesson.$1),
            title: Text(lesson.$2),
            subtitle: Text(lesson.$4),
            onTap: () {
              final blocked = gate.gateMessage(lesson.$4);
              if (blocked != null) {
                ref.read(premiumPromptProvider.notifier).show(blocked);
                return;
              }
              context.go('/focus?scenario=${lesson.$3}');
            },
          ),
      ],
    );
  }
}

/// Score card used when no remote API is configured.
JsonMap localProfileAudit(String platform, String bio) {
  final trimmed = bio.trim();
  final words = trimmed
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .length;
  final hasNumber = RegExp(r'\d').hasMatch(trimmed);
  final score = (4 + (words >= 12 ? 3 : 1) + (hasNumber ? 1 : 0)).clamp(1, 10);
  final rewritten = trimmed.isEmpty
      ? 'Training four days. One page at night. $platform stays quiet until the work is done.'
      : trimmed;
  return {
    'score': score,
    'strengths': ['Reads like a person, not a slogan'],
    'improvements': ['Name one thing you do this week'],
    'rewritten_bio': rewritten,
    'quick_wins': ['Cut one vague adjective', 'Add a number'],
  };
}
