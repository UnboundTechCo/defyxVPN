// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_pricing_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeviceOption _$DeviceOptionFromJson(Map<String, dynamic> json) =>
    _DeviceOption(
      devices: (json['devices'] as num).toInt(),
      dataVolumeGb: (json['data_volume_gb'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      internationalPrice: (json['international_price'] as num).toDouble(),
    );

Map<String, dynamic> _$DeviceOptionToJson(_DeviceOption instance) =>
    <String, dynamic>{
      'devices': instance.devices,
      'data_volume_gb': instance.dataVolumeGb,
      'price': instance.price,
      'international_price': instance.internationalPrice,
    };

_DevicePricing _$DevicePricingFromJson(Map<String, dynamic> json) =>
    _DevicePricing(
      options: (json['options'] as List<dynamic>)
          .map((e) => DeviceOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DevicePricingToJson(_DevicePricing instance) =>
    <String, dynamic>{'options': instance.options};
