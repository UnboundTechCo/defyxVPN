import 'package:defyx_vpn/core/tv/tv_keyboard_helper.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Key handling for a row being moved with the D-pad: Up/Down move it by one
/// and OK ends the move. Ignores keys while [isMoving] is false.
KeyEventResult handleDpadMoveKeys(
  KeyEvent event, {
  required bool isMoving,
  ValueChanged<int>? onMove,
  VoidCallback? onMoveEnd,
}) {
  if (!isMoving) return KeyEventResult.ignored;

  final direction = TvKeyboardHelper.directionOf(event);
  if (direction != null) {
    if (event is! KeyUpEvent) {
      if (direction == TraversalDirection.up) onMove?.call(-1);
      if (direction == TraversalDirection.down) onMove?.call(1);
    }
    // Focus stays on the row while it is being moved.
    return KeyEventResult.handled;
  }
  if (TvKeyboardHelper.isActivationKey(event)) {
    if (event is KeyDownEvent) onMoveEnd?.call();
    return KeyEventResult.handled;
  }
  return KeyEventResult.ignored;
}
