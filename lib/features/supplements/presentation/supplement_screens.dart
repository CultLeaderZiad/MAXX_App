import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/core/widgets/media_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';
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
    unawaited(
      Future<void>.microtask(() async {
        final rows = await ref.read(contentRepositoryProvider).catalog();
        if (mounted) setState(() => _items = rows);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _items.where(
      (item) => supplementMatches(item, _category),
    );
    final colors = context.maxx;
    return MaxxPage(
      title: 'SUPPLEMENTS',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'The basics with the best evidence. Each card links to an example '
            'product page; prices change, so check them there.',
            style: TextStyle(color: colors.textSecondary),
          ),
          const SizedBox(height: 12),
          MaxxButton(
            title: 'BUILD MY STACK',
            onPressed: () => context.push('/stack-builder'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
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
          const SizedBox(height: 12),
          if (visible.isEmpty)
            const EmptyState(message: 'No supplements match this filter.'),
          for (final item in visible) SupplementCard(item: item),
          const SizedBox(height: 8),
          Text(
            'Not medical advice. Check with a doctor before starting '
            'anything new, especially if you take medication.',
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// True when [item] belongs under the filter chip [filter]: its category or
/// one of its goal tags contains the chip's text.
bool supplementMatches(JsonMap item, String filter) {
  if (filter == 'All') return true;
  final needle = filter.toLowerCase();
  final haystack = [
    readString(item, 'category'),
    ...readStringList(item, 'goal_tags'),
  ];
  return haystack.any((value) => value.toLowerCase().contains(needle));
}

Future<void> openProductPage(BuildContext context, JsonMap item) async {
  final link = readString(item, 'buy_link');
  final uri = Uri.tryParse(link);
  if (uri == null || uri.scheme != 'https') {
    await showMaxxAlert(
      context,
      title: 'No product page',
      message: 'This supplement has no product link yet.',
    );
    return;
  }
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Supplement card: visual, name, one-line explanation, dose and a
/// "View product" link. Never shows a price.
class SupplementCard extends StatelessWidget {
  const SupplementCard({required this.item, super.key});

  final JsonMap item;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final category = readString(item, 'category');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(MaxxRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(MaxxRadius.lg),
          onTap: () => context.push('/supplement-detail', extra: item),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(MaxxRadius.lg),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoverArt(
                  icon: supplementIcon(category),
                  label: category,
                  imageUrl: readString(item, 'image_url'),
                  height: 96,
                  width: 96,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        readString(item, 'name'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        readString(item, 'what_it_does'),
                        style: TextStyle(color: colors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        readString(item, 'dose_text'),
                        style: TextStyle(color: colors.gold, fontSize: 12),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            foregroundColor: colors.gold,
                          ),
                          onPressed: () => openProductPage(context, item),
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: const Text('View product'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SupplementDetailScreen extends ConsumerWidget {
  const SupplementDetailScreen({required this.item, super.key});

  final JsonMap item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(entitlementProvider);
    final needed = PlanTier.required(readString(item, 'required_plan'));
    final stackTier = needed.includes(Feature.stackBuilder.minimumTier)
        ? needed
        : Feature.stackBuilder.minimumTier;
    final allowed = access.tier?.includes(stackTier) ?? false;
    final colors = context.maxx;
    final category = readString(item, 'category');
    final linkLabel = readString(item, 'link_label');
    return MaxxPage(
      title: readString(item, 'name'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CoverArt(
            icon: supplementIcon(category),
            label: category,
            imageUrl: readString(item, 'image_url'),
            height: 160,
          ),
          const SizedBox(height: 16),
          Text(
            readString(item, 'name'),
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 22),
          ),
          const SizedBox(height: 8),
          Text(readString(item, 'what_it_does')),
          const SizedBox(height: 16),
          const SectionHeader(title: 'HOW TO TAKE IT'),
          Text(readString(item, 'dose_text')),
          Text(
            readString(item, 'best_time'),
            style: TextStyle(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),
          MaxxButton(
            title: 'VIEW PRODUCT',
            onPressed: () => openProductPage(context, item),
          ),
          if (linkLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '$linkLabel. Any third-party tested brand works; '
                'check the price on the product page.',
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
            ),
          const SizedBox(height: 12),
          if (!allowed)
            Text(
              'Building a stack is part of ${stackTier.label}.',
              style: TextStyle(color: colors.red),
            ),
          TextButton(
            onPressed: () {
              if (!allowed) {
                ref
                    .read(premiumPromptProvider.notifier)
                    .show(access.upgradeMessage(stackTier));
                return;
              }
              unawaited(context.push('/stack-builder'));
            },
            child: Text(allowed ? 'Add to a stack' : 'See plans'),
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
  Future<void> _build() async {
    if (_goals.isEmpty) {
      await showMaxxAlert(
        context,
        title: 'Select Goals',
        message: 'Pick at least one goal.',
      );
      return;
    }
    final rows = await ref
        .read(contentRepositoryProvider)
        .stackForGoals(_goals.toList());
    if (mounted) setState(() => _results = rows);
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'STACK BUILDER',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('What do you want to improve?'),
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
          MaxxButton(title: 'BUILD MY STACK', onPressed: _build),
          for (var i = 0; i < _results.length; i++)
            ListTile(
              title: Text(readString(_results[i], 'name')),
              subtitle: Text(readString(_results[i], 'what_it_does')),
            ),
          if (_results.isNotEmpty)
            MaxxButton(
              title: 'SAVE STACK',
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
