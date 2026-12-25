import 'package:flutter/material.dart';

/// Lets [child] be swiped away to the left, to the right or upward, as a
/// toast is: it follows the finger, and once it went far enough (or was
/// flung) it slides off and [onDismissed] runs; otherwise it springs back.
/// Downward drags are ignored.
class SwipeToDismiss extends StatefulWidget {
  const SwipeToDismiss({
    super.key,
    required this.onDismissed,
    required this.child,
  });

  final VoidCallback onDismissed;
  final Widget child;

  /// The share of its width (sideways) or height (upward) past which a
  /// released drag dismisses.
  static const double threshold = 0.3;

  /// Flings faster than this, in logical pixels a second, always dismiss.
  static const double flingVelocity = 700;

  @override
  State<SwipeToDismiss> createState() => _SwipeToDismissState();
}

class _SwipeToDismissState extends State<SwipeToDismiss>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  Offset _offset = Offset.zero;
  Size _size = Size.zero;
  Animation<Offset>? _animation;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _motion.addListener(() {
      final animation = _animation;
      if (animation != null) setState(() => _offset = animation.value);
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _onStart(DragStartDetails details) {
    _size = context.size ?? Size.zero;
  }

  void _onUpdate(DragUpdateDetails details) {
    if (_dismissed) return;
    _motion.stop();
    final next = _offset + details.delta;
    setState(() => _offset = Offset(next.dx, next.dy.clamp(-_size.height, 0)));
  }

  void _onEnd(DragEndDetails details) {
    if (_dismissed) return;
    final velocity = details.velocity.pixelsPerSecond;
    final size = _size;
    final sideways = _offset.dx.abs() >= _offset.dy.abs();
    final far = sideways
        ? _offset.dx.abs() > size.width * SwipeToDismiss.threshold
        : -_offset.dy > size.height * SwipeToDismiss.threshold;
    final flung = sideways
        ? velocity.dx.abs() > SwipeToDismiss.flingVelocity
        : -velocity.dy > SwipeToDismiss.flingVelocity;
    if (!far && !flung) {
      _animateTo(Offset.zero);
      return;
    }
    _dismissed = true;
    final direction = sideways ? velocity.dx + _offset.dx : 0.0;
    final target = sideways
        ? Offset(direction < 0 ? -size.width * 1.5 : size.width * 1.5, 0)
        : Offset(0, -size.height * 2);
    _animateTo(target).whenComplete(() {
      if (mounted) widget.onDismissed();
    });
  }

  TickerFuture _animateTo(Offset target) {
    _animation = Tween<Offset>(
      begin: _offset,
      end: target,
    ).animate(CurvedAnimation(parent: _motion, curve: Curves.easeOut));
    return _motion.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final fade = _size.width == 0
        ? 1.0
        : (1 - _offset.dx.abs() / _size.width).clamp(0.0, 1.0);
    // One recognizer per axis, not a pan: toastification holds its toasts
    // in a vertically scrolling list, whose drag would win the upward swipe
    // over a pan (a pan waits for twice the movement). This vertical drag
    // sits deeper, so it is asked first and wins.
    return GestureDetector(
      onHorizontalDragStart: _onStart,
      onHorizontalDragUpdate: _onUpdate,
      onHorizontalDragEnd: _onEnd,
      onVerticalDragStart: _onStart,
      onVerticalDragUpdate: _onUpdate,
      onVerticalDragEnd: _onEnd,
      child: Transform.translate(
        offset: _offset,
        child: Opacity(opacity: fade, child: widget.child),
      ),
    );
  }
}
