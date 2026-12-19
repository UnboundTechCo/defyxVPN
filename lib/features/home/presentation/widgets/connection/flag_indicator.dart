import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shimmer/shimmer.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/shared/widgets/shimmer.dart';

class FlagIndicator extends ConsumerWidget {
  const FlagIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flagAsync = ref.watch(flagProvider);
    return flagAsync.when(
      data: (flag) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: SvgPicture.asset(
            'assets/flags/$flag.svg',
            height: 30.h,
            fit: BoxFit.fitHeight,
          ),
        );
      },
      loading: _loadingFlag,
      error: (_, __) => _errorFlag(),
    );
  }

  Widget _loadingFlag() {
    final animationService = AnimationService();

    return Shimmer.fromColors(
      baseColor: const Color(0xFF307065),
      highlightColor: const Color(0xFF1B483F),
      enabled: animationService.shouldAnimate(),
      child: FlagPlaceholder(width: 40.w),
    );
  }

  Widget _errorFlag() {
    return SvgPicture.asset('assets/flags/xx.svg', width: 40.w, height: 30.h);
  }
}
