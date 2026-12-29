import 'package:defyx_vpn/core/tv/tv_keyboard_helper.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:defyx_vpn/shared/widgets/focus_ring_overlay.dart';
import 'package:defyx_vpn/shared/widgets/select_press_tracker.dart';

// TvFocusRing was declared here; files that still get it from here keep
// working.

/// A control that works with a TV remote (D-pad), a keyboard and touch.
///
/// * It is a single focus stop. OK (D-pad center), Enter, Space and gamepad A
///   call [onTap] on key down. Key repeats and key up are swallowed, so
///   holding OK can't fire the action over and over.
/// * With [onSelectLongPress], holding OK calls it instead (on the first key
///   repeat, or after [kLongPressTimeout]), and a short press calls [onTap]
///   when the key is released.
/// * [onKeyEvent] runs before the built-in handling (e.g. for a move mode).
/// * A gold focus ring is drawn only while focused *and* the focus highlight
///   mode is traditional (remote/keyboard), so touch users never see it.
/// * Touch goes through a [GestureDetector]. Set [handleTaps] to false when
///   the child already handles taps itself (e.g. an [InkWell] for its ripple);
///   such a child should not take focus (`canRequestFocus: false`).
/// * A screen reader calls it a button. An icon needs a `Semantics(label:)`
///   around it for its name; don't set `button` there again, as two buttons
///   don't merge into one.
class TvFocusable extends StatefulWidget {
  const TvFocusable({
    super.key,
    required this.child,
    this.onTap,
    this.onSelectLongPress,
    this.onKeyEvent,
    this.onFocusChange,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.handleTaps = true,
    this.behavior = HitTestBehavior.opaque,
    this.shape = BoxShape.rectangle,
    this.borderRadius,
    this.ringColor = focusRingColor,
    this.ringWidth = 2,
    this.ringOutset = 0,
    this.fillWhenFocused = true,
  });

  /// The app-wide focus indicator color.
  static const Color focusRingColor = Color(0xFFFFD700);

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onSelectLongPress;
  final FocusOnKeyEventCallback? onKeyEvent;
  final ValueChanged<bool>? onFocusChange;
  final FocusNode? focusNode;
  final bool autofocus;

  /// When false the control can't take focus and ignores taps and keys.
  final bool enabled;
  final bool handleTaps;
  final HitTestBehavior behavior;
  final BoxShape shape;

  /// Corner radius of the ring for [BoxShape.rectangle].
  final BorderRadius? borderRadius;
  final Color ringColor;
  final double ringWidth;

  /// Draws the ring this far outside the child's bounds without affecting
  /// layout.
  final double ringOutset;

  /// Adds a light tint inside the ring.
  final bool fillWhenFocused;

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  bool _focused = false;
  late FocusHighlightMode _highlightMode;
  late final _press = SelectPressTracker(
    onLongPress: () => widget.onSelectLongPress?.call(),
    isActive: () => mounted,
  );

  @override
  void initState() {
    super.initState();
    // A rebuilt widget can re-attach a node that is already focused (e.g. a
    // list row moved to a new index), so start from the node's real state.
    _focused = widget.focusNode?.hasFocus ?? false;
    _highlightMode = FocusManager.instance.highlightMode;
    FocusManager.instance.addHighlightModeListener(_handleHighlightModeChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(
      _handleHighlightModeChange,
    );
    _press.dispose();
    super.dispose();
  }

  void _handleHighlightModeChange(FocusHighlightMode mode) {
    if (!mounted || mode == _highlightMode) return;
    setState(() => _highlightMode = mode);
  }

  void _handleFocusChange(bool focused) {
    if (!focused) _press.reset();
    if (mounted) setState(() => _focused = focused);
    widget.onFocusChange?.call(focused);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final hook = widget.onKeyEvent;
    if (hook != null) {
      final result = hook(node, event);
      if (result != KeyEventResult.ignored) return result;
    }

    if (!widget.enabled ||
        (widget.onTap == null && widget.onSelectLongPress == null) ||
        !TvKeyboardHelper.isActivationKey(event)) {
      return KeyEventResult.ignored;
    }

    if (widget.onSelectLongPress == null) {
      if (event is KeyDownEvent) widget.onTap?.call();
      return KeyEventResult.handled;
    }

    if (event is KeyDownEvent) {
      _press.keyDown();
    } else if (event is KeyRepeatEvent) {
      _press.keyRepeat();
    } else if (event is KeyUpEvent) {
      if (_press.keyUp()) widget.onTap?.call();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final showRing =
        _focused &&
        widget.enabled &&
        _highlightMode == FocusHighlightMode.traditional;

    Widget result = FocusRingOverlay(
      visible: showRing,
      shape: widget.shape,
      borderRadius: widget.borderRadius,
      color: widget.ringColor,
      width: widget.ringWidth,
      outset: widget.ringOutset,
      fill: widget.fillWhenFocused,
      child: widget.child,
    );

    if (widget.handleTaps) {
      result = GestureDetector(
        behavior: widget.behavior,
        onTap: widget.enabled ? widget.onTap : null,
        child: result,
      );
    }

    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      canRequestFocus: widget.enabled,
      onFocusChange: _handleFocusChange,
      onKeyEvent: _handleKeyEvent,
      child: MouseRegion(
        cursor: widget.enabled && widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        child: Semantics(
          button: widget.onTap != null,
          enabled: widget.enabled || widget.onTap == null ? null : false,
          child: result,
        ),
      ),
    );
  }
}
