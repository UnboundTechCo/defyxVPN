import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/shared/widgets/info_sheet.dart';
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
    return InfoSheet.show<void>(
      context,
      enableDrag: false,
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
      child: InfoSheetFrame(
        children: [
          InfoSheetTitle(
            _label,
            leading: AppIcons.premiumVerified(width: 20.w, height: 20.w),
          ),
          SizedBox(height: 20.h),
          InfoSheetText(l10n.marketplaceInfoDescription),
          SizedBox(height: 26.h),
          MarketplaceUsageView(
            usage: usage,
            onRetry: () => ref.invalidate(subscriptionUsageProvider(_label)),
          ),
          SizedBox(height: 25.h),
          MarketplaceJumpCard(isJumping: _isJumping, onJump: _handleJump),
          SizedBox(height: 20.h),
          const InfoSheetDoneButton(),
        ],
      ),
    );
  }
}
