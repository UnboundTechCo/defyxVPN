import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/features/app_update/domain/update_type.dart';

class CustomUpdateDialogAlternative {
  static Future<bool?> showUpdateDialog(
    BuildContext context, {
    required UpdateType updateType,
    List<dynamic>? features,
    String? description,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: updateType == UpdateType.optional,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          content: Container(
            width: 343.w,
            padding: EdgeInsets.only(
              left: 31.w,
              right: 31.w,
              top: 24.h,
              bottom: 24.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  updateType == UpdateType.optional
                      ? AppLocalizations.of(context).updateAvailable
                      : AppLocalizations.of(context).updateRequired,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
