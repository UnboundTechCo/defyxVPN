import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/shimmer.dart';
import 'package:defyx_vpn/features/logs/application/logs_provider.dart';

class LoggerStatusWidget extends ConsumerWidget {
  const LoggerStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final animationService = AnimationService();
    final loggerState = ref.watch(loggerStateProvider);
    final groupState = ref.watch(groupStateProvider);
    final statusInfo = _getLoggerStatusInfo(
      context,
      loggerState.status,
      groupState.groupName,
    );

    return AnimatedSize(
      duration: animationService.adjustDuration(
        const Duration(milliseconds: 300),
      ),
      curve: Curves.easeInOut,
      alignment: AlignmentDirectional.centerStart,
      child: TweenAnimationBuilder<double>(
        key: ValueKey<String>(statusInfo.text),
        duration: animationService.adjustDuration(
          const Duration(milliseconds: 350),
        ),
        tween: Tween<double>(begin: 0.0, end: 1.0),
        curve: Curves.easeInOut,
        builder: (context, value, child) {
          if (loggerState.status == LoggerStatus.loading) {
            return Shimmer.fromColors(
              baseColor: const Color(0xFF4161A6),
              highlightColor: const Color(0xFF23499C),
              enabled: animationService.shouldAnimate(),
              child: StepsPlaceholder(width: 120.w),
            );
          }
          return Opacity(
            opacity: value,
            child: Transform.scale(
              scale: 0.95 + (0.05 * value),
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                statusInfo.text,
                textAlign: TextAlign.start,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: statusInfo.color,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  ({String text, Color color}) _getLoggerStatusInfo(
    BuildContext context,
    LoggerStatus? status,
    String groupName,
  ) {
    const defaultColor = Color(0xFFA7A7A7);
    final l10n = AppLocalizations.of(context);

    switch (status) {
      case LoggerStatus.loading:
        return (text: 'LOADING', color: defaultColor);
      case LoggerStatus.connecting:
        if (groupName.isEmpty) {
          return (text: 'CONNECTING', color: defaultColor);
        }
        final fixedGroupName = groupName.length > 10
            ? '${groupName.substring(0, 10)}...'
            : groupName;
        return (text: l10n.connectingVia(fixedGroupName), color: defaultColor);
      case LoggerStatus.switching_method:
        return (text: l10n.switchingMethod, color: defaultColor);
      default:
        return (text: 'LOADING', color: defaultColor);
    }
  }
}
