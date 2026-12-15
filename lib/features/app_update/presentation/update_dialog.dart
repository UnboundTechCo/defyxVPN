import 'package:defyx_vpn/core/config/global_vars.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:defyx_vpn/features/app_update/domain/update_store_url.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_feature_item.dart';
import 'package:defyx_vpn/features/app_update/domain/update_type.dart';

class CustomUpdateDialog {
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
        return PopScope(
          canPop: updateType == UpdateType.optional,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
              horizontal: 28.w,
              vertical: 24.h,
            ),
            child: Container(
              width: MediaQuery.of(context).size.width - 32.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: SingleChildScrollView(
                child: Padding(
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
                      SizedBox(height: 12.h),
                      if (updateType == UpdateType.optional) ...[
                        Text(
                          description ??
                              AppLocalizations.of(
                                context,
                              ).updateOptionalMessage,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey,
                            height: 1.4,
                          ),
                        ),
                      ] else ...[
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0x80151920),
                              height: 1.4,
                            ),
                            text:
                                description ??
                                AppLocalizations.of(
                                  context,
                                ).updateRequiredMessage,
                          ),
                        ),
                      ],
                      if (updateType == UpdateType.optional &&
                          features != null) ...[
                        SizedBox(height: 16.h),
                        ...features.map(
                          (feature) => Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: UpdateFeatureItem(text: feature),
                          ),
                        ),
                      ],
                      SizedBox(height: 20.h),
                      SizedBox(
                        width: double.infinity,
                        height: 44.h,
                        child: ElevatedButton(
                          autofocus: TvSupport.isTv,
                          onPressed: () async {
                            final url = updateStoreUrl(GlobalVars.appBuildType);
                            final uri = Uri.parse(url);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                            }
                            // Implement the update logic here, e.g., open app store or download page
                            // Navigator.of(context).pop(true),
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF21AD86),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context).updateNow,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (updateType == UpdateType.optional) ...[
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: double.infinity,
                          height: 44.h,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFF5F5F5),
                              foregroundColor: Colors.black54,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context).notNow,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
