import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/app_dialog.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Where the history is kept, and a button that deletes it after asking.
class HistoryFooter extends ConsumerWidget {
  const HistoryFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          l10n.insightsPrivacyNote,
          textAlign: TextAlign.center,
          style: InsightsStyle.sectionLabel().copyWith(
            letterSpacing: 0,
            fontSize: 12.sp,
          ),
        ),
        InsightsLink(
          text: l10n.insightsClearHistory,
          onTap: () async {
            final yes = await showDialog<bool>(
              context: context,
              builder: (_) => const _ClearDialog(),
            );
            if (yes == true) await clearInsightsHistory(ref);
          },
        ),
      ],
    );
  }
}

class _ClearDialog extends StatelessWidget {
  const _ClearDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppDialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.insightsClearConfirm,
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: AppTheme.fontFamily,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
          SizedBox(height: 24.h),
          AppButton(
            label: l10n.insightsClearYes,
            onPressed: () => Navigator.of(context).pop(true),
            variant: AppButtonVariant.error,
          ),
          SizedBox(height: 8.h),
          AppButton(
            label: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(false),
            variant: AppButtonVariant.secondary,
            autofocus: TvSupport.isTv,
          ),
        ],
      ),
    );
  }
}
