import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/notifications/domain/app_notification.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
import 'package:defyx_vpn/shared/widgets/app_dialog.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shows one [AppNotification]: its text, a button for its link when the
/// app may open it (the same links as tips, [safeTipLink]) and "Got it".
class NotificationDialog extends StatelessWidget {
  const NotificationDialog({super.key, required this.notification});

  final AppNotification notification;

  static Future<void> show(BuildContext context, AppNotification n) =>
      showDialog<void>(
        context: context,
        builder: (_) => NotificationDialog(notification: n),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final link = safeTipLink(notification.url);

    return AppDialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notification.title.isNotEmpty) ...[
            Text(
              notification.title,
              style: TextStyle(
                fontSize: 18.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 12.h),
          ],
          Text(
            notification.body,
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: AppTheme.fontFamily,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          SizedBox(height: 24.h),
          if (link != null) ...[
            AppButton(
              label: l10n.notificationOpenLink,
              onPressed: () {
                Navigator.of(context).pop();
                openLink(link, title: notification.title);
              },
              round: AppButtonRound.medium,
              autofocus: TvSupport.isTv,
            ),
            SizedBox(height: 8.h),
          ],
          AppButton(
            label: l10n.gotIt,
            onPressed: () => Navigator.of(context).pop(),
            variant: link == null
                ? AppButtonVariant.primary
                : AppButtonVariant.secondary,
            round: AppButtonRound.medium,
            autofocus: TvSupport.isTv && link == null,
          ),
        ],
      ),
    );
  }
}
