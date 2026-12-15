import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/connection_status_text.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/connection_state_widget.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/analyzing_status.dart';

class HeaderSection extends ConsumerWidget {
  final VoidCallback onSecretTap;
  final VoidCallback? onPingRefresh;

  const HeaderSection({
    super.key,
    required this.onSecretTap,
    this.onPingRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: GestureDetector(
                    onTap: onSecretTap,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: l10n.headerTitleFirst,
                            style: TextStyle(
                              fontSize: 35.sp,
                              fontFamily: AppTheme.fontFamily,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFFC927),
                            ),
                          ),
                          TextSpan(
                            text: l10n.headerTitleRest,
                            style: TextStyle(
                              fontSize: 32.sp,
                              fontFamily: AppTheme.fontFamily,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFFFFC927),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Flexible(child: ConnectionStatusText()),
              ],
            ),
            ConnectionStateWidget(onPingRefresh: onPingRefresh),
            SizedBox(height: 8.h),
            AnalyzingStatus(),
          ],
        ),
      ],
    );
  }
}
