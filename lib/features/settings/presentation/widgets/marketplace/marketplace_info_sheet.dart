import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/vpn/application/vpn.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/jump_server_dialog.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_jump_card.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_usage_view.dart';
import 'package:defyx_vpn/features/premium/application/marketplace_info_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MarketplaceInfoSheet extends ConsumerStatefulWidget {
  final SettingsItem item;

  const MarketplaceInfoSheet({super.key, required this.item});

  static Future<void> show(BuildContext context, SettingsItem item) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (_) => MarketplaceInfoSheet(item: item),
    );
  }

  @override
  ConsumerState<MarketplaceInfoSheet> createState() =>
      _MarketplaceInfoSheetState();
}

class _MarketplaceInfoSheetState extends ConsumerState<MarketplaceInfoSheet> {
  bool _isJumping = false;

  String get _label => widget.item.title;

  Future<void> _handleJump() async {
    if (_isJumping) return;

    final l10n = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final isVpnRunning = ref.read(connectionStateProvider).status.isVpnRunning;

    if (isVpnRunning) {
      final confirmed = await JumpServerDialog.show(context);
      if (confirmed != true || !mounted) return;
    }

    setState(() => _isJumping = true);
    try {
      if (isVpnRunning) {
        await VPN(container).disconnectIfRunning(ref);
      }
      await ref.read(marketplaceInfoServiceProvider).jumpServer(_label);
      ToastUtil.showToast(l10n.marketplaceInfoJumpSuccess);
      if (mounted) {
        ref.invalidate(subscriptionUsageProvider(_label));
      }
    } catch (error) {
      ToastUtil.showToast(
        '${l10n.marketplaceInfoJumpFailed}: ${_errorMessage(error)}',
      );
    } finally {
      if (mounted) {
        setState(() => _isJumping = false);
      }
    }
  }

  String _errorMessage(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final usage = ref.watch(subscriptionUsageProvider(_label));

    return PopScope(
      canPop: !_isJumping,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(38.w, 29.h, 38.w, 38.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                SizedBox(height: 20.h),
                Text(
                  l10n.marketplaceInfoDescription,
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontFamily: AppTheme.fontFamily,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF8A8A8A),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 26.h),
                MarketplaceUsageView(
                  usage: usage,
                  onRetry: () =>
                      ref.invalidate(subscriptionUsageProvider(_label)),
                ),
                SizedBox(height: 25.h),
                MarketplaceJumpCard(isJumping: _isJumping, onJump: _handleJump),
                SizedBox(height: 20.h),
                AppButton(
                  label: l10n.gotIt,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        AppIcons.premiumVerified(width: 20.w, height: 20.w),
        SizedBox(width: 13.w),
        Expanded(
          child: Text(
            _label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18.sp,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
