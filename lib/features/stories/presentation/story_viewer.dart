import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_events.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_link.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page_actions.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays [stories] one after another from [initialIndex], each for its
/// [Story.duration], and closes after the last.
///
/// Every story shown is marked seen. Likes, mutes, skips and opened links
/// go to [TipEvents] for the Growth Center's tip weights.
///
/// D-pad: left and right go back and forward, down reaches the buttons and
/// up comes back; Back closes.
class StoryViewer extends ConsumerStatefulWidget {
  const StoryViewer({
    super.key,
    required this.stories,
    this.initialIndex = 0,
    this.tipEvents,
    this.onOpenLink,
  });

  final List<Story> stories;
  final int initialIndex;
  final TipEvents? tipEvents;
  final Future<void> Function(String url)? onOpenLink;

  static final _appTipEvents = TipEvents();

  @override
  ConsumerState<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends ConsumerState<StoryViewer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _go(_index + 1);
    });
  final FocusNode _pageFocus = FocusNode(debugLabel: 'story page');
  final FocusNode _likeFocus = FocusNode(debugLabel: 'story like');
  late int _index = widget.initialIndex.clamp(0, widget.stories.length - 1);
  bool _held = false;
  bool _asking = false;
  bool _away = false;
  bool _closed = false;

  TipEvents get _events => widget.tipEvents ?? StoryViewer._appTipEvents;
  Story get _story => widget.stories[_index];
  String get _language => Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _events.hidden();
    _progress.dispose();
    _pageFocus.dispose();
    _likeFocus.dispose();
    super.dispose();
  }

  void _start() {
    if (!mounted || _closed) return;
    ref.read(storyMarksProvider.notifier).markSeen(_story.id);
    _events.showing(_story.hint, _language);
    _progress
      ..duration = _story.duration
      ..value = 0;
    _play();
  }

  /// Runs the bar unless the user holds the story, answers the toast or
  /// reads the link.
  void _play() {
    if (_held || _asking || _away) {
      _progress.stop();
    } else if (!_progress.isCompleted) {
      _progress.forward();
    }
  }

  void _go(int index) {
    if (_closed) return;
    if (index >= widget.stories.length) return _close();
    setState(() {
      _index = index < 0 ? 0 : index;
      _asking = false;
    });
    _start();
  }

  void _skip() {
    _events.swipedAway();
    _go(_index + 1);
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    _progress.stop();
    Navigator.of(context).maybePop();
  }

  void _setPaused({bool? held, bool? asking, bool? away}) {
    setState(() {
      _held = held ?? _held;
      _asking = asking ?? _asking;
      _away = away ?? _away;
    });
    _play();
  }

  void _like() {
    final liked = ref.read(storyMarksProvider).valueOrNull?.liked;
    if (!(liked?.contains(_story.id) ?? false)) _events.liked();
    ref.read(storyMarksProvider.notifier).toggleLiked(_story.id);
  }

  void _confirmMute() {
    _events.muted();
    ref.read(storyMarksProvider.notifier).mute(_story.id);
    _setPaused(asking: false);
    _go(_index + 1);
  }

  Future<void> _readMore(String link) async {
    logTipLinkOpened(_story.hint, link, language: _language);
    _setPaused(away: true);
    await (widget.onOpenLink ?? openLink)(link);
    if (mounted) _setPaused(away: false);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (!_pageFocus.hasPrimaryFocus) {
      if (key != LogicalKeyboardKey.arrowUp) return KeyEventResult.ignored;
      _pageFocus.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _go(_index - 1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _skip();
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _likeFocus.requestFocus();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final marks = ref.watch(storyMarksProvider).valueOrNull;
    final link = safeTipLink(_story.hint.url);
    return Focus(
      focusNode: _pageFocus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: StoryPage(
        story: _story,
        index: _index,
        count: widget.stories.length,
        progress: _progress,
        liked: marks?.liked.contains(_story.id) ?? false,
        asking: _asking,
        likeFocus: _likeFocus,
        actions: StoryPageActions(
          previous: () => _go(_index - 1),
          next: _skip,
          hold: (held) => _setPaused(held: held),
          close: _close,
          like: _like,
          mute: () => _setPaused(asking: true),
          confirmMute: _confirmMute,
          cancelMute: () => _setPaused(asking: false),
          readMore: link == null ? null : () => _readMore(link),
        ),
      ),
    );
  }
}
