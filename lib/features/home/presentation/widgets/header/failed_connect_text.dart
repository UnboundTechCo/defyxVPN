import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/application/failed_connect_note.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the status after a failed connect: that the network is the cause,
/// as the core found it, or what to change to get through.
class FailedConnectText extends ConsumerWidget {
  const FailedConnectText({super.key});

  static String _textOf(FailedConnectNote note, AppLocalizations l10n) =>
      switch (note) {
        FailedConnectNote.abroadCut => l10n.networkStatusCut,
        FailedConnectNote.offline => l10n.networkStatusOffline,
        FailedConnectNote.turnBuiltInOn => l10n.failedBuiltInOff(
          l10n.settingsResetToDefault,
        ),
        FailedConnectNote.turnDeepScanOn => l10n.failedTryDeepScan(
          l10n.settingsDeepScan,
        ),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = ref.watch(failedConnectNoteProvider);
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: AlignmentDirectional.centerStart,
      child: note == null
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _textOf(note, AppLocalizations.of(context)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: AppTheme.fontFamily,
                    color: const Color(0xFFFFC0C0),
                  ),
                ),
              ),
            ),
    );
  }
}
