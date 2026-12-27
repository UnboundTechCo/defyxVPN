import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/dashed_divider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_entrance.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_device_picker.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plan_summary.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_back_link.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// A chosen plan's page: what it includes, how many devices it is for when
/// it is sold per device (as in the bot and the Mini App), its price, and
/// Pay Now, which waits for a device count on such a plan.
class PremiumPlanDetails extends StatefulWidget {
  final PlansResponse plan;
  final WidgetRef ref;
  final VoidCallback onPaymentSuccess;

  /// Back to the list of plans.
  final VoidCallback onBack;

  const PremiumPlanDetails({
    super.key,
    required this.plan,
    required this.ref,
    required this.onPaymentSuccess,
    required this.onBack,
  });

  @override
  State<PremiumPlanDetails> createState() => _PremiumPlanDetailsState();
}

class _PremiumPlanDetailsState extends State<PremiumPlanDetails> {
  bool _isLoading = false;

  /// The plan's device counts; empty when it is sold whole.
  late final List<DeviceOption> _options =
      widget.plan.devicePricing?.options ?? const [];

  /// The chosen device count. A plan sold for a single count needs no choice.
  late DeviceOption? _option = _options.length == 1 ? _options.single : null;

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final mustChoose = _options.isNotEmpty && _option == null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PremiumBackLink(onTap: _isLoading ? null : widget.onBack),
              SizedBox(height: 9.h),
              PremiumPlanIntro(plan: plan),
              if (_options.length > 1) ...[
                SizedBox(height: 20.h),
                PremiumEntrance(
                  order: 1,
                  child: PremiumDevicePicker(
                    options: _options,
                    selected: _option?.devices,
                    onSelect: _isLoading
                        ? null
                        : (option) => setState(() => _option = option),
                  ),
                ),
              ],
              SizedBox(height: 20.h),
              DashedDivider(
                color: const Color(0xFFA9A9AA),
                thickness: 1,
                dashWidth: 6,
                dashSpace: 4,
              ),
              SizedBox(height: 20.h),
              PremiumPlanPrice(plan: plan, option: _option),
              SizedBox(height: 24.h),
              AppButton(
                label: AppLocalizations.of(context).payNow,
                onPressed: _handlePayNow,
                variant: AppButtonVariant.blue,
                round: AppButtonRound.circle,
                size: AppButtonSize.medium,
                isLoading: _isLoading,
                isDisabled: mustChoose,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handlePayNow() async {
    final plan = widget.plan;
    final devices = _option?.devices;
    final events = widget.ref.read(premiumEventsProvider);
    events.payStarted(plan, devices);
    setState(() {
      _isLoading = true;
    });

    try {
      final auth = await widget.ref.read(authProvider.future);
      if (!auth.isLoggedIn) {
        final registered = await Register(ref: widget.ref).guestModeLogin();
        if (!registered) {
          events.signInFailed(plan, devices);
          return;
        }
      }
      final premiumService = await widget.ref.read(
        premiumApiServiceProvider.future,
      );

      final String currentTimeZone = (await FlutterTimezone.getLocalTimezone())
          .identifier
          .toLowerCase();

      await premiumService.subscribeToPlan(
        plan.id,
        currentTimeZone,
        devices: devices,
      );
      events.paid(plan, devices);
      if (!mounted) return;
      ToastUtil.showToast(
        AppLocalizations.of(context).subscriptionSuccess,
        keepOnPageChange: true,
      );
      widget.onPaymentSuccess();
    } catch (error) {
      events.payFailed(plan, devices, error);
      ToastUtil.showToast(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
