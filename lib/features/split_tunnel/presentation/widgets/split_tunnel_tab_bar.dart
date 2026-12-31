import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';

const double _disabledOpacity = 0.4;

enum SplitTunnelTab {
  addresses,
  apps,
  country;

  /// Whether this tab opens in [mode]. A country's sites skip the tunnel
  /// only while excluding, so the Country tab opens in that mode alone.
  bool isEnabledIn(SplitTunnelMode mode) =>
      this != country || mode == SplitTunnelMode.excludeSelected;

  String label(AppLocalizations l10n) => switch (this) {
    addresses => l10n.splitTunnelTabAddresses,
    apps => l10n.splitTunnelTabApps,
    country => l10n.splitTunnelTabCountry,
  };
}

/// Every tab, always shown; one [mode] doesn't open is dimmed and can't be
/// tapped or focused.
class SplitTunnelTabBar extends StatelessWidget {
  final SplitTunnelMode mode;
  final SplitTunnelTab selected;
  final ValueChanged<SplitTunnelTab> onChanged;

  const SplitTunnelTabBar({
    super.key,
    required this.mode,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        children: [
          for (final tab in SplitTunnelTab.values)
            _TabSegment(
              label: tab.label(l10n),
              isSelected: tab == selected,
              onTap: tab.isEnabledIn(mode) ? () => onChanged(tab) : null,
            ),
        ],
      ),
    );
  }
}

class _TabSegment extends StatelessWidget {
  final String label;
  final bool isSelected;

  /// Null disables the tab.
  final VoidCallback? onTap;

  const _TabSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TvFocusRing(
        borderRadius: BorderRadius.circular(100.r),
        child: Semantics(
          button: true,
          selected: isSelected,
          enabled: onTap != null,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(100.r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.symmetric(vertical: 10.h),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1D1D1D)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Opacity(
                opacity: onTap == null ? _disabledOpacity : 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontFamily: AppTheme.fontFamily,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
