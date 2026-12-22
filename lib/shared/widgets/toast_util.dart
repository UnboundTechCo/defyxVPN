import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/swipe_to_dismiss.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

class ToastUtil {
  /// Shows [message] as the app's toast at the top of the screen; with
  /// [actions], such as "Retry", at its end. A tapped action closes it, and
  /// so does a swipe to the left, to the right or upward. The item returned
  /// lets the caller close it too (`toastification.dismiss`).
  static ToastificationItem showToast(
    String message, {
    Duration duration = const Duration(seconds: 5),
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
