import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_send_button.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The server's limit on one message.
const maxChatMessage = 1000;

/// The text field and send button, as tall as each other on one line; the
/// field grows upward and the button stays at its foot. [onSend] returns
/// whether the text went: the field is cleared at once and filled again
/// when it did not.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({super.key, required this.canSend, required this.onSend});

  final bool canSend;
  final Future<bool> Function(String text) onSend;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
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
    // The field draws its border around its content, not around a minimum
    // height, so its padding makes one line exactly the button's height.
    final fontSize = 13.sp;
    final lineHeight = MediaQuery.textScalerOf(context).scale(fontSize) * _line;
    final padding = ((ChatSendButton.size - lineHeight) / 2).clamp(4.0, 40.0);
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
            textAlignVertical: TextAlignVertical.center,
            inputFormatters: [LengthLimitingTextInputFormatter(maxChatMessage)],
            style: TextStyle(
              color: ChatColors.ink,
              fontSize: fontSize,
              height: _line,
            ),
            cursorColor: ChatColors.ink,
            decoration: InputDecoration(
              hintText: l10n.assistantInputHint,
              // One line, like the empty field: a long hint ends in "…".
              hintMaxLines: 1,
              hintStyle: TextStyle(
                color: ChatColors.inkMuted,
                fontSize: fontSize,
                height: _line,
              ),
              filled: true,
              fillColor: ChatColors.field,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: padding,
              ),
              enabledBorder: _edge(ChatColors.line),
              focusedBorder: _edge(ChatColors.ink.withValues(alpha: 0.7)),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        ChatSendButton(onPressed: ready ? _send : null),
      ],
    );
  }

  /// The text's line height, fixed so the field's height can be worked out.
  static const _line = 1.3;

  OutlineInputBorder _edge(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(22.r),
    borderSide: BorderSide(color: color),
  );
}
