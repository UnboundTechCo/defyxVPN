// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plans_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlansResponse _$PlansResponseFromJson(Map<String, dynamic> json) =>
    _PlansResponse(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String,
      durationDays: (json['duration_days'] as num).toInt(),
      bandwidthLimit: (json['bandwidth_limit'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      internationalPriceMultiplier:
          (json['international_price_multiplier'] as num).toDouble(),
      devicePricing: DevicePricing.tryFromJson(json['device_pricing']),
    );

Map<String, dynamic> _$PlansResponseToJson(_PlansResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'duration_days': instance.durationDays,
      'bandwidth_limit': instance.bandwidthLimit,
      'price': instance.price,
      'international_price_multiplier': instance.internationalPriceMultiplier,
      'device_pricing': ?instance.devicePricing,
    };

_PlansListResponse _$PlansListResponseFromJson(Map<String, dynamic> json) =>
    _PlansListResponse(
      configs: (json['configs'] as List<dynamic>)
          .map((e) => PlansResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PlansListResponseToJson(_PlansListResponse instance) =>
    <String, dynamic>{'configs': instance.configs};
