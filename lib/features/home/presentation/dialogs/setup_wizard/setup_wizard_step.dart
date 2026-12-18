import 'package:defyx_vpn/l10n/app_localizations.dart';

/// Where a step of the setup wizard stands.
enum SetupWizardStepStatus { pending, running, done }

/// One step of the first-run setup wizard: its title and the work it waits
/// for. A step with no work is already done when the wizard opens.
class SetupWizardStep {
  const SetupWizardStep({required this.title, this.run});

  final String Function(AppLocalizations l10n) title;

  /// The work this step stands for; null when it finished before the
  /// wizard opened (the VPN profile, created behind the privacy notice).
  final Future<void> Function()? run;

  bool get isDoneUpFront => run == null;
}
