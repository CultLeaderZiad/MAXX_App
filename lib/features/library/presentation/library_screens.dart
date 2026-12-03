import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/core/widgets/media_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/exercise/domain/youtube_catalog.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:maxx/features/plans/presentation/entitlement.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

enum LibraryTab {
  reading('READING'),
  watching('WATCHING'),
  listening('PODCASTS');

  const LibraryTab(this.label);

  final String label;
}

/// Splits `library_videos` rows into videos and podcasts by their `kind`
/// column (rows without one count as videos).
List<JsonMap> libraryItemsFor(LibraryTab tab, List<JsonMap> rows) {
  if (tab == LibraryTab.reading) return rows;
  final wanted = tab == LibraryTab.listening ? 'podcast' : 'video';
  return [
    for (final row in rows)
      if (readString(row, 'kind', fallback: 'video') == wanted) row,
  ];
}

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  LibraryTab _tab = LibraryTab.reading;
  List<JsonMap> _items = const [];

  bool get _reading => _tab == LibraryTab.reading;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final repo = ref.read(contentRepositoryProvider);
    final rows = _reading
        ? await repo.activeBooks()
        : libraryItemsFor(_tab, await repo.activeVideos());
    if (mounted) setState(() => _items = rows);
  }

  @override
  Widget build(BuildContext context) {
    final access = ref.watch(entitlementProvider);
    return MaxxPage(
      title: 'THE LIBRARY',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Wrap(
              spacing: 6,
              children: [
                for (final tab in LibraryTab.values)
                  GestureDetector(
                    onTap: () {
                      setState(() => _tab = tab);
                      unawaited(_load());
                    },
                    child: BadgeChip(label: tab.label, active: _tab == tab),
                  ),
              ],
            ),
          ),
          Expanded(
            child: !_reading && !access.can(Feature.fullLibrary)
                ? LockedFeature(feature: Feature.fullLibrary, access: access)
                : _items.isEmpty
                ? const EmptyState(
                    message: 'The archive is empty until Supabase has rows.',
                  )
                : ListView(
                    children: [
                      for (final item in _items)
                        ListTile(
                          leading: _reading
                              ? const Icon(Icons.menu_book_outlined)
                              : CoverArt(
                                  icon: _tab == LibraryTab.listening
                                      ? Icons.headphones_outlined
                                      : Icons.play_circle_outline,
                                  imageUrl: youtubeThumb(
                                    readString(item, 'youtube_id'),
                                  ),
                                  height: 48,
                                  width: 72,
                                ),
                          title: Text(readString(item, 'title')),
                          subtitle: Text(
                            readString(item, _reading ? 'author' : 'creator'),
                          ),
                          onTap: () {
                            final id = readString(item, 'id');
                            unawaited(
                              context.push(
                                _reading
                                    ? '/library-book?id=$id'
                                    : '/library-video?id=$id',
                              ),
                            );
                          },
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class LibraryBookScreen extends ConsumerStatefulWidget {
  const LibraryBookScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<LibraryBookScreen> createState() => _LibraryBookScreenState();
}

class _LibraryBookScreenState extends ConsumerState<LibraryBookScreen> {
  JsonMap? _book;

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        final row = await ref.read(contentRepositoryProvider).book(widget.id);
        if (mounted) setState(() => _book = row);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    if (book == null) {
      return const MaxxPage(title: 'ARCHIVE DATA', body: LoadingSpinner());
    }
    return MaxxPage(
      title: readString(book, 'title'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(readString(book, 'author')),
          const SizedBox(height: 8),
          const Text('SYNOPSIS'),
          Text(readString(book, 'description')),
          const SizedBox(height: 8),
          const Text('KEY PROTOCOLS'),
          for (final lesson in readStringList(book, 'key_lessons'))
            Text('• $lesson'),
          TextButton(
            onPressed: () {
              final link = readString(book, 'buy_link');
              if (link.isNotEmpty) unawaited(launchUrl(Uri.parse(link)));
            },
            child: const Text('ACQUIRE TOME'),
          ),
          TextButton(
            onPressed: () async {
              final userId = ref.read(authControllerProvider).userId;
              if (userId == null) return;
              await ref.read(contentRepositoryProvider).addFavorite({
                'user_id': userId,
                'item_type': 'book',
                'item_id': widget.id,
                'item_title': readString(book, 'title'),
                'item_subtitle': readString(book, 'author'),
                'item_image_url': readString(book, 'cover_url'),
              });
            },
            child: const Text('Bookmark'),
          ),
        ],
      ),
    );
  }
}

class LibraryVideoScreen extends ConsumerStatefulWidget {
  const LibraryVideoScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<LibraryVideoScreen> createState() => _LibraryVideoScreenState();
}

class _LibraryVideoScreenState extends ConsumerState<LibraryVideoScreen> {
  JsonMap? _video;

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        final row = await ref.read(contentRepositoryProvider).video(widget.id);
        if (mounted) setState(() => _video = row);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    if (video == null) {
      return const MaxxPage(title: 'ARCHIVE FEED', body: LoadingSpinner());
    }
    final youtube = readString(video, 'youtube_id');
    final source = readString(video, 'source_url');
    final podcast = readString(video, 'kind') == 'podcast';
    return MaxxPage(
      title: readString(video, 'title'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (youtube.isNotEmpty)
            GestureDetector(
              onTap: () => launchUrl(
                Uri.parse(youtubeWatchUrl(youtube)),
                mode: LaunchMode.externalApplication,
              ),
              child: CoverArt(
                icon: podcast
                    ? Icons.headphones_outlined
                    : Icons.play_circle_outline,
                label: podcast ? 'Podcast' : 'Video',
                imageUrl: youtubeThumb(youtube),
                height: 200,
                overlay: const PlayBadge(),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            readString(video, 'creator'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(readString(video, 'description')),
          const SizedBox(height: 12),
          if (youtube.isNotEmpty)
            MaxxButton(
              title: 'WATCH ON YOUTUBE',
              onPressed: () => launchUrl(
                Uri.parse(youtubeWatchUrl(youtube)),
                mode: LaunchMode.externalApplication,
              ),
            ),
          if (source.startsWith('https://'))
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse(source),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text('Episode page'),
            ),
          TextButton(
            onPressed: () {
              if (youtube.isEmpty) return;
              unawaited(
                SharePlus.instance.share(
                  ShareParams(text: 'https://youtu.be/$youtube'),
                ),
              );
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  List<JsonMap> _items = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) return;
    final rows = await ref.read(contentRepositoryProvider).favorites(userId);
    if (mounted) setState(() => _items = rows);
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'WISHLIST & BOOKMARKS',
      body: _items.isEmpty
          ? const EmptyState(message: 'NOTHING SAVED YET')
          : ListView(
              children: [
                for (final item in _items)
                  ListTile(
                    title: Text(readString(item, 'item_title')),
                    subtitle: Text(
                      '${readString(item, 'item_type')} · ${readString(item, 'item_subtitle')}',
                    ),
                    trailing: IconButton(
                      onPressed: () async {
                        await ref
                            .read(contentRepositoryProvider)
                            .removeFavorite(readString(item, 'id'));
                        await _load();
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
              ],
            ),
    );
  }
}
