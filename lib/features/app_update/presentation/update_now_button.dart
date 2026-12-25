import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The update dialog's main button. While the app downloads the update
/// itself ([progress] not null) it shows how far it is and can't be tapped.
class UpdateNowButton extends StatelessWidget {
  const UpdateNowButton({
    super.key,
    required this.onUpdate,
    required this.progress,
  });

  final VoidCallback onUpdate;
  final ValueListenable<double?> progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<double?>(
      valueListenable: progress,
      builder: (context, value, _) => SizedBox(
        width: double.infinity,
        height: 44.h,
        child: ElevatedButton(
          autofocus: TvSupport.isTv,
          onPressed: value == null ? onUpdate : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF21AD86),
            disabledBackgroundColor: const Color(0xFF21AD86),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Text(
            value == null
                ? l10n.updateNow
                : l10n.updateDownloadProgress((value * 100).floor()),
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
