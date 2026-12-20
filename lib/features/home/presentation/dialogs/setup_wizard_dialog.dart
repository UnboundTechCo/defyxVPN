import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_style.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard/setup_wizard_step.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard/setup_wizard_step_row.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The first-run setup, shown before the privacy notice: the slow
/// start-up work (fetching the Flowline, updating the settings) runs step
/// by step in view, [stepGap] apart so each tick is seen, and the wait has
/// a reason. It closes by itself once every step is done; taps outside it
/// and Back do nothing.
class SetupWizardDialog extends StatefulWidget {
  const SetupWizardDialog({
    super.key,
    required this.steps,
    this.stepGap = const Duration(seconds: 1),
    this.closeDelay = const Duration(milliseconds: 700),
  });

  final List<SetupWizardStep> steps;

  /// The pause after a step that ran is ticked, before the next starts.
  final Duration stepGap;

  /// How long the finished list stays up, so the last tick is seen.
  final Duration closeDelay;

  static Future<void> show(
    BuildContext context, {
    required List<SetupWizardStep> steps,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          PopScope(canPop: false, child: SetupWizardDialog(steps: steps)),
    );
  }

  @override
  State<SetupWizardDialog> createState() => _SetupWizardDialogState();
}

class _SetupWizardDialogState extends State<SetupWizardDialog> {
  late final List<SetupWizardStepStatus> _statuses = [
    for (final step in widget.steps)
      step.isDoneUpFront
          ? SetupWizardStepStatus.done
          : SetupWizardStepStatus.pending,
  ];

  @override
  void initState() {
    super.initState();
    _runSteps();
  }

  Future<void> _runSteps() async {
    var ranOne = false;
    for (var i = 0; i < widget.steps.length; i++) {
      final run = widget.steps[i].run;
      if (run == null) continue;
      if (ranOne) {
        await Future<void>.delayed(widget.stepGap);
        if (!mounted) return;
      }
      ranOne = true;
      setState(() => _statuses[i] = SetupWizardStepStatus.running);
      try {
        await run();
      } catch (e) {
        // A failed step must not keep the user out of the app.
        AppLog.error('Setup wizard step ${i + 1} failed: $e');
      }
      if (!mounted) return;
      setState(() => _statuses[i] = SetupWizardStepStatus.done);
    }
    await Future<void>.delayed(widget.closeDelay);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bodySize = PrivacyNoticeStyle.bodySize(
      MediaQuery.sizeOf(context).width,
    );
    final steps = widget.steps;

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: PrivacyNoticeStyle.maxWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.setupWizardTitle,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: bodySize * 1.3,
                    fontWeight: FontWeight.w700,
                    color: PrivacyNoticeStyle.titleColor,
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text(
                l10n.setupWizardIntro,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: bodySize,
                  height: 1.5,
                  color: PrivacyNoticeStyle.bodyColor,
                ),
              ),
              SizedBox(height: 18),
              for (var i = 0; i < steps.length; i++)
                SetupWizardStepRow(
                  number: i + 1,
                  title: steps[i].title(l10n),
                  status: _statuses[i],
                  isLast: i == steps.length - 1,
                  bodySize: bodySize,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
