import 'package:flutter/widgets.dart';

/// Closes a full-screen page when it is pulled down from its top: a
/// downward drag on [child], a scroll view, once it is scrolled to the
/// start, runs [onClose] if it went past [distance] when let go. While it
/// is pulled the page follows the finger a little, so the gesture is felt
/// on platforms whose scroll views don't bounce.
///
/// [child]'s scroll view should use [AlwaysScrollableScrollPhysics], so a
/// page that fits on screen can be pulled too.
class PullDownToClose extends StatefulWidget {
  const PullDownToClose({
    super.key,
    required this.onClose,
    required this.child,
    this.distance = 90,
  });

  final VoidCallback onClose;
  final Widget child;

  /// How far, in logical pixels, it has to be pulled to close.
  final double distance;

  @override
  State<PullDownToClose> createState() => _PullDownToCloseState();
}

class _PullDownToCloseState extends State<PullDownToClose> {
  double _pull = 0;

  /// How far the page is moved down: only while a clamping scroll view is
  /// pulled; a bouncing one moves its content itself.
  double _shift = 0;
  bool _closed = false;

  bool _onScroll(ScrollNotification note) {
    if (_closed || note.depth != 0) return false;
    if (note is OverscrollNotification &&
        note.dragDetails != null &&
        note.overscroll < 0) {
      // Clamping scroll views: nothing moves, the pull adds up here.
      setState(() {
        _pull -= note.overscroll;
        _shift = _pull * 0.4;
      });
    } else if (note is ScrollUpdateNotification && note.dragDetails != null) {
      final metrics = note.metrics;
      // Bouncing scroll views: the content itself goes past the start.
      final past = metrics.minScrollExtent - metrics.pixels;
      _pull = past > 0 ? past : 0;
      // Pulled, then pushed back up: the page goes back too.
      if (past <= 0 && _shift != 0) setState(() => _shift = 0);
    } else if (note is ScrollEndNotification) {
      _release();
    }
    return false;
  }

  void _release() {
    final pulled = _pull >= widget.distance;
    _pull = 0;
    if (_shift != 0) setState(() => _shift = 0);
    if (pulled) {
      _closed = true;
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Listener(
        // A clamping scroll view may end the drag without a ScrollEnd when
        // nothing scrolled.
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: Transform.translate(
          offset: Offset(0, _shift),
          child: widget.child,
        ),
      ),
    );
  }
}
