import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The story viewer's D-pad: on the page, left and right go back and
/// forward and down reaches the buttons ([buttons]); on a button, up comes
/// back to the page. Back closes through the route.
KeyEventResult storyKey(
  KeyEvent event, {
  required FocusNode page,
  required FocusNode buttons,
  required VoidCallback previous,
  required VoidCallback next,
}) {
  if (event is! KeyDownEvent) return KeyEventResult.ignored;
  final key = event.logicalKey;
  if (!page.hasPrimaryFocus) {
    if (key != LogicalKeyboardKey.arrowUp) return KeyEventResult.ignored;
    page.requestFocus();
    return KeyEventResult.handled;
  }
  if (key == LogicalKeyboardKey.arrowLeft) {
    previous();
  } else if (key == LogicalKeyboardKey.arrowRight) {
    next();
  } else if (key == LogicalKeyboardKey.arrowDown) {
    buttons.requestFocus();
  } else {
    return KeyEventResult.ignored;
  }
  return KeyEventResult.handled;
}
