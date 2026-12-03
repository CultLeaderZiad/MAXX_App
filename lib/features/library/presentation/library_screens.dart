import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/exercise/domain/youtube_catalog.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  var _reading = true;
  List<JsonMap> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(contentRepositoryProvider);
    final rows = _reading
        ? await repo.activeBooks()
        : await repo.activeVideos();
    if (mounted) setState(() => _items = rows);
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'THE LIBRARY',
      body: Column(
        children: [
          Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() => _reading = true);
                  _load();
                },
                child: const Text('READING'),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _reading = false);
                  _load();
                },
                child: const Text('WATCHING'),
              ),
            ],
          ),
          Expanded(
            child: _items.isEmpty
                ? const EmptyState(
                    message: 'The archive is empty until Supabase has rows.',
                  )
                : ListView(
                    children: [
                      for (final item in _items)
                        ListTile(
                          title: Text(readString(item, 'title')),
                          subtitle: Text(
                            readString(item, _reading ? 'author' : 'creator'),
                          ),
                          onTap: () {
                            final id = readString(item, 'id');
                            context.push(
                              _reading
                                  ? '/library-book?id=$id'
                                  : '/library-video?id=$id',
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
  var _loading = true;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      final row = await ref.read(contentRepositoryProvider).book(widget.id);
      if (mounted) {
        setState(() {
          _book = row;
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    if (_loading) {
      return const MaxxPage(title: 'ARCHIVE DATA', body: LoadingSpinner());
    }
    if (book == null) {
      return const MaxxPage(
        title: 'ARCHIVE DATA',
        body: EmptyState(message: 'This book is not in the archive.'),
      );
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
              if (link.isNotEmpty) launchUrl(Uri.parse(link));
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
  var _loading = true;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      final row = await ref.read(contentRepositoryProvider).video(widget.id);
      if (mounted) {
        setState(() {
          _video = row;
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    if (_loading) {
      return const MaxxPage(title: 'ARCHIVE FEED', body: LoadingSpinner());
    }
    if (video == null) {
      return const MaxxPage(
        title: 'ARCHIVE FEED',
        body: EmptyState(message: 'This video is not in the archive.'),
      );
    }
    final youtube = readString(video, 'youtube_id');
    return MaxxPage(
      title: readString(video, 'title'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (youtube.isNotEmpty)
            Image.network(
              youtubeThumb(youtube),
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          Text(readString(video, 'description')),
          const Text('Playback Notice — if embed fails, open YouTube.'),
          TextButton(
            onPressed: () {
              if (youtube.isNotEmpty) {
                launchUrl(Uri.parse(youtubeWatchUrl(youtube)));
              }
            },
            child: const Text('WATCH ON YOUTUBE'),
          ),
          TextButton(
            onPressed: () {
              if (youtube.isEmpty) return;
              SharePlus.instance.share(
                ShareParams(text: 'https://youtu.be/$youtube'),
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
    _load();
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
