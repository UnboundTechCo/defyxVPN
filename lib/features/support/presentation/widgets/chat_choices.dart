import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A question of the support form with its answers to pick from; [skip]
/// passes it over.
class ChatChoices extends StatelessWidget {
  const ChatChoices({
    super.key,
    required this.question,
    required this.choices,
    required this.onPick,
    this.skip,
    this.onSkip,
  });

  final String question;
  final List<(Object value, String label)> choices;
  final ValueChanged<Object> onPick;
  final String? skip;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: TextStyle(
            color: ChatColors.ink,
            fontSize: 13.sp,
            height: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final (value, label) in choices)
              ChatOption(
                key: ValueKey('chat-option-$value'),
                label: label,
                onTap: () => onPick(value),
              ),
            if (skip != null)
              ChatOption(
                key: const ValueKey('chat-option-skip'),
                label: skip!,
                muted: true,
                onTap: onSkip,
              ),
          ],
        ),
      ],
    );
  }
}

/// One answer to pick. [picked]: it is taken, and a tap takes it back.
class ChatOption extends StatelessWidget {
  const ChatOption({
    super.key,
    required this.label,
    required this.onTap,
    this.picked = false,
    this.muted = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool picked;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final ink = picked
        ? ChatColors.onMine
        : (muted ? ChatColors.inkMuted : ChatColors.ink);
    return Semantics(
      selected: picked,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: picked ? ChatColors.mine : ChatColors.field,
          side: BorderSide(
            color: picked || muted ? Colors.transparent : ChatColors.line,
          ),
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          minimumSize: Size(0, 32.h),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          // The button's own style would drop the app's font.
          textStyle: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label)),
            if (picked) ...[
              SizedBox(width: 6.w),
              Icon(Icons.close_rounded, size: 14.w),
            ],
          ],
        ),
      ),
    );
  }
}
