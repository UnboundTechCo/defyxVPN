import 'package:flutter/material.dart';

/// Colours of the chat, on its see-through glass card over the dark home
/// screen.
abstract final class ChatColors {
  /// Text on the glass.
  static const ink = Colors.white;
  static const inkMuted = Color(0xA3FFFFFF);

  /// The user's bubbles, the chip to take and the send button: white, with
  /// [onMine] on them.
  static const mine = Color(0xF2FFFFFF);
  static const onMine = Color(0xFF14172B);

  /// Edge of the chips and of the text field; [faintLine] when disabled.
  static const line = Color(0x59FFFFFF);
  static const faintLine = Color(0x24FFFFFF);

  /// Behind what lies over the messages.
  static const shade = Color(0x73000000);

  /// Inside of the text field.
  static const field = Color(0x1AFFFFFF);

  /// The support team: their name and picture, and the ticket banner.
  static const staff = Color(0xFFFFC927);
  static const staffTint = Color(0x2EFFC927);
}
