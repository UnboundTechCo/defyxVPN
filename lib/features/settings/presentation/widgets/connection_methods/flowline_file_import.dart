import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Lets the user pick a `.dfx` config file and saves it as an offline
/// flowline. A file that isn't text is ignored, like one that fails
/// verification.
void importFlowlineFile(IFlowlineService flowline) {
  FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['dfx']).then((
    result,
  ) async {
    if (result == null) return;
    final String content;
    try {
      content = await result.xFile.readAsString();
    } catch (e, stack) {
      // Android pickers don't always enforce the extension: a binary file
      // fails to decode as UTF-8.
      AppLog.error('Failed to read imported config: $e');
      CrashReportingService().recordError(
        e,
        stack,
        reason: 'Imported config is not text',
      );
      return;
    }
    await flowline.saveFlowline(offlineMode: true, flowLine: content);
  });
}

/// The sync menu's trigger: an icon that spins on update, and the label.
class SyncMenuLabel extends StatelessWidget {
  const SyncMenuLabel({super.key, required this.rotation});

  final Animation<double> rotation;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedBuilder(
          animation: rotation,
          builder: (context, child) {
            return Transform.rotate(
              angle: rotation.value * 2 * 3.14159,
              child: child,
            );
          },
          child: Icon(
            Icons.cached,
            size: 20.sp,
            color: const Color(0xFFD5FFBA),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          AppLocalizations.of(context).synchronization.toUpperCase(),
          style: TextStyle(
            fontSize: 12.sp,
            fontFamily: AppTheme.fontFamily,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFD5FFBA),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
