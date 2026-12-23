import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

final isLoggedInProvider = FutureProvider<bool>((ref) async {
  final secureStorage = ref.watch(secureStorageProvider);

  final token = await secureStorage.read(premiumTokenKey);

  return token != null && token.isNotEmpty;
});

class SettingsPremiumWidget extends ConsumerWidget {
  final WidgetRef ref;
  final bool shouldExecuteAction;
  final bool Function()? onTapBefore;
  final bool autofocus;

  const SettingsPremiumWidget({
    super.key,
    required this.ref,
    this.shouldExecuteAction = true,
    this.onTapBefore,
    this.autofocus = false,
  });

  void _handleTap(BuildContext context) {
    if (!shouldExecuteAction) return;
    final shouldExecute = onTapBefore?.call() ?? true;
    // Over Preferences, so Back returns here.
    if (shouldExecute) context.push(DefyxVPNRoutes.premiumMarketplace.route);
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authProvider);

    return authState.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, st) => Text(l10n.error),
      data: (authData) {
        return Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.settingsMarketplace.toUpperCase(),
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                SizedBox(
                  width: 206.w,
                  child: Text(
                    l10n.marketplaceDescription,
                    style: TextStyle(fontSize: 13.sp, color: Colors.white60),
                    maxLines: 3,
                    softWrap: true,
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppIcons.info(
                      height: 16,
                      width: 16,
                      colorFilter: ColorFilter.mode(
                        Colors.white.withValues(alpha: 0.16),
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 4.w),

                    authData.isLoggedIn
                        ? Text(
                            l10n.loggedIn,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFFA3FF8C),
                            ),
                          )
                        : Text(
                            l10n.loginOrRegister,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFFFF9A9A),
                            ),
                          ),
                  ],
                ),
              ],
            ),
            SizedBox(width: 10.w),
            Container(
              width: 50,
              height: 50,
              padding: EdgeInsets.all(13.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.r),
                color: const Color(0xFF6F7987),
              ),
              child: AppIcons.shop(width: 24, height: 24),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isReady = ref.watch(authProvider).hasValue;

    // The whole card is one focus stop for the remote.
    return TvFocusable(
      autofocus: autofocus,
      onTap: isReady ? () => _handleTap(context) : null,
      behavior: HitTestBehavior.translucent,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.all(15.w),
        decoration: BoxDecoration(
          // #EAEAEA29
          // color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.16),
            width: 1,
          ),
        ),
        child: _buildContent(context, ref),
      ),
    );
  }
}
