import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/logs/application/crash_logs_provider.dart';
import 'package:defyx_vpn/features/logs/presentation/log_clear_button.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What a crash is called in the list and in the copied text.
String crashLogTitle(AppLocalizations l10n, CrashLogKind kind) =>
    switch (kind) {
      CrashLogKind.core => l10n.crashLogCore,
      CrashLogKind.tunnel => l10n.crashLogTunnel,
      CrashLogKind.recovered => l10n.crashLogRecovered,
    };

/// The kept crashes in a scrolling box, each under what crashed and when,
/// with a Clear button over them. The crash text itself is code and reads
/// left to right in every language.
class CrashLogList extends StatelessWidget {
  const CrashLogList({super.key, required this.crashes, required this.onClear});

  final List<CrashLog> crashes;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final box = BoxDecoration(
      color: const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(12.r),
    );
    if (crashes.isEmpty) {
      return Container(
        decoration: box,
        padding: EdgeInsets.all(16.w),
        child: Text(l10n.crashLogsEmpty, style: _textStyle(Colors.black54)),
      );
    }

    final rows = [
      for (final crash in crashes) ...[
        (
          heading: true,
          text: '${crashLogTitle(l10n, crash.kind)} · ${crashTime(crash.at)}',
        ),
        for (final line in crash.text.split('\n'))
          (heading: false, text: line.replaceAll('\t', '    ')),
      ],
    ];
    return Container(
      decoration: box,
      height: MediaQuery.sizeOf(context).height * 0.5,
      child: Stack(
        children: [
          ListView.builder(
            padding: EdgeInsets.fromLTRB(12.w, 36.h, 12.w, 16.h),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              if (row.heading) {
                return Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 0 : 16.h),
                  child: Text(
                    row.text,
                    style: _textStyle(
                      Colors.black87,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                );
              }
              return Directionality(
                textDirection: TextDirection.ltr,
                child: Text(row.text, style: _textStyle(Colors.red[700]!)),
              );
            },
          ),
          Positioned(
            top: 8.h,
            right: 8.w,
            child: LogClearButton(onClear: onClear),
          ),
        ],
      ),
    );
  }

  TextStyle _textStyle(Color color) =>
      TextStyle(color: color, fontFamily: AppTheme.fontFamily, fontSize: 11.sp);
}
