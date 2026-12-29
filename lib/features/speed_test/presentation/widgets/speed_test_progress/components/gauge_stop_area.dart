import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The gauge as a button that stops the running test. Before a test
/// ([onStop] is null) it is just the gauge: the start button inside it is
/// the focus target and has its own ring.
class GaugeStopArea extends StatelessWidget {
  const GaugeStopArea({super.key, required this.onStop, required this.child});

  final VoidCallback? onStop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final running = onStop != null;
    return TvFocusRing(
      enabled: running,
      borderRadius: BorderRadius.circular(24.r),
      fillWhenFocused: false,
      child: Semantics(
        button: running,
        label: running ? l10n.speedTest : null,
        hint: running ? l10n.spokenStopSpeedTest : null,
        child: InkWell(
          onTap: onStop,
          // While a test runs, OK on the remote stops it.
          autofocus: TvSupport.isTv && running,
          child: child,
        ),
      ),
    );
  }
}
