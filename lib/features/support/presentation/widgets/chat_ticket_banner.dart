import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Over the text field once a person has the ticket: messages now go to
/// the support team.
class ChatTicketBanner extends StatelessWidget {
  const ChatTicketBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chat-ticket-banner'),
      margin: EdgeInsets.symmetric(horizontal: 16.w),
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
              AppLocalizations.of(context).assistantTicketBanner,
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
