import 'dart:async';

import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/swipe_to_dismiss.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

class ToastUtil {
  /// How long a question waits for its answer: long enough to read it.
  static const Duration askFor = Duration(seconds: 10);

  /// The app's toast setup: one toast at a time, so a new one takes the old
  /// one's place.
  static const config = ToastificationConfig(
    maxToastLimit: 1,
    blockBackgroundInteraction: false,
    applyMediaQueryViewInsets: true,
  );

  /// The last toast shown, unless it was kept on a page change.
  static ToastificationItem? _pageToast;

  /// Asks [question] in a toast with Confirm and Cancel (Figma "Insights -
  /// Toast"). [onConfirm] may run after the page that asked is gone.
  static void confirm(
    AppLocalizations l10n,
    String question, {
    required VoidCallback onConfirm,
  }) => showToast(
    question,
    duration: askFor,
    actions: [
      DefyxToastAction(label: l10n.confirm, onTap: onConfirm),
      DefyxToastAction(
        label: l10n.cancel,
        color: DefyxToast.secondaryActionColor,
        onTap: () {},
      ),
    ],
  );

  /// Takes [item] away just after the current frame, so it is safe while the
  /// widget tree is locked: from a `dispose`, or a change Riverpod tells of
  /// while the screen builds. The toast list rebuilds at once, which the
  /// framework refuses then.
  static void dismissLater(ToastificationItem item) =>
      scheduleMicrotask(() => toastification.dismiss(item));

  /// Another page has come up: the toast shown on the one left goes, just
  /// after the frame.
  static void closePageToast() {
    final toast = _pageToast;
    _pageToast = null;
    if (toast != null) dismissLater(toast);
  }

  /// Shows [message] as the app's toast at the top of the screen; with
  /// [actions], such as "Retry", at its end. A tapped action closes it at
  /// once, and so does a swipe to the left, to the right or upward. The item returned
  /// lets the caller close it too (`toastification.dismiss`, or
  /// [dismissLater]). With a null [duration] it stays until one of these
  /// closes it. Another page closes it too ([closePageToast]), unless
  /// [keepOnPageChange]: for news of what is taking the user to another
  /// page, such as "Account deleted".
  static ToastificationItem showToast(
    String message, {
    Duration? duration = const Duration(seconds: 5),
    List<DefyxToastAction> actions = const [],
    bool keepOnPageChange = false,
  }) {
    final item = toastification.showCustom(
      alignment: Alignment.topCenter,
      autoCloseDuration: duration,
      builder: (context, item) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 6.h),
        child: Material(
          color: Colors.transparent,
          child: SwipeToDismiss(
            onDismissed: () =>
                toastification.dismiss(item, showRemoveAnimation: false),
            child: DefyxToast(
              message: message,
              actions: [
                for (final action in actions)
                  DefyxToastAction(
                    label: action.label,
                    color: action.color,
                    icon: action.icon,
                    onTap: () {
                      toastification.dismiss(item, showRemoveAnimation: false);
                      action.onTap();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    // toastification adds it after the next frame, which a still screen may
    // not ask for: until then it can be neither seen nor taken away.
    SchedulerBinding.instance.ensureVisualUpdate();
    _pageToast = keepOnPageChange ? null : item;
    return item;
  }
}
