import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The round white send button beside the text field, as tall as the field
/// is on one line ([size]); faint while there is nothing to send
/// ([onPressed] null).
class ChatSendButton extends StatelessWidget {
  const ChatSendButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  /// Its width and height, and the text field's height on one line.
  static double get size => 44.w;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      key: const ValueKey('chat-send'),
      tooltip: AppLocalizations.of(context).assistantSend,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: ChatColors.mine,
        disabledBackgroundColor: ChatColors.field,
        foregroundColor: ChatColors.onMine,
        disabledForegroundColor: ChatColors.inkMuted,
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(Icons.arrow_upward_rounded, size: 22.w),
    );
  }
}
