import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

/// Whether this platform plays story videos. The video plugin has no
/// Windows or Linux part: there a video story shows its picture or text.
final storyVideoSupportedProvider = Provider<bool>(
  (ref) =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS),
);

/// A story's video from [file], filling the screen, running while
/// [playing]. Reports its length once it can play ([lengthIfUnknown] when
/// the file doesn't say), or that it can't.
class StoryVideo extends StatefulWidget {
  const StoryVideo({
    super.key,
    required this.file,
    required this.playing,
    required this.lengthIfUnknown,
    required this.onReady,
    required this.onFailed,
  });

  final File file;
  final bool playing;
  final Duration lengthIfUnknown;
  final ValueChanged<Duration> onReady;
  final VoidCallback onFailed;

  @override
  State<StoryVideo> createState() => _StoryVideoState();
}

class _StoryVideoState extends State<StoryVideo> {
  late final VideoPlayerController _controller = VideoPlayerController.file(
    widget.file,
  );
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.initialize();
    } catch (e) {
      AppLog.error('Story video does not play: $e');
      if (mounted) widget.onFailed();
      return;
    }
    if (!mounted) return;
    setState(() => _ready = true);
    final length = _controller.value.duration;
    widget.onReady(
      length <= Duration.zero
          ? widget.lengthIfUnknown
          : length > maxVideoStoryDuration
          ? maxVideoStoryDuration
          : length,
    );
    _sync();
  }

  @override
  void didUpdateWidget(StoryVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playing != widget.playing) _sync();
  }

  void _sync() {
    if (!_ready) return;
    widget.playing ? _controller.play() : _controller.pause();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    final size = _controller.value.size;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}
