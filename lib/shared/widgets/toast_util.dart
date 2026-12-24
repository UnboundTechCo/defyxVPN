import 'dart:async';

import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/swipe_to_dismiss.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

class ToastUtil {
  /// How long a question waits for its answer: long enough to read it.
  static const Duration askFor = Duration(seconds: 10);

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

  /// Shows [message] as the app's toast at the top of the screen; with
  /// [actions], such as "Retry", at its end. A tapped action closes it, and
  /// so does a swipe to the left, to the right or upward. The item returned
  /// lets the caller close it too (`toastification.dismiss`, or
  /// [dismissLater]). With a null [duration] it stays until one of these
  /// closes it.
  static ToastificationItem showToast(
    String message, {
    Duration? duration = const Duration(seconds: 5),
    List<DefyxToastAction> actions = const [],
  }) {
    return toastification.showCustom(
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
                    onTap: () {
                      toastification.dismiss(item);
                      action.onTap();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
