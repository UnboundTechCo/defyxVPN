import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the support team is doing with the open ticket, in their colour.
class ChatTicketBanner extends StatelessWidget {
  const ChatTicketBanner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chat-ticket-banner'),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: ChatColors.staffTint,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ChatColors.staff.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.support_agent, color: ChatColors.staff, size: 18.w),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: ChatColors.ink,
                fontSize: 12.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
