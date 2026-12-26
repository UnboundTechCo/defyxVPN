import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'plans_dto.freezed.dart';
part 'plans_dto.g.dart';

@freezed
abstract class PlansResponse with _$PlansResponse {
  const factory PlansResponse({
    @JsonKey(name: "id") required int id,
    @JsonKey(name: "name") required String name,
    @JsonKey(name: "description") required String description,
    @JsonKey(name: "duration_days") required int durationDays,
    @JsonKey(name: "bandwidth_limit") required int bandwidthLimit,
    @JsonKey(name: "price") required double price,
    @JsonKey(name: "international_price_multiplier")
    required double internationalPriceMultiplier,

    /// Set when the buyer picks how many devices the plan is for.
    @JsonKey(
      name: "device_pricing",
      fromJson: DevicePricing.tryFromJson,
      includeIfNull: false,
    )
    DevicePricing? devicePricing,
  }) = _PlansResponse;

  factory PlansResponse.fromJson(Map<String, dynamic> json) =>
      _$PlansResponseFromJson(json);
}

@freezed
abstract class PlansListResponse with _$PlansListResponse {
  const factory PlansListResponse({
    @JsonKey(name: "configs") required List<PlansResponse> configs,
  }) = _PlansListResponse;

  factory PlansListResponse.fromJson(Map<String, dynamic> json) =>
      _$PlansListResponseFromJson(json);
}
