import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/home/domain/progress.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  var _workouts = 0;
  var _badges = 0;
  var _streak = 0;

  @override
  void initState() {
    super.initState();
    unawaited(Future<void>.microtask(_load));
  }

  Future<void> _load() async {
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) return;
    final repo = ref.read(contentRepositoryProvider);
    final streaks = await repo.streaks(userId);
    final workouts = await repo.workoutCount(userId);
    final badges = await repo.badges(userId);
    var streak = 0;
    for (final row in streaks) {
      if (readString(row, 'streak_type') == 'daily') {
        streak = readInt(row, 'current_streak');
      }
    }
    if (mounted) {
      setState(() {
        _workouts = workouts;
        _badges = badges.length;
        _streak = streak;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authControllerProvider).profile;
    final rank = rankAt(profile?.xp ?? 0, profileRankTiers);
    final created = DateTime.tryParse(profile?.createdAt ?? '');
    final days = created == null
        ? 1
        : DateTime.now().difference(created).inDays.clamp(1, 100000);
    final warrior = min(99, 10 + _workouts);
    final social = min(99, 20 + ((profile?.xp ?? 0) ~/ 50));
    final mental = min(99, 5 + _streak * 2);
    return Scaffold(
      backgroundColor: context.maxx.bgPrimary,
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage: avatarImage(profile?.avatarUrl),
              child: profile?.avatarUrl == null
                  ? const Icon(Icons.person)
                  : null,
            ),
            title: Text(profile?.displayName ?? 'Alchemist'),
            subtitle: Text(
              profile?.levelTitle ?? powerLevelTitle(profile?.powerLevel ?? 0),
            ),
            trailing: IconButton(
              onPressed: () async {
                final file = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                  maxWidth: 512,
                  maxHeight: 512,
                );
                final userId = profile?.id;
                if (file == null || userId == null) return;
                final bytes = await file.readAsBytes();
                final url = await ref
                    .read(contentRepositoryProvider)
                    .uploadAvatar(userId: userId, bytes: bytes);
                if (url == null) return;
                await ref.read(authControllerProvider.notifier).updateProfile({
                  'avatar_url': url,
                });
              },
              icon: const Icon(Icons.photo_camera_outlined),
            ),
          ),
          Text(
            'STREAK $_streak   WORKOUTS $_workouts   DAYS $days   XP ${profile?.xp ?? 0}',
          ),
          const SizedBox(height: 8),
          Text('WARRIOR $warrior  SOCIAL $social  MENTAL $mental'),
          const SizedBox(height: 12),
          Text('RANK PROGRESS  ${rank.name} → ${rank.nextName}'),
          GoldProgress(value: rank.progress),
          const PlanStatusCard(),
          TextButton(
            onPressed: () => context.push('/retention'),
            child: const Text('What my plan includes'),
          ),
          const SizedBox(height: 12),
          Text('BADGES $_badges'),
          const Text('Four more badges unlock as you train.'),
          TextButton(
            onPressed: () => context.push('/favorites'),
            child: const Text('WISHLIST & BOOKMARKS'),
          ),
        ],
      ),
    );
  }
}

/// Avatar from a remote URL or a demo-mode `data:` URI.
ImageProvider? avatarImage(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('data:')) {
    final data = Uri.tryParse(url)?.data;
    if (data == null) return null;
    return MemoryImage(data.contentAsBytes());
  }
  return NetworkImage(url);
}
