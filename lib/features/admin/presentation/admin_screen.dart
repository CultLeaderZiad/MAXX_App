import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  var _tab = 'Users';
  final _query = TextEditingController();
  List<JsonMap> _rows = const [];
  String? _note;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final rows = await ref
        .read(contentRepositoryProvider)
        .adminUsers(_query.text.trim());
    if (mounted) setState(() => _rows = rows);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authControllerProvider).profile;
    if (profile?.isAdmin != true) {
      return const MaxxPage(
        title: 'SUPER ADMIN',
        body: EmptyState(message: 'ACCESS DENIED'),
      );
    }
    return MaxxPage(
      title: 'SUPER ADMIN',
      body: Column(
        children: [
          const Text('Ziad (CultLeaderZoz)'),
          Row(
            children: [
              for (final tab in const ['Users', 'Content', 'Subs', 'Logs'])
                TextButton(
                  onPressed: () => setState(() => _tab = tab),
                  child: Text(tab),
                ),
            ],
          ),
          Expanded(child: _panel()),
        ],
      ),
    );
  }

  Widget _panel() {
    return switch (_tab) {
      'Content' => const _ContentTab(),
      'Subs' => const _SubsTab(),
      'Logs' => const _LogsTab(),
      _ => ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _query,
              decoration: const InputDecoration(hintText: 'Search name'),
              onSubmitted: (_) => _loadUsers(),
            ),
          ),
          if (_note != null) Text(_note!),
          for (final user in _rows)
            ListTile(
              title: Text(
                readString(
                  user,
                  'full_name',
                  fallback: readString(user, 'username'),
                ),
              ),
              subtitle: Text(
                '${readString(user, 'plan')} · ${readString(user, 'role')} · banned ${readBool(user, 'banned')}',
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (action) => _act(user, action),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'ban', child: Text('Ban / unban')),
                  PopupMenuItem(value: 'admin', child: Text('Toggle admin')),
                  PopupMenuItem(value: 'grind', child: Text('Grant GRIND')),
                  PopupMenuItem(value: 'alpha', child: Text('Grant ALPHA')),
                  PopupMenuItem(value: 'sigma', child: Text('Grant SIGMA')),
                  PopupMenuItem(value: 'expire', child: Text('Expire')),
                  PopupMenuItem(value: 'email', child: Text('Email')),
                ],
              ),
            ),
          TextButton(onPressed: _loadUsers, child: const Text('LOAD USERS')),
        ],
      ),
    };
  }

  Future<void> _act(JsonMap user, String action) async {
    final repo = ref.read(contentRepositoryProvider);
    final adminId = ref.read(authControllerProvider).profile?.id;
    final id = readString(user, 'id');
    switch (action) {
      case 'ban':
        final banned = !readBool(user, 'banned');
        await repo.adminUpdate(id, {
          'banned': banned,
          'banned_at': banned ? DateTime.now().toIso8601String() : null,
        });
        await repo.adminLog({
          'admin_id': adminId,
          'action': banned ? 'ban_user' : 'unban_user',
          'target_id': id,
        });
      case 'admin':
        final next = readString(user, 'role') == 'admin' ? 'user' : 'admin';
        await repo.adminUpdate(id, {'role': next});
        await repo.adminLog({
          'admin_id': adminId,
          'action': next == 'admin' ? 'make_admin' : 'revoke_admin',
          'target_id': id,
        });
      case 'grind' || 'alpha' || 'sigma':
        await repo.adminUpdate(id, {
          'plan': action,
          'subscription_status': 'active',
        });
        await repo.notifyUser({
          'user_id': id,
          'type': 'subscription',
          'title': 'Plan updated',
          'body': 'Your plan is now $action.',
        });
      case 'expire':
        await repo.adminUpdate(id, {'subscription_status': 'expired'});
      case 'email':
        final email = readString(user, 'email');
        if (email.isNotEmpty) {
          await launchUrl(Uri.parse('mailto:$email'));
        }
      default:
        break;
    }
    await _loadUsers();
  }
}

class _ContentTab extends ConsumerStatefulWidget {
  const _ContentTab();

  @override
  ConsumerState<_ContentTab> createState() => _ContentTabState();
}

class _ContentTabState extends ConsumerState<_ContentTab> {
  final _counts = <String, int>{};

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      const tables = [
        'training_programs',
        'exercises',
        'library_videos',
        'library_books',
        'supplement_catalog',
        'wisdom_cards',
        'looksmaxx_guides',
        'nutrition_guides',
      ];
      for (final table in tables) {
        _counts[table] = await ref
            .read(contentRepositoryProvider)
            .countTable(table);
      }
      if (mounted) setState(() {});
    });
  }

  Future<void> _open(BuildContext context, String table) async {
    final rows = await ref.read(contentRepositoryProvider).tablePreview(table);
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return ListView(
          children: [
            ListTile(title: Text(table)),
            if (rows.isEmpty) const ListTile(title: Text('No rows')),
            for (final row in rows)
              ListTile(
                title: Text(
                  readString(
                    row,
                    'title',
                    fallback: readString(
                      row,
                      'name',
                      fallback: readString(
                        row,
                        'quote',
                        fallback: 'Unnamed Item',
                      ),
                    ),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await ref
                        .read(contentRepositoryProvider)
                        .deleteRow(
                          table,
                          readString(row, 'id'),
                        );
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final entry in _counts.entries)
          ListTile(
            title: Text(entry.key),
            trailing: Text('${entry.value}'),
            onTap: () => _open(context, entry.key),
          ),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('Adding rows still happens in the Supabase dashboard.'),
        ),
      ],
    );
  }
}

class _SubsTab extends ConsumerStatefulWidget {
  const _SubsTab();

  @override
  ConsumerState<_SubsTab> createState() => _SubsTabState();
}

class _SubsTabState extends ConsumerState<_SubsTab> {
  var _total = 0;
  var _trialing = 0;
  var _active = 0;
  var _expired = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      final repo = ref.read(contentRepositoryProvider);
      final total = await repo.countTable('profiles');
      final trialing = await repo.countTable('profiles', status: 'trialing');
      final active = await repo.countTable('profiles', status: 'active');
      final expired = await repo.countTable('profiles', status: 'expired');
      if (!mounted) return;
      setState(() {
        _total = total;
        _trialing = trialing;
        _active = active;
        _expired = expired;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(title: const Text('Profiles'), trailing: Text('$_total')),
        ListTile(title: const Text('Trialing'), trailing: Text('$_trialing')),
        ListTile(title: const Text('Active'), trailing: Text('$_active')),
        ListTile(title: const Text('Expired'), trailing: Text('$_expired')),
      ],
    );
  }
}

class _LogsTab extends ConsumerStatefulWidget {
  const _LogsTab();

  @override
  ConsumerState<_LogsTab> createState() => _LogsTabState();
}

class _LogsTabState extends ConsumerState<_LogsTab> {
  List<JsonMap> _logs = const [];

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      final rows = await ref.read(contentRepositoryProvider).adminLogs();
      if (mounted) setState(() => _logs = rows);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_logs.isEmpty) return const EmptyState(message: 'No admin logs yet.');
    return ListView(
      children: [
        for (final log in _logs)
          ListTile(
            title: Text(readString(log, 'action')),
            subtitle: Text(readString(log, 'created_at')),
          ),
      ],
    );
  }
}
