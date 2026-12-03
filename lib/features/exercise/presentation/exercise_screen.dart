import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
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
    this.hold = 45,
    this.youtubeId,
    this.description = '',
    this.coachNote = '',
    this.proTip = '',
    this.gifUrl = '',
    super.key,
  });

  final String id;
  final String name;
  final int sets;
  final int rest;
  final int xp;
  final int hold;
  final String? youtubeId;
  final String description;
  final String coachNote;
  final String proTip;
  final String gifUrl;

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

  WebViewController? _player;

  @override
  void initState() {
    super.initState();
    final videoId = _videoId;
    if (videoId != null) {
      try {
        _player = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(Uri.parse(youtubeWatchUrl(videoId)));
      } on Object catch (error) {
        // No WebView platform (tests, unsupported targets): show the
        // "Watch on YouTube" fallback instead of an inline player.
        debugPrint('Inline player unavailable: $error');
        _player = null;
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String? get _videoId {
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
          if (widget.description.isNotEmpty) Text(widget.description),
          if (widget.coachNote.isNotEmpty)
            CaptainCard(child: Text(widget.coachNote)),
          if (widget.proTip.isNotEmpty) Text('PRO TIP  ${widget.proTip}'),
          Text('Hold ${widget.hold}s · Rest ${widget.rest}s'),
          if (widget.gifUrl.isNotEmpty)
            Image.network(
              widget.gifUrl,
              height: 180,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          if (_phase == 'video' && _player != null)
            SizedBox(height: 220, child: WebViewWidget(controller: _player!)),
          if (videoId != null)
            TextButton(
              onPressed: () => launchUrl(Uri.parse(youtubeWatchUrl(videoId))),
              child: const Text('OPEN IN YOUTUBE APP'),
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
                  _finish();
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
