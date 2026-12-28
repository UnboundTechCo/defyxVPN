import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_switcher.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_details.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_options.dart';
import 'package:defyx_vpn/features/premium/application/premium_wallet_provider.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum PlansScreenState { options, details }

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  PlansScreenState state = PlansScreenState.options;

  Future<void> _navigateToDetails() async {
    final plan = ref.read(selectedPlanProvider);
    if (plan != null) ref.read(premiumEventsProvider).planChosen(plan);
    setState(() {
      state = PlansScreenState.details;
    });
  }

  void _backToOptions() => setState(() {
    state = PlansScreenState.options;
  });

  Future<void> _onPaymentSuccess() async {
    setState(() {
      state = PlansScreenState.options;
    });
    context.go(DefyxVPNRoutes.settings.route);
    ref.invalidate(balanceProvider);
    await ref
        .read(flowlineServiceProvider)
        .saveFlowline(offlineMode: false, forceUpdate: true);
  }

  @override
  Widget build(BuildContext context) {
    return PremiumSwitcher(child: _buildStep());
  }

  Widget _buildStep() {
    final selectedPlan = ref.watch(selectedPlanProvider);
    if (state == PlansScreenState.options) {
      return PremiumPlanSelect(navigateToDetails: _navigateToDetails);
    } else if (state == PlansScreenState.details) {
      return PremiumPlanDetails(
        plan: selectedPlan!,
        ref: ref,
        onPaymentSuccess: _onPaymentSuccess,
        onBack: _backToOptions,
      );
    } else {
      return PremiumPlanSelect(navigateToDetails: _navigateToDetails);
    }
  }
}
