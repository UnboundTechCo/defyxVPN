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

/// The first start: the setup wizard, which shows the slow set-up work
/// (Flowline, settings) step by step, then the privacy notice, whose "Got
/// it" creates the VPN profile. Only once that is done may ads load.
///
/// [steps] and [prepareVpn] replace the real work in tests.
class FirstRunSetup {
  FirstRunSetup(
    this._ref,
    this._logic, {
    List<SetupWizardStep>? steps,
    Future<bool> Function()? prepareVpn,
  }) : _givenSteps = steps,
       _prepareVpn = prepareVpn ?? VpnPorts.permission.prepareVpn;

  final WidgetRef _ref;
  final MainScreenLogic _logic;
  final List<SetupWizardStep>? _givenSteps;
  final Future<bool> Function() _prepareVpn;

  Future<void> run() async {
    await SetupWizardDialog.show(_ref.context, steps: _givenSteps ?? _steps());
    if (!_ref.context.mounted) return;

    var profileCreated = false;
    await PrivacyNoticeDialog.show(_ref.context, () async {
      if (!_ref.context.mounted) return false;
      profileCreated = await _prepareVpn();
      return profileCreated;
    });
    if (!profileCreated) return;
    await _ref
        .read(adReadinessCoordinatorProvider.notifier)
        .markPrivacyAccepted();
    if (!_ref.context.mounted) return;

    if (!(Platform.isAndroid || Platform.isIOS)) {
      await _logic.triggerAutoConnectIfEnabled();
    }
  }

  List<SetupWizardStep> _steps() => [
    SetupWizardStep(
      title: (l10n) => l10n.setupWizardStepFlowline,
      run: _fetchFlowline,
    ),
    SetupWizardStep(
      title: (l10n) => l10n.setupWizardStepConfiguration,
      run: _ref.read(settingsProvider.notifier).saveState,
    ),
  ];

  Future<void> _fetchFlowline() async {
    final vpn = VPN(ProviderScope.containerOf(_ref.context));
    await vpn.initVPN();
  }
}
