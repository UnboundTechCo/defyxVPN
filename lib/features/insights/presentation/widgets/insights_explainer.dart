import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/widgets/info_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What one part of the Insights screen means, in the app's info sheet
/// (as the subscription usage sheet): one [title], saying where it stands
/// now, and the explanation under it.
class InsightsExplainer extends StatelessWidget {
  const InsightsExplainer({super.key, required this.title, required this.body});

  final String title;
  final String body;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String body,
  }) => InfoSheet.show<void>(
    context,
    builder: (_) => InsightsExplainer(title: title, body: body),
  );

  @override
  Widget build(BuildContext context) {
    return InfoSheetFrame(
      children: [
        InfoSheetTitle(title),
        SizedBox(height: 20.h),
        InfoSheetText(body),
        SizedBox(height: 26.h),
        // On TV, OK closes it. Elsewhere the button isn't focused, which
        // would draw it raised, unlike the subscription usage sheet's.
        InfoSheetDoneButton(autofocus: TvSupport.isTv),
      ],
    );
  }
}
