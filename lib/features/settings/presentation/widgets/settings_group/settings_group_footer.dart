import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/offline_flowline_widget.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/sync_menu_dropdown.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the connection methods: the sync menu, the reset button (its icon
/// spins on reset) and, for an offline flowline, its details.
class SettingsGroupFooter extends ConsumerStatefulWidget {
  const SettingsGroupFooter({super.key, required this.onReset});

  final VoidCallback onReset;

  @override
  ConsumerState<SettingsGroupFooter> createState() =>
      _SettingsGroupFooterState();
}

class _SettingsGroupFooterState extends ConsumerState<SettingsGroupFooter>
    with SingleTickerProviderStateMixin {
  final AnimationService _animationService = AnimationService();
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: _animationService.adjustDuration(
        const Duration(milliseconds: 500),
      ),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  void _handleReset() {
    if (_animationService.shouldAnimate()) {
      _rotationController.forward().then((_) {
        _rotationController.reset();
      });
    }
    if (ref.read(hapticsProvider)) {
      HapticFeedback.mediumImpact();
    }
    widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    final flowlineData = ref.watch(flowLineProvider);
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SyncMenuDropdown(),
              Spacer(),
              TvFocusable(
                onTap: _handleReset,
                borderRadius: BorderRadius.circular(6.r),
                ringOutset: 4,
                child: Row(
                  children: [
                    AnimatedBuilder(
                      animation: _rotationAnimation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotationAnimation.value * 2 * 3.14159,
                          child: Icon(
                            Icons.refresh,
                            color: const Color(0xFFFF9A9A),
                            size: 16.sp,
                          ),
                        );
                      },
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      AppLocalizations.of(context).settingsResetToDefault,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontFamily: AppTheme.fontFamily,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFFF9A9A),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (flowlineData.mode.isNotEmpty && flowlineData.mode != "online")
            Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: OfflineFlowlineWidget(),
            ),
        ],
      ),
    );
  }
}
