import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The server's limit on one message.
const maxChatMessage = 1000;

/// The text field and send button. [onSend] returns whether the text went:
/// the field is cleared at once and filled again when it did not.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({super.key, required this.canSend, required this.onSend});

  final bool canSend;
  final Future<bool> Function(String text) onSend;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  static const _hint = Color(0xFF9A9CA8);

  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.canSend) return;
    _controller.clear();
    final sent = await widget.onSend(text);
    if (!sent && mounted && _controller.text.isEmpty) _controller.text = text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = widget.canSend && _controller.text.trim().isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('chat-input'),
            controller: _controller,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.newline,
            inputFormatters: [LengthLimitingTextInputFormatter(maxChatMessage)],
            style: TextStyle(color: ChatColors.ink, fontSize: 13.sp),
            cursorColor: ChatColors.ink,
            decoration: InputDecoration(
              hintText: l10n.assistantInputHint,
              hintStyle: TextStyle(color: _hint, fontSize: 13.sp),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        IconButton.filled(
          key: const ValueKey('chat-send'),
          tooltip: l10n.assistantSend,
          onPressed: ready ? _send : null,
          style: IconButton.styleFrom(
            backgroundColor: ChatColors.mine,
            disabledBackgroundColor: ChatColors.mine.withValues(alpha: 0.55),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white70,
            fixedSize: Size(42.w, 42.w),
          ),
          icon: const Icon(Icons.arrow_upward_rounded),
        ),
      ],
    );
  }
}
