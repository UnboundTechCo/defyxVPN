import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/web_view/custom_webview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The privacy policy's section on the assistant.
const assistantPrivacyUrl =
    'https://defyxvpn.com/privacy-policy#defyx-assistant';

/// Under the chat's text field: the answers come from AI on our own server
/// and can be wrong, what to keep out of the chat, what we keep and for how
/// long, a link to the privacy policy, and one to the switches for what the
/// chat may use (Settings › Diagnostics & Experiments).
class ChatAiNotice extends ConsumerWidget {
  const ChatAiNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(
      color: ChatColors.inkMuted,
      fontSize: 10.sp,
      height: 1.35,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
      child: Column(
        children: [
          Text(
            l10n.assistantAiNotice,
            key: const ValueKey('chat-ai-notice'),
            textAlign: TextAlign.center,
            style: style,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16.w,
            children: [
              _NoticeLink(
                key: const ValueKey('chat-privacy-policy'),
                label: l10n.privacyPolicy,
                style: style,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CustomWebViewScreen(
                      url: assistantPrivacyUrl,
                      title: l10n.privacyPolicy,
                    ),
                  ),
                ),
              ),
              _NoticeLink(
                key: const ValueKey('chat-sharing-settings'),
                label: l10n.assistantSharingSettings,
                style: style,
                onTap: () =>
                    ref.read(settingsUiPortProvider).showDiagnostics(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// An underlined link in the notice.
class _NoticeLink extends StatelessWidget {
  const _NoticeLink({
    super.key,
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Text(
        label,
        style: style.copyWith(
          color: ChatColors.ink,
          decoration: TextDecoration.underline,
          decorationColor: ChatColors.ink,
        ),
      ),
    ),
  );
}
