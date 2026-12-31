import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/shimmer.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/logger_status_widget.dart';

class AnalyzingContent extends ConsumerWidget {
  const AnalyzingContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final animationService = AnimationService();
    // One sentence for screen readers: "Config 3 of 12, connecting via …".
    return MergeSemantics(
      child: Row(
        children: [
          Consumer(
            builder: (context, ref, child) {
              final deepScanEnabled = ref
                  .read(settingsProvider.notifier)
                  .isDeepScanEnabled();

              final flowLineState = ref.watch(flowLineProvider);
              final currentStep = flowLineState.step;
              final totalSteps = deepScanEnabled
                  ? "∞"
                  : flowLineState.totalSteps;

              if (totalSteps == 0 || currentStep == 0) {
                return Shimmer.fromColors(
                  baseColor: const Color(0xFF4161A6),
                  highlightColor: const Color(0xFF23499C),
                  enabled: animationService.shouldAnimate(),
                  child: StepsPlaceholder(width: 40.w),
                );
              }

              final l10n = AppLocalizations.of(context);
              return Semantics(
                label: deepScanEnabled
                    ? l10n.spokenConfigStepOnly(currentStep)
                    : l10n.spokenConfigStep(
                        currentStep,
                        flowLineState.totalSteps,
                      ),
                excludeSemantics: true,
                child: Row(
                  children: [
                    Text(
                      "$currentStep/",
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: const Color(0xFFA7A7A7),
                        fontSize: 16.sp,
                        fontFamily: AppTheme.fontFamily,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    Text(
                      "$totalSteps",
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: const Color(0xFFA7A7A7),
                        fontSize: deepScanEnabled ? 24.sp : 16.sp,
                        fontFamily: AppTheme.fontFamily,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          SizedBox(width: 10.w),
          AppIcons.arrowRight(width: 14.w, height: 14.h),
          SizedBox(width: 10.w),
          LoggerStatusWidget(),
        ],
      ),
    );
  }
}
