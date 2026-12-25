import 'dart:async';

import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/reported_methods_settings.dart';
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/config_feedback.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toastification/toastification.dart';

/// Runs [ConfigFeedback] while the main screen is up: it follows the
/// connection and the configuration's label, and asks with the app's
/// toast. An answer is sent as the `config_feedback` analytics event, so
/// only with the user's consent. Draws nothing.
class ConfigFeedbackHost extends ConsumerStatefulWidget {
  const ConfigFeedbackHost({super.key, this.analytics});

  /// Gets the answer; the app's own statistics when null.
  final FirebaseAnalyticsService? analytics;

  /// How long the question stays when nothing takes it away.
  static const showFor = Duration(seconds: 5);

  @override
  ConsumerState<ConfigFeedbackHost> createState() => _ConfigFeedbackHostState();
}

class _ConfigFeedbackHostState extends ConsumerState<ConfigFeedbackHost> {
  late final ConfigFeedback _feedback = ConfigFeedback(
    show: _show,
    enabled: () => _onScreen && ref.read(configFeedbackSettingProvider),
    record: (method, liked) => unawaited(
      (widget.analytics ?? FirebaseAnalyticsService()).logConfigFeedback(
        ref.read(settingsProvider).reportedMethod(method),
        liked: liked,
      ),
    ),
  );

  // A page over the main screen, such as Premium, stops its tickers: the
  // question would come up on that page.
  bool get _onScreen => mounted && TickerMode.valuesOf(context).enabled;

  void _update() => _feedback.update(
    ref.read(connectionStateProvider).status,
    ref.read(groupStateProvider).groupName,
  );

  FeedbackPrompt _show(void Function(bool liked) answer) {
    final l10n = AppLocalizations.of(context);
    final item = ToastUtil.showToast(
      l10n.configFeedbackQuestion,
      duration: ConfigFeedbackHost.showFor,
      actions: [
        DefyxToastAction(
          label: l10n.configFeedbackLike,
          onTap: () => answer(true),
        ),
        DefyxToastAction(
          label: l10n.configFeedbackDislike,
          color: DefyxToast.secondaryActionColor,
          onTap: () => answer(false),
        ),
      ],
    );
    return _ToastPrompt(item);
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(connectionStateProvider, (_, _) => _update());
    ref.listenManual(groupStateProvider, (_, _) => _update());
    ref.listenManual(configFeedbackSettingProvider, (_, on) {
      if (!on) _feedback.close();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    _feedback.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _ToastPrompt implements FeedbackPrompt {
  _ToastPrompt(this._item);
  final ToastificationItem _item;

  // The host goes with the main screen, and may ask for this then.
  @override
  void dismiss() => ToastUtil.dismissLater(_item);
}
