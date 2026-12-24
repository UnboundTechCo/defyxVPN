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
/// core finds the connection slow: once each time it turns slow, so not
/// again after a tap on Not now or on coming back to the main screen. The
/// toast goes when the connection is no longer slow, or another config or
/// connection starts. Draws nothing.
class ConfigNavOffer extends ConsumerStatefulWidget {
  const ConfigNavOffer({super.key, required this.onMove});

  final Future<bool> Function(ConfigMove move) onMove;

  /// How long the offer stays at most when nothing takes it away.
  static const showFor = Duration(seconds: 30);

  @override
  ConsumerState<ConfigNavOffer> createState() => _ConfigNavOfferState();
}

class _ConfigNavOfferState extends ConsumerState<ConfigNavOffer> {
  ToastificationItem? _toast;

  void _update() {
    if (!ref.read(configNavProvider).slow) {
      _dismiss();
      return;
    }
    if (_toast != null || ref.read(slowConnectionOfferedProvider)) return;
    ref.read(slowConnectionOfferedProvider.notifier).state = true;
    final l10n = AppLocalizations.of(context);
    _toast = ToastUtil.showToast(
      l10n.slowConnectionOffer,
      duration: ConfigNavOffer.showFor,
      actions: [
        DefyxToastAction(
          label: l10n.slowConnectionNext,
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

  void _dismiss() {
    final toast = _toast;
    _toast = null;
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
    ref.listenManual(configNavProvider, (_, _) => _updateLater());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    // The toast lives above the screen, which may not be rebuilt while it
    // is taken down: it goes just after.
    final toast = _toast;
    _toast = null;
    if (toast != null) Future.microtask(() => toastification.dismiss(toast));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
