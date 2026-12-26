import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Whether the buyer pays Iran's prices: the device's time zone is Tehran's.
Future<bool> pricesInIran() async {
  final zone = await FlutterTimezone.getLocalTimezone();
  return zone.identifier.toLowerCase().contains('tehran');
}

/// A price in credits, or a range of them: a plan sold per device costs from
/// its fewest devices' price to its most until a device count is picked.
class PlanQuote {
  const PlanQuote(this.min, this.max);

  /// What [plan] costs in the buyer's market ([inIran]): for [option] once
  /// one is picked, else the range of its device options, else all of it.
  factory PlanQuote.of(
    PlansResponse plan, {
    required bool inIran,
    DeviceOption? option,
  }) {
    double priceOf(DeviceOption o) => inIran ? o.price : o.internationalPrice;
    if (option != null) return PlanQuote.single(priceOf(option));
    final options = plan.devicePricing?.options ?? const <DeviceOption>[];
    if (options.isEmpty) {
      return PlanQuote.single(
        inIran ? plan.price : plan.price * plan.internationalPriceMultiplier,
      );
    }
    final prices = options.map(priceOf).toList()..sort();
    return PlanQuote(prices.first, prices.last);
  }

  const PlanQuote.single(double price) : this(price, price);

  final double min;
  final double max;

  bool get isRange => min != max;

  /// [min] as credits are written: with two decimals.
  String get minText => min.toStringAsFixed(2);
  String get maxText => max.toStringAsFixed(2);
}
