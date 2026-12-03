import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/core/widgets/media_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/exercise/domain/youtube_catalog.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ExerciseScreen extends ConsumerStatefulWidget {
  const ExerciseScreen({
    required this.id,
    required this.name,
    required this.sets,
    required this.rest,
    required this.xp,
    this.youtubeId,
    this.homeSwap,
    this.homeSwapYoutubeId,
    super.key,
  });

  final String id;
  final String name;
  final int sets;
  final int rest;
  final int xp;
  final String? youtubeId;

  /// No-equipment version of a gym lift, with its own video.
  final String? homeSwap;
  final String? homeSwapYoutubeId;

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  var _phase = 'video';
  var _set = 1;
  var _left = 0;
  var _running = false;
  Timer? _timer;
  var _showXp = false;
  WebViewController? _video;
  String? _playing;
  var _showHome = false;

  /// The player loads only after the user taps play: the screen opens fast
  /// and no web view is built for people who skip the video. One controller
  /// per video; building it in `build` reloaded it on every rebuild.
  WebViewController _videoController(String videoId) {
    final existing = _video;
    if (existing != null && _playing == videoId) return existing;
    final controller = WebViewController();
    unawaited(controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(controller.loadRequest(Uri.parse(youtubeWatchUrl(videoId))));
    _playing = videoId;
    return _video = controller;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String? get _videoId {
    final home = widget.homeSwapYoutubeId;
    if (_showHome && home != null && home.isNotEmpty) return home;
    final given = widget.youtubeId;
    if (given != null && given.isNotEmpty) return given;
    return youtubeIdForExercise(widget.name);
  }

  void _startRest() {
    _timer?.cancel();
    setState(() {
      _left = widget.rest;
      _running = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_left <= 1) {
        timer.cancel();
        setState(() => _running = false);
      } else {
        setState(() => _left -= 1);
      }
    });
  }

  Future<void> _finish() async {
    final userId = ref.read(authControllerProvider).userId;
    if (userId != null && widget.id.isNotEmpty) {
      await ref
          .read(contentRepositoryProvider)
          .logWorkout(
            userId: userId,
            exerciseId: widget.id,
            xp: widget.xp,
          );
      final xp =
          (ref.read(authControllerProvider).profile?.xp ?? 0) + widget.xp;
      await ref.read(authControllerProvider.notifier).updateProfile({'xp': xp});
    }
    if (mounted) setState(() => _showXp = true);
  }

  @override
  Widget build(BuildContext context) {
    final videoId = _videoId;
    return MaxxPage(
      title: _phase == 'video' ? 'BIO-FORM VIDEO' : 'EXECUTE MISSION',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.name,
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 24),
          ),
          if (_phase == 'video' && videoId != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 210,
              child: _playing == videoId && _video != null
                  ? WebViewWidget(controller: _video!)
                  : GestureDetector(
                      onTap: () => setState(() => _videoController(videoId)),
                      child: CoverArt(
                        icon: Icons.fitness_center,
                        label: 'Watch form video',
                        imageUrl: youtubeThumb(videoId),
                        height: 210,
                        overlay: const PlayBadge(),
                      ),
                    ),
            ),
          ],
          if (_phase == 'video' && videoId == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No form video for this one yet. Move slowly and stop if '
                'anything hurts.',
              ),
            ),
          if (videoId != null)
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse(youtubeWatchUrl(videoId)),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text('OPEN IN YOUTUBE'),
            ),
          if (_phase == 'video' && (widget.homeSwap ?? '').isNotEmpty)
            _HomeSwapCard(
              name: widget.homeSwap!,
              showing: _showHome,
              onToggle: () => setState(() => _showHome = !_showHome),
            ),
          if (_phase == 'video')
            MaxxButton(
              title: 'CONFIRM FORM & START',
              onPressed: () => setState(() => _phase = 'workout'),
            )
          else ...[
            Text('SET $_set / ${widget.sets}'),
            if (_running) Text('RE-CALIBRATING $_left'),
            MaxxButton(
              title: _set >= widget.sets
                  ? 'TERMINATE PROTOCOL'
                  : 'SET COMPLETE',
              onPressed: () {
                if (_set >= widget.sets) {
                  unawaited(_finish());
                } else {
                  setState(() => _set += 1);
                  _startRest();
                }
              },
            ),
            if (_running)
              TextButton(
                onPressed: () {
                  _timer?.cancel();
                  setState(() => _running = false);
                },
                child: const Text('Skip Recovery'),
              ),
          ],
          if (_showXp) XpToast(amount: widget.xp),
          TextButton(
            onPressed: () async {
              final id = videoId;
              if (id == null) return;
              await SharePlus.instance.share(
                ShareParams(text: youtubeWatchUrl(id)),
              );
            },
            child: const Text('Share Video'),
          ),
          TextButton(
            onPressed: () async {
              final userId = ref.read(authControllerProvider).userId;
              if (userId == null) return;
              await ref.read(contentRepositoryProvider).addFavorite({
                'user_id': userId,
                'item_type': 'exercise',
                'item_id': widget.id,
                'item_title': widget.name,
                'item_subtitle': 'Exercise Video',
                'item_image_url': videoId == null
                    ? null
                    : youtubeThumb(videoId),
              });
            },
            child: const Text('Add to Favorites'),
          ),
        ],
      ),
    );
  }
}

class _HomeSwapCard extends StatelessWidget {
  const _HomeSwapCard({
    required this.name,
    required this.showing,
    required this.onToggle,
  });

  final String name;
  final bool showing;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(MaxxRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.home_outlined, color: colors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NO EQUIPMENT?',
                  style: TextStyle(
                    color: colors.gold,
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text('Do it at home: $name'),
              ],
            ),
          ),
          TextButton(
            onPressed: onToggle,
            child: Text(showing ? 'Gym video' : 'Home video'),
          ),
        ],
      ),
    );
  }
}
