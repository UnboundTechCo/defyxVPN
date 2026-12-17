import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A message in place of the chat (loading, failed, switched off), with up
/// to two buttons. As tall as its content: the chat's card hugs it.
class ChatNotice extends StatelessWidget {
  const ChatNotice({
    super.key,
    required this.text,
    this.loading = false,
    this.action,
    this.onAction,
    this.secondAction,
    this.onSecondAction,
  });

  final String text;
  final bool loading;
  final String? action;
  final VoidCallback? onAction;
  final String? secondAction;
  final VoidCallback? onSecondAction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) ...[
              const CircularProgressIndicator(color: ChatColors.ink),
              SizedBox(height: 16.h),
            ],
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: ChatColors.ink, fontSize: 13.sp),
            ),
            if (action != null) ...[
              SizedBox(height: 16.h),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: ChatColors.mine,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: Text(action!),
              ),
            ],
            if (secondAction != null)
              TextButton(
                onPressed: onSecondAction,
                style: TextButton.styleFrom(foregroundColor: ChatColors.ink),
                child: Text(secondAction!),
              ),
          ],
        ),
      ),
    );
  }
}
