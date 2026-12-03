import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/network/backend_api.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/result/result.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/plans/domain/plan_gate.dart';
import 'package:url_launcher/url_launcher.dart';

class SupplementsScreen extends ConsumerStatefulWidget {
  const SupplementsScreen({super.key});

  @override
  ConsumerState<SupplementsScreen> createState() => _SupplementsScreenState();
}

class _SupplementsScreenState extends ConsumerState<SupplementsScreen> {
  List<JsonMap> _items = const [];
  var _category = 'All';

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      final rows = await ref.read(contentRepositoryProvider).catalog();
      if (mounted) setState(() => _items = rows);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = _items.where((item) {
      if (_category == 'All') return true;
      return readString(
        item,
        'category',
      ).toLowerCase().contains(_category.toLowerCase());
    });
    return MaxxPage(
      title: 'SUPPLEMENTS',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('MAXX PHARMA'),
          MaxxButton(
            title: 'GENERATE MY STACK (AI)',
            onPressed: () => context.push('/stack-builder'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            children: [
              for (final category in supplementCategories)
                GestureDetector(
                  onTap: () => setState(() => _category = category),
                  child: BadgeChip(
                    label: category,
                    active: _category == category,
                  ),
                ),
            ],
          ),
          if (visible.isEmpty)
            const EmptyState(message: 'No supplements in the catalog yet.'),
          for (final item in visible)
            ListTile(
              title: Text(readString(item, 'name')),
              subtitle: Text(
                '${readString(item, 'brand')} · ${readString(item, 'dose_text')}',
              ),
              trailing: Text(
                readString(
                  item,
                  'required_plan',
                  fallback: 'trial',
                ).toUpperCase(),
              ),
              onTap: () => context.push('/supplement-detail', extra: item),
            ),
        ],
      ),
    );
  }
}

class SupplementDetailScreen extends ConsumerWidget {
  const SupplementDetailScreen({required this.item, super.key});

  final JsonMap item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = readString(item, 'required_plan', fallback: 'trial');
    final gate = PlanGate(ref.watch(authControllerProvider).profile);
    final allowed = gate.canAccess(plan);
    final colors = context.maxx;
    return MaxxPage(
      title: readString(item, 'name'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(readString(item, 'brand'), style: TextStyle(color: colors.gold)),
          Text(readString(item, 'what_it_does')),
          const SizedBox(height: 8),
          Text(
            'ADMINISTRATION PROTOCOL\n${readString(item, 'dose_text')} · ${readString(item, 'best_time')}',
          ),
          if (!allowed)
            Text(
              'REQUIRES ${plan.toUpperCase()} CLEARANCE',
              style: TextStyle(color: colors.red),
            ),
          const SizedBox(height: 12),
          MaxxButton(
            title: allowed ? '+ ADD TO BIO-STACK' : 'UPGRADE PROFILE',
            onPressed: () {
              if (!allowed) {
                final message = gate.gateMessage(plan);
                if (message != null) {
                  ref.read(premiumPromptProvider.notifier).show(message);
                }
                return;
              }
              showMaxxAlert(
                context,
                title: 'Saved locally',
                message: 'Open the stack builder to persist a protocol.',
              );
            },
          ),
          TextButton(
            onPressed: () {
              final link = readString(item, 'buy_link');
              if (link.isEmpty) {
                showMaxxAlert(
                  context,
                  title: 'Coming Soon',
                  message: 'No buy link yet.',
                );
                return;
              }
              launchUrl(Uri.parse(link));
            },
            child: const Text('ACQUIRE'),
          ),
        ],
      ),
    );
  }
}

class StackBuilderScreen extends ConsumerStatefulWidget {
  const StackBuilderScreen({super.key});

  @override
  ConsumerState<StackBuilderScreen> createState() => _StackBuilderScreenState();
}

class _StackBuilderScreenState extends ConsumerState<StackBuilderScreen> {
  final _goals = <String>{};
  List<JsonMap> _results = const [];
  var _scanning = false;

  Future<void> _scan() async {
    if (_goals.isEmpty) {
      await showMaxxAlert(
        context,
        title: 'Select Goals',
        message: 'Pick at least one vector.',
      );
      return;
    }
    setState(() => _scanning = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    var rows = <JsonMap>[];
    final token = ref
        .read(authRepositoryProvider)
        .currentSession()
        ?.accessToken;
    if (token != null) {
      final generated = await BackendApi(token: token)
          .post('/api/supplement-stack', {
            'goals': _goals.toList(),
          });
      if (generated is Ok<JsonMap>) {
        final stack =
            generated.value['stack'] ?? generated.value['supplements'];
        rows = asJsonList(stack);
      }
    }
    if (rows.isEmpty) {
      rows = await ref
          .read(contentRepositoryProvider)
          .stackForGoals(_goals.toList());
    }
    if (mounted) {
      setState(() {
        _results = rows;
        _scanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'GENOME ANALYZER',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('SELECT OPTIMIZATION VECTORS'),
          Wrap(
            spacing: 6,
            children: [
              for (final goal in supplementGoals)
                GestureDetector(
                  onTap: () => setState(() {
                    if (!_goals.add(goal)) _goals.remove(goal);
                  }),
                  child: BadgeChip(label: goal, active: _goals.contains(goal)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MaxxButton(
            title: _scanning ? 'SCANNING BIOMARKERS...' : 'START ANALYTIC SCAN',
            loading: _scanning,
            onPressed: _scan,
          ),
          for (var i = 0; i < _results.length; i++)
            ListTile(
              title: Text(
                readString(
                  _results[i],
                  'name',
                  fallback: readString(_results[i], 'supplement_key'),
                ),
              ),
              subtitle: Text(
                i == 0
                    ? 'CRITICAL'
                    : i == 1
                    ? 'HIGH'
                    : 'MEDIUM',
              ),
            ),
          if (_results.isNotEmpty)
            MaxxButton(
              title: 'ENCRYPT & SAVE PROTOCOL',
              onPressed: () async {
                final userId = ref.read(authControllerProvider).userId;
                if (userId == null) return;
                await ref
                    .read(contentRepositoryProvider)
                    .saveStack(
                      userId: userId,
                      supplements: _results,
                      goals: _goals.toList(),
                    );
                if (context.mounted) safeBack(context);
              },
            ),
        ],
      ),
    );
  }
}
