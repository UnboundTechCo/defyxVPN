import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_pricing_dto.freezed.dart';
part 'device_pricing_dto.g.dart';

/// One device count a premium plan is sold for (the backend's
/// `device_pricing`, as the bot and the Mini App list it): the data it comes
/// with (GB, 0 is unlimited) and its price in Iran and everywhere else.
@freezed
abstract class DeviceOption with _$DeviceOption {
  const factory DeviceOption({
    @JsonKey(name: 'devices') required int devices,
    @JsonKey(name: 'data_volume_gb') required double dataVolumeGb,
    @JsonKey(name: 'price') required double price,
    @JsonKey(name: 'international_price') required double internationalPrice,
  }) = _DeviceOption;

  factory DeviceOption.fromJson(Map<String, dynamic> json) =>
      _$DeviceOptionFromJson(json);
}

/// The device counts a plan is sold for, from the fewest to the most.
@freezed
abstract class DevicePricing with _$DevicePricing {
  const factory DevicePricing({
    @JsonKey(name: 'options') required List<DeviceOption> options,
  }) = _DevicePricing;

  factory DevicePricing.fromJson(Map<String, dynamic> json) =>
      _$DevicePricingFromJson(json);

  /// The pricing in [json], or null when there is none or it is malformed:
  /// the plan is then sold whole, as before devices could be chosen.
  static DevicePricing? tryFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    try {
      final pricing = DevicePricing.fromJson(json);
      return pricing.options.isEmpty ? null : pricing;
    } on Object {
      return null;
    }
  }
}
