import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How big the pictures beside the messages are.
double get chatAvatarSize => 28.w;

/// The Defyx robot, as on the tips card.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icons/messages.png',
    width: chatAvatarSize,
    height: chatAvatarSize,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

/// The support team's picture.
class StaffAvatar extends StatelessWidget {
  const StaffAvatar({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: chatAvatarSize,
    height: chatAvatarSize,
    decoration: const BoxDecoration(
      color: ChatColors.staffTint,
      shape: BoxShape.circle,
    ),
    child: Icon(
      Icons.support_agent,
      color: ChatColors.staff,
      size: chatAvatarSize * 0.62,
    ),
  );
}
