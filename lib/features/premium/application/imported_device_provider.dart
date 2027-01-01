import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/data/api/imported_device_api.dart';
import 'package:defyx_vpn/features/premium/data/device_identity.dart';
import 'package:defyx_vpn/features/premium/domain/imported_device_answer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts this device for the subscription an imported config belongs to.
typedef CountImportedDevice =
    Future<ImportedDeviceAnswer?> Function({
      required String subscriptionId,
      required String link,
      int? countedAs,
    });

final countImportedDeviceProvider = Provider<CountImportedDevice>(
  (ref) => ({required subscriptionId, required link, countedAs}) async {
    final baseUrl = await premiumBaseUrl(ref.read(flowlineServiceProvider));
    if (baseUrl.isEmpty) return null;
    return ImportedDeviceApi(baseUrl).register(
      subscriptionId: subscriptionId,
      link: link,
      device: await thisDevice(),
      countedAs: countedAs,
    );
  },
);
