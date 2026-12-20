import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/features/stories/application/story_media_loader.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_text.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_video.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A picture or video story filling the screen (Figma Story#1–#2).
///
/// Tries the video, then the picture, then shows the story's text, so a
/// blocked or broken file never leaves the story empty. Reports how long
/// the story should stay once something is on screen; until then it shows
/// a spinner and the story waits.
class StoryMedia extends ConsumerStatefulWidget {
  const StoryMedia({
    super.key,
    required this.story,
    required this.playing,
    required this.onReady,
  });

  final Story story;
  final bool playing;
  final ValueChanged<Duration> onReady;

  @override
  ConsumerState<StoryMedia> createState() => _StoryMediaState();
}

class _StoryMediaState extends ConsumerState<StoryMedia> {
  StoryKind? _kind;
  File? _file;
  bool _reported = false;

  Story get _story => widget.story;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final video = _story.video;
    if (video != null && ref.read(storyVideoSupportedProvider)) {
      final file = await ref.read(storyMediaProvider).load(video);
      if (file != null) return _show(StoryKind.video, file);
    }
    await _loadImage();
  }

  Future<void> _loadImage() async {
    final image = _story.image;
    final file = image == null
        ? null
        : await ref.read(storyMediaProvider).load(image);
    if (file != null) return _show(StoryKind.image, file);
    _show(StoryKind.text, null);
    _ready(_story.duration);
  }

  void _show(StoryKind kind, File? file) {
    if (!mounted) return;
    setState(() {
      _kind = kind;
      _file = file;
    });
  }

  void _ready(Duration length) {
    if (!mounted || _reported) return;
    setState(() => _reported = true);
    widget.onReady(length);
  }

  /// [_ready] from a builder, which may not change state itself.
  void _readyAfterFrame(Duration length) {
    if (_reported) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _ready(length));
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    final media = switch (_kind) {
      StoryKind.text => StoryTextLayer(story: _story),
      StoryKind.video when file != null => StoryVideo(
        file: file,
        playing: widget.playing,
        lengthIfUnknown: _story.duration,
        onReady: _ready,
        onFailed: () => unawaited(_loadImage()),
      ),
      StoryKind.image when file != null => Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        frameBuilder: (context, child, frame, _) {
          if (frame != null) _readyAfterFrame(_story.duration);
          return child;
        },
        errorBuilder: (context, error, stack) {
          _readyAfterFrame(_story.duration);
          return StoryTextLayer(story: _story);
        },
      ),
      _ => null,
    };
    return Semantics(
      image: _kind != StoryKind.text,
      label: _kind == StoryKind.text ? null : _story.text,
      child: Stack(
        fit: StackFit.expand,
        children: [if (media == null || !_reported) const _Waiting(), ?media],
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: 28,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
    ),
  );
}

/// Starts loading [story]'s video or picture, so it is there when shown.
void prefetchStoryMedia(WidgetRef ref, Story? story) {
  if (story == null) return;
  final video = ref.read(storyVideoSupportedProvider) ? story.video : null;
  final url = video ?? story.image;
  if (url != null) unawaited(ref.read(storyMediaProvider).load(url));
}
