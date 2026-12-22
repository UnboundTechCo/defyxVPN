import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/application/tip_events.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/story_keys.dart';
import 'package:defyx_vpn/features/stories/presentation/story_pause.dart';
import 'package:defyx_vpn/features/stories/presentation/when_route_shown.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_media.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page_actions.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays [stories] one after another from [initialIndex] and closes after
/// the last, once the page has come in. A text story stays for its
/// [Story.duration]; a picture or video waits until it is on screen, then
/// stays for its own length.
///
/// Every story shown is marked seen, so it is not shown again. Likes,
/// mutes, skips and opened links go to [TipEvents] for the Growth Center's
/// tip weights. Muting stops the story's whole topic. D-pad: [storyKey].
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
  // Keeps its time when the system turns animations off (normal: 5%).
  late final AnimationController _progress =
      AnimationController(
        vsync: this,
        animationBehavior: AnimationBehavior.preserve,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _go(_index + 1);
      });
  final FocusNode _pageFocus = FocusNode(debugLabel: 'story page');
  final FocusNode _likeFocus = FocusNode(debugLabel: 'story like');
  late final List<Story> _stories = [...widget.stories];
  late int _index = widget.initialIndex.clamp(0, _stories.length - 1);
  late final StoryPause _pause = StoryPause(_progress);
  bool _closed = false;
  VoidCallback _stopWaiting = () {};

  TipEvents get _events => widget.tipEvents ?? StoryViewer._appTipEvents;
  Story get _story => _stories[_index];
  String get _language => Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _stopWaiting = whenRouteShown(context, _start),
    );
  }

  @override
  void dispose() {
    _stopWaiting();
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
    prefetchStoryMedia(ref, _stories.elementAtOrNull(_index + 1));
    _progress
      ..duration = _story.duration
      ..value = 0;
    _setPaused((p) => p.waiting = _story.kind != StoryKind.text);
  }

  /// A picture or video is on screen: it stays for [length].
  void _mediaReady(Duration length) {
    if (_closed) return;
    _progress.duration = length;
    _setPaused((p) => p.waiting = false);
  }

  void _go(int index) {
    if (_closed) return;
    if (index >= _stories.length) return _close();
    setState(() {
      _index = index < 0 ? 0 : index;
      _pause.asking = false;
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

  /// Applies [change] to what holds the bar ([StoryPause]).
  void _setPaused(void Function(StoryPause pause) change) =>
      setState(() => _pause.change(change));

  void _hold(bool held) {
    if (held) ref.read(storyMarksProvider.notifier).learnPause();
    _setPaused((p) => p.held = held);
  }

  void _like() {
    final liked = ref.read(storyMarksProvider).valueOrNull?.liked;
    if (!(liked?.contains(_story.id) ?? false)) _events.liked();
    ref.read(storyMarksProvider.notifier).toggleLiked(_story.id);
  }

  /// Stops this story's topic (or this story alone, without a topic) and
  /// takes its stories out of the ones left to play.
  void _confirmMute() {
    _events.muted();
    final marks = ref.read(storyMarksProvider.notifier);
    final topic = _story.topic?.id;
    topic == null ? marks.mute(_story.id) : marks.muteTopic(topic);
    final (:left, :next) = storiesAfterMute(_stories, _index);
    if (next >= left.length) return _close();
    _stories
      ..clear()
      ..addAll(left);
    _go(next);
  }

  Future<void> _readMore(String link) async {
    logTipLinkOpened(_story.hint, link, language: _language);
    _setPaused((p) => p.away = true);
    await (widget.onOpenLink ?? openLink)(link);
    if (mounted) _setPaused((p) => p.away = false);
  }

  @override
  Widget build(BuildContext context) {
    final marks = ref.watch(storyMarksProvider).valueOrNull;
    final link = safeTipLink(_story.hint.url);
    return Focus(
      focusNode: _pageFocus,
      autofocus: true,
      onKeyEvent: (node, event) => storyKey(
        event,
        page: _pageFocus,
        buttons: _likeFocus,
        previous: () => _go(_index - 1),
        next: _skip,
      ),
      child: StoryPage(
        story: _story,
        index: _index,
        count: _stories.length,
        progress: _progress,
        liked: marks?.liked.contains(_story.id) ?? false,
        asking: _pause.asking,
        playing: _pause.running,
        onMediaReady: _mediaReady,
        likeFocus: _likeFocus,
        showHoldHint: !TvSupport.isTv,
        actions: StoryPageActions(
          previous: () => _go(_index - 1),
          next: _skip,
          hold: _hold,
          close: _close,
          like: _like,
          mute: () => _setPaused((p) => p.asking = true),
          confirmMute: _confirmMute,
          cancelMute: () => _setPaused((p) => p.asking = false),
          readMore: link == null ? null : () => _readMore(link),
        ),
      ),
    );
  }
}
