import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_style.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard/setup_wizard_step.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// One step of the setup wizard: its status mark, "STEP n" and its title,
/// with a short line down to the next step unless it is the last.
class SetupWizardStepRow extends StatelessWidget {
  const SetupWizardStepRow({
    super.key,
    required this.number,
    required this.title,
    required this.status,
    required this.isLast,
    required this.bodySize,
  });

  static const double _markSize = 22;

  final int number;
  final String title;
  final SetupWizardStepStatus status;
  final bool isLast;
  final double bodySize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            SizedBox(height: 6),
            SizedBox.square(dimension: _markSize, child: _mark()),
            if (!isLast) _connector(),
          ],
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.setupWizardStepLabel(number),
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: bodySize * 0.72,
                  letterSpacing: 0.6,
                  color: PrivacyNoticeStyle.hintColor,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: bodySize,
                  fontWeight: FontWeight.w600,
                  color: status == SetupWizardStepStatus.pending
                      ? PrivacyNoticeStyle.bodyColor
                      : PrivacyNoticeStyle.titleColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mark() {
    return switch (status) {
      SetupWizardStepStatus.done => const DecoratedBox(
        decoration: BoxDecoration(
          color: PrivacyNoticeStyle.accent,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, size: 16, color: Colors.white),
      ),
      SetupWizardStepStatus.running => const Padding(
        padding: EdgeInsets.all(2),
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: PrivacyNoticeStyle.accent,
        ),
      ),
      SetupWizardStepStatus.pending => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: PrivacyNoticeStyle.dividerColor, width: 2),
        ),
      ),
    };
  }

  Widget _connector() {
    final done = status == SetupWizardStepStatus.done;
    return Container(
      width: 2,
      height: 18,
      margin: EdgeInsets.symmetric(vertical: 4),
      color: done
          ? PrivacyNoticeStyle.accent.withValues(alpha: 0.5)
          : PrivacyNoticeStyle.dividerColor,
    );
  }
}
