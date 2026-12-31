import 'dart:async';

import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/reported_methods_settings.dart';
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/config_feedback.dart';
import 'package:defyx_vpn/features/vpn/application/connection_rating_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toastification/toastification.dart';

/// Runs [ConfigFeedback] while the main screen is up: it follows the
/// connection and the configuration's label, and asks with the app's toast
/// (Figma "NavMenu v2 - Toast with Feedback"), never while an ad shows. An
/// answer goes to the core, which keeps it on this device, and is sent as
/// the `config_feedback` analytics event only with the user's consent. Draws
/// nothing.
class ConfigFeedbackHost extends ConsumerStatefulWidget {
  const ConfigFeedbackHost({super.key, this.adShowing = false, this.analytics});

  /// Whether the main screen shows an ad: the question waits until it's gone.
  final bool adShowing;

  /// Gets the answer; the app's own statistics when null.
  final FirebaseAnalyticsService? analytics;

  /// How long the question stays when nothing takes it away.
  static const showFor = Duration(seconds: 5);

  static const likeColor = Color(0xFF8FFFDF);
  static const dislikeColor = Color(0xFFFFD3D3);

  @override
  ConsumerState<ConfigFeedbackHost> createState() => _ConfigFeedbackHostState();
}

class _ConfigFeedbackHostState extends ConsumerState<ConfigFeedbackHost> {
  late final ConfigFeedback _feedback = ConfigFeedback(
    show: _show,
    enabled: () => _onScreen && ref.read(configFeedbackSettingProvider),
    record: _record,
  );

  /// The core learns from the answer on this device; the statistics only get
  /// it from users who share them.
  void _record(String method, bool liked) {
    final rating = ref.read(connectionRatingPortProvider);
    unawaited(rating.rateConnection(good: liked));
    unawaited(
      (widget.analytics ?? FirebaseAnalyticsService()).logConfigFeedback(
        ref.read(settingsProvider).reportedMethod(method),
        liked: liked,
      ),
    );
  }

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
          label: l10n.configFeedbackDislike,
          icon: 'assets/icons/thumb_down.svg',
          color: ConfigFeedbackHost.dislikeColor,
          onTap: () => answer(false),
        ),
        DefyxToastAction(
          label: l10n.configFeedbackLike,
          icon: 'assets/icons/thumb_up.svg',
          color: ConfigFeedbackHost.likeColor,
          onTap: () => answer(true),
        ),
      ],
    );
    return _ToastPrompt(item);
  }

  // No toast may come up while the screen builds: the question waits until
  // it is built.
  void _updateAdLater() => Future.microtask(() {
    if (mounted) _feedback.updateAd(showing: widget.adShowing);
  });

  @override
  void didUpdateWidget(ConfigFeedbackHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.adShowing != widget.adShowing) _updateAdLater();
  }

  @override
  void initState() {
    super.initState();
    _feedback.updateAd(showing: widget.adShowing);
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
