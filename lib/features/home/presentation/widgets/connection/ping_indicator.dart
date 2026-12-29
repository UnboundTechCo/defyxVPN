import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/shimmer.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';

class PingIndicator extends ConsumerWidget {
  final VoidCallback? onRefresh;

  const PingIndicator({super.key, this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TvFocusRing(
      borderRadius: BorderRadius.circular(6.r),
      ringOutset: 3,
      fillWhenFocused: false,
      child: _buildButton(),
    );
  }

  Widget _buildButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        onTap: onRefresh,
        child: Consumer(
          builder: (context, ref, child) {
            final l10n = AppLocalizations.of(context);
            final ping = ref.watch(pingProvider);
            final pingLoading = ref.watch(pingLoadingProvider);
            final isLoading = pingLoading || ping.isEmpty || ping == "0";
            return Semantics(
              button: true,
              label: isLoading
                  ? l10n.spokenPingMeasuring
                  : l10n.spokenPing(ping),
              hint: isLoading ? null : l10n.spokenPingAgain,
              excludeSemantics: true,
              child: isLoading ? _pingLoading() : _pingValue(ping),
            );
          },
        ),
      ),
    );
  }

  Widget _pingValue(String ping) {
    return Row(
      children: [
        SizedBox(width: 10.w),
        Text(
          ping,
          style: TextStyle(
            fontSize: 16.sp,
            fontFamily: AppTheme.fontFamily,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        Text(
          ' ms',
          style: TextStyle(
            fontSize: 16.sp,
            fontFamily: AppTheme.fontFamily,
            fontWeight: FontWeight.w300,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _pingLoading() {
    final animationService = AnimationService();
    const period = Duration(milliseconds: 1500);
    return Shimmer.fromColors(
      period: period,
      // A ping that failed stays here until the next one.
      loop: animationService.decorationLoops(period),
      baseColor: const Color(0xFF307065),
      highlightColor: const Color(0xFF1B483F),
      enabled: animationService.shouldAnimate(),
      child: PingPlaceholder(width: 52.w),
    );
  }
}
