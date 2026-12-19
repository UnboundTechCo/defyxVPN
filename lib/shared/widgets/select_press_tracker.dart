import 'dart:async';

import 'package:flutter/gestures.dart';

/// Tells a short press of the select key (OK, Enter) from a long one, for
/// TvFocusable.
///
/// A long press fires [onLongPress] on the first key repeat or after
/// [timeout], whichever comes first, and only once per press.
class SelectPressTracker {
  SelectPressTracker({
    required this.onLongPress,
    required this.isActive,
    this.timeout = kLongPressTimeout,
  });

  final void Function() onLongPress;

  /// False once the owner is gone; a pending long press is then dropped.
  final bool Function() isActive;
  final Duration timeout;

  Timer? _longPressTimer;
  bool _selectDown = false;
  bool _longPressFired = false;

  void keyDown() {
    reset();
    _selectDown = true;
    // Fallback for keys that don't auto-repeat while held.
    _longPressTimer = Timer(timeout, _fireLongPress);
  }

  void keyRepeat() {
    // Android starts repeating a held key after its long-press timeout
    // (the first repeat carries FLAG_LONG_PRESS), so that is the signal.
    if (_selectDown && !_longPressFired) _fireLongPress();
  }

  /// True when the press that ends here was a short one.
  bool keyUp() {
    final isShortPress = _selectDown && !_longPressFired;
    reset();
    return isShortPress;
  }

  void reset() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
    _selectDown = false;
    _longPressFired = false;
  }

  void dispose() => _longPressTimer?.cancel();

  void _fireLongPress() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
    if (!isActive() || _longPressFired) return;
    _longPressFired = true;
    onLongPress();
  }
}
