import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the chat's text field: "Share my account and device details" and
/// "Help improve the assistant", both on until the user turns them off.
class ChatPrivacySwitches extends ConsumerWidget {
  const ChatPrivacySwitches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final preferences = ref.watch(assistantPreferencesProvider);
    final notifier = ref.read(assistantPreferencesProvider.notifier);
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 6.h),
      child: Column(
        children: [
          _SwitchRow(
            key: const ValueKey('chat-share-details'),
            label: l10n.assistantShareDetails,
            value: preferences.shareDetails,
            onChanged: notifier.setShareDetails,
          ),
          _SwitchRow(
            key: const ValueKey('chat-help-improve'),
            label: l10n.assistantHelpImprove,
            value: preferences.training,
            onChanged: notifier.setTraining,
          ),
        ],
      ),
    );
  }
}

/// A label and a small switch. The switch stays on the right in every
/// language, as switches do across the app; the label follows the locale.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                textDirection: textDirection,
                textAlign: TextAlign.left,
                style: TextStyle(color: ChatColors.inkMuted, fontSize: 11.sp),
              ),
            ),
            SizedBox(width: 8.w),
            // The switch paints at its own size; drawn smaller here, in
            // the room kept for it.
            SizedBox(
              width: 40.w,
              height: 24.h,
              child: Transform.scale(
                scale: 0.75,
                child: DefyxSwitch(value: value, onChanged: onChanged),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
