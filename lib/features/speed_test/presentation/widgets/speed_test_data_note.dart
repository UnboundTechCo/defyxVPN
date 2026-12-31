import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The line under the Speed Test page's headline: what a test uses at most
/// and, once one is done, what it used.
class SpeedTestDataNote extends StatelessWidget {
  const SpeedTestDataNote({super.key, required this.state});

  final SpeedTestState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: Text(
        state.testCompleted
            ? l10n.speedTestUsed(state.result.usedMegabytes)
            : l10n.speedTestMayUse(SpeedMeasurementConfig.mostMegabytes),
        textAlign: TextAlign.start,
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 14.sp,
          color: const Color(0xFFABABAB),
        ),
      ),
    );
  }
}
