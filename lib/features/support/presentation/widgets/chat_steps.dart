import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show NumberFormat;

/// "1. Write everything, 2. Press Send, 3. Wait for the answer", always in
/// view under the chat, with the [current] one lit.
class ChatSteps extends StatelessWidget {
  const ChatSteps({super.key, required this.current, required this.onTicket});

  final SupportStep current;

  /// The answer comes from the support team, not from the assistant.
  final bool onTicket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.supportFormSteps,
      child: Padding(
        key: const ValueKey('chat-steps'),
        padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 6.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final step in SupportStep.values)
              Expanded(
                child: _Step(
                  key: ValueKey('chat-step-${step.name}'),
                  number: step.index + 1,
                  active: step == current,
                  label: switch (step) {
                    SupportStep.write => l10n.supportFormStepWrite,
                    SupportStep.send => l10n.supportFormStepSend,
                    SupportStep.wait =>
                      onTicket
                          ? l10n.supportFormStepWaitSupport
                          : l10n.supportFormStepWait,
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.number,
    required this.label,
    required this.active,
  });

  final int number;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    TextStyle text(Color color) => TextStyle(
      color: color,
      fontSize: 11.sp,
      height: 1.25,
      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
    );
    return Semantics(
      selected: active,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Column(
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? ChatColors.mine : ChatColors.field,
              ),
              child: Text(
                NumberFormat.decimalPattern(locale).format(number),
                style: text(active ? ChatColors.onMine : ChatColors.inkMuted),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: text(active ? ChatColors.ink : ChatColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
