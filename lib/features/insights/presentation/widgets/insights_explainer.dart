import 'package:defyx_vpn/shared/widgets/info_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What one part of the Insights screen means, in the app's info sheet
/// (as the subscription usage sheet): its [title], the explanation and,
/// for a check, where it stands [now].
class InsightsExplainer extends StatelessWidget {
  const InsightsExplainer({
    super.key,
    required this.title,
    required this.body,
    this.now,
  });

  final String title;
  final String body;
  final String? now;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String body,
    String? now,
  }) => InfoSheet.show<void>(
    context,
    builder: (_) => InsightsExplainer(title: title, body: body, now: now),
  );

  @override
  Widget build(BuildContext context) {
    return InfoSheetFrame(
      children: [
        InfoSheetTitle(title),
        SizedBox(height: 20.h),
        InfoSheetText(body),
        if (now != null) ...[
          SizedBox(height: 14.h),
          InfoSheetText(now!, emphasis: true),
        ],
        SizedBox(height: 26.h),
        // On TV, OK closes it.
        const InfoSheetDoneButton(autofocus: true),
      ],
    );
  }
}
