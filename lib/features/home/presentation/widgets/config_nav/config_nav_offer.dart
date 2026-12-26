import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toastification/toastification.dart';

/// Offers the config navigator's next config, in the app's toast, when the
/// core finds the connection slow, failing the apps or dead: once each time
/// it turns so, so not again after a tap on Not now or on coming back to the
/// main screen. With no other config it offers to connect again. The toast
/// goes when the connection is fine again, or another config or connection
/// starts. Draws nothing.
class ConfigNavOffer extends ConsumerStatefulWidget {
  const ConfigNavOffer({super.key, required this.onMove});

  final Future<bool> Function(ConfigMove move) onMove;

  /// How long the offer on a slow connection stays at most. On the others,
  /// where nothing works until the user acts, it stays until it is answered.
  static const showFor = Duration(seconds: 30);

  @override
  ConsumerState<ConfigNavOffer> createState() => _ConfigNavOfferState();
}

class _ConfigNavOfferState extends ConsumerState<ConfigNavOffer> {
  late final AppLifecycleListener _lifecycle;
  ToastificationItem? _toast;
  NextConfigReason? _offered;

  // In the background no frame is drawn: a toast shown then comes up once
  // the user is back, also when the connection is fine again by then.
  bool get _inView => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
    _ => true,
  };

  void _update() {
    final nav = ref.read(configNavProvider);
    final reason = nav.offerNext;
    if (reason != _offered) _dismiss();
    if (reason == null || _toast != null || !_inView) return;
    if (ref.read(nextConfigOfferedProvider)) return;
    ref.read(nextConfigOfferedProvider.notifier).state = true;
    _offered = reason;
    final l10n = AppLocalizations.of(context);
    _toast = ToastUtil.showToast(
      _text(l10n, reason, another: nav.visible),
      duration: reason == NextConfigReason.slow ? ConfigNavOffer.showFor : null,
      actions: [
        DefyxToastAction(
          label: nav.visible ? l10n.slowConnectionNext : l10n.connectAgain,
          onTap: () {
            _toast = null;
            widget.onMove(ConfigMove.nextConfig);
          },
        ),
        DefyxToastAction(
          label: l10n.slowConnectionNotNow,
          color: DefyxToast.secondaryActionColor,
          onTap: () => _toast = null,
        ),
      ],
    );
  }

  /// What is wrong, and what may help: [another] config, if there is one.
  static String _text(
    AppLocalizations l10n,
    NextConfigReason reason, {
    required bool another,
  }) => switch (reason) {
    NextConfigReason.slow =>
      another ? l10n.slowConnectionOffer : l10n.slowConnectionAgain,
    NextConfigReason.failing =>
      another ? l10n.failingConnectionOffer : l10n.failingConnectionAgain,
    NextConfigReason.dead =>
      another ? l10n.deadConnectionOffer : l10n.deadConnectionAgain,
  };

  void _dismiss() {
    final toast = _toast;
    _toast = null;
    _offered = null;
    if (toast != null) toastification.dismiss(toast);
  }

  // Riverpod can tell of a change while the screen builds, when no toast
  // may be shown or taken away: [_update] waits until it is built.
  void _updateLater() => Future.microtask(() {
    if (mounted) _update();
  });

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onShow: _updateLater);
    ref.listenManual(configNavProvider, (_, _) => _updateLater());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    // The toast lives above the screen, which may not be rebuilt while it
    // is taken down: it goes just after.
    final toast = _toast;
    _toast = null;
    if (toast != null) ToastUtil.dismissLater(toast);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
