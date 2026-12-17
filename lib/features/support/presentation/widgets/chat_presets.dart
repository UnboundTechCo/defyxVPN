import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The ready-made questions over the text field, in a row that scrolls
/// sideways. The most asked topics in support: connecting, speed, logging
/// in and payments (defyx-support-assistant docs/knowledge-gaps-2026-12.md).
class ChatPresets extends StatelessWidget {
  const ChatPresets({super.key, required this.enabled, required this.onPick});

  final bool enabled;

  /// Sends the question as the user's message.
  final void Function(String question) onPick;

  static List<String> questions(AppLocalizations l10n) => [
    l10n.assistantPresetXray,
    l10n.assistantPresetSlow,
    l10n.assistantPresetLogin,
    l10n.assistantPresetPayment,
  ];

  @override
  Widget build(BuildContext context) {
    final presets = questions(AppLocalizations.of(context));
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        key: const ValueKey('chat-presets'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: presets.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (_, index) => ChatChip(
          label: presets[index],
          onTap: enabled ? () => onPick(presets[index]) : null,
        ),
      ),
    );
  }
}
