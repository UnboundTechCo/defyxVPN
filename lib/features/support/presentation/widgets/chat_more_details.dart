import 'package:defyx_vpn/features/support/presentation/widgets/assistant_preference_switches.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/web_view/custom_webview_screen.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The privacy policy's section on the assistant.
const assistantPrivacyUrl =
    'https://defyxvpn.com/privacy-policy#defyx-assistant';

/// "AI Answers can be wrong!" and an underlined "More details" under the
/// chat's text field. Closed it is one quiet line, so the chat keeps the
/// room; opened it shows what the chat may use (the
/// share and help-improve switches), that the answers come from AI and can
/// be wrong, and the privacy policy.
class ChatMoreDetails extends StatefulWidget {
  const ChatMoreDetails({super.key});

  @override
  State<ChatMoreDetails> createState() => _ChatMoreDetailsState();
}

class _ChatMoreDetailsState extends State<ChatMoreDetails> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(
      color: ChatColors.inkMuted,
      fontSize: 10.sp,
      height: 1.35,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 10.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  l10n.assistantAiShortNotice,
                  key: const ValueKey('chat-ai-short-notice'),
                  style: style,
                ),
              ),
              TvFocusable(
                key: const ValueKey('chat-more-details'),
                onTap: () => setState(() => _open = !_open),
                borderRadius: BorderRadius.circular(8.r),
                child: Semantics(
                  button: true,
                  expanded: _open,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 4.h,
                    ),
                    child: Text(
                      l10n.assistantMoreDetails,
                      style: style.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: ChatColors.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: _open ? _details(l10n, style) : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _details(AppLocalizations l10n, TextStyle style) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AssistantPreferenceSwitches(
        style: style.copyWith(
          color: ChatColors.ink,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      SizedBox(height: 6.h),
      Text(
        l10n.assistantAiNotice,
        key: const ValueKey('chat-ai-notice'),
        textAlign: TextAlign.center,
        style: style,
      ),
      Center(
        child: InkWell(
          key: const ValueKey('chat-privacy-policy'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CustomWebViewScreen(
                url: assistantPrivacyUrl,
                title: l10n.privacyPolicy,
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Text(
              l10n.privacyPolicy,
              style: style.copyWith(
                color: ChatColors.ink,
                decoration: TextDecoration.underline,
                decorationColor: ChatColors.ink,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
