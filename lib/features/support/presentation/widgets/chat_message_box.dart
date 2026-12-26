import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/support/application/support_draft_provider.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_input_bar.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The support form's text field: roomy, for one complete message, with a
/// button that says "Send" and, while it holds text, "Not sent yet". The
/// text is the draft's, so it is still there when the chat opens again or
/// the message did not go. [min]: the characters a message needs.
class ChatMessageBox extends ConsumerStatefulWidget {
  const ChatMessageBox({
    super.key,
    required this.onSend,
    this.prompt,
    this.min = 1,
    this.lines = 2,
  });

  final Future<bool> Function(String text) onSend;
  final String? prompt;
  final int min;

  /// Its height while empty.
  final int lines;

  @override
  ConsumerState<ChatMessageBox> createState() => _ChatMessageBoxState();
}

class _ChatMessageBoxState extends ConsumerState<ChatMessageBox> {
  late final _controller = TextEditingController(
    text: ref.read(supportDraftProvider).message,
  );
  var _tooShort = false;
  var _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _write(String text) {
    if (_tooShort) setState(() => _tooShort = false);
    ref.read(supportDraftProvider.notifier).write(text);
  }

  Future<void> _send() async {
    final draft = ref.read(supportDraftProvider);
    if (!draft.isLongEnough(widget.min)) {
      setState(() => _tooShort = true);
      return;
    }
    setState(() => _sending = true);
    await widget.onSend(draft.message);
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = supportDraftProvider.select((draft) => draft.message);
    // Sent or changed elsewhere, not typed here.
    ref.listen(message, (_, text) {
      if (text != _controller.text) _controller.text = text;
    });
    final empty = ref.watch(message).trim().isEmpty;
    final note = _tooShort
        ? l10n.supportFormTooShort
        : (empty ? null : l10n.supportFormNotSent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.prompt case final prompt?) ...[
          Text(prompt, style: _style(ChatColors.ink)),
          SizedBox(height: 8.h),
        ],
        TextField(
          key: const ValueKey('chat-message'),
          controller: _controller,
          onChanged: _write,
          enabled: !_sending,
          minLines: widget.lines,
          maxLines: 8,
          textInputAction: TextInputAction.newline,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(maxChatMessage)],
          style: _style(ChatColors.ink),
          cursorColor: ChatColors.ink,
          decoration: InputDecoration(
            hintText: l10n.supportFormMessage,
            hintStyle: _style(ChatColors.inkMuted),
            filled: true,
            fillColor: ChatColors.field,
            isDense: true,
            contentPadding: EdgeInsets.all(12.w),
            enabledBorder: _edge(ChatColors.line),
            disabledBorder: _edge(ChatColors.faintLine),
            focusedBorder: _edge(ChatColors.ink.withValues(alpha: 0.7)),
          ),
        ),
        if (note != null)
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Text(
              note,
              key: const ValueKey('chat-message-note'),
              style: _style(ChatColors.staff).copyWith(fontSize: 12.sp),
            ),
          ),
        SizedBox(height: 10.h),
        FilledButton(
          key: const ValueKey('chat-message-send'),
          onPressed: empty || _sending ? null : _send,
          style: FilledButton.styleFrom(
            backgroundColor: ChatColors.mine,
            foregroundColor: ChatColors.onMine,
            disabledBackgroundColor: ChatColors.field,
            disabledForegroundColor: ChatColors.inkMuted,
            minimumSize: Size.fromHeight(42.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            textStyle: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(l10n.assistantSend),
        ),
      ],
    );
  }

  TextStyle _style(Color color) =>
      TextStyle(color: color, fontSize: 13.sp, height: 1.4);

  OutlineInputBorder _edge(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14.r),
    borderSide: BorderSide(color: color),
  );
}
