import 'dart:io';

import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice_dialog.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard/setup_wizard_step.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard_dialog.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The first start: the privacy notice, whose "Got it" creates the VPN
/// profile, then the setup wizard, which shows the slow rest of the set-up
/// (Flowline, settings) step by step until the app can be used.
class FirstRunSetup {
  FirstRunSetup(this._ref, this._logic);

  final WidgetRef _ref;
  final MainScreenLogic _logic;

  Future<void> run() async {
    var profileCreated = false;
    await PrivacyNoticeDialog.show(_ref.context, () async {
      if (!_ref.context.mounted) return false;
      profileCreated = await VpnPorts.permission.prepareVpn();
      return profileCreated;
    });
    if (!profileCreated || !_ref.context.mounted) return;

    await SetupWizardDialog.show(_ref.context, steps: _steps());

    if (!(Platform.isAndroid || Platform.isIOS)) {
      await _logic.triggerAutoConnectIfEnabled();
    }
  }

  List<SetupWizardStep> _steps() => [
    SetupWizardStep(title: (l10n) => l10n.setupWizardStepProfile),
    SetupWizardStep(
      title: (l10n) => l10n.setupWizardStepFlowline,
      run: _fetchFlowline,
    ),
    SetupWizardStep(
      title: (l10n) => l10n.setupWizardStepConfiguration,
      run: _configure,
    ),
  ];

  Future<void> _fetchFlowline() async {
    final vpn = VPN(ProviderScope.containerOf(_ref.context));
    await vpn.initVPN();
  }

  Future<void> _configure() async {
    await _ref.read(settingsProvider.notifier).saveState();
    await _ref
        .read(adReadinessCoordinatorProvider.notifier)
        .markPrivacyAccepted();
  }
}
