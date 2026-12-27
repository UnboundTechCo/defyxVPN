import 'dart:async';

import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';

/// A plan as the server lists it.
const threeMonths = PlansResponse(
  id: 7,
  name: 'Three months',
  description: 'Every location.',
  durationDays: 90,
  bandwidthLimit: 40,
  price: 10,
  internationalPriceMultiplier: 1.5,
);

/// Answers each request for the plans when the test says so.
class PlansOnDemandApi extends PremiumApiService {
  PlansOnDemandApi() : super(baseUrl: 'http://localhost');

  final requests = <Completer<List<PlansResponse>>>[];

  @override
  Future<List<PlansResponse>> getConfigs() {
    requests.add(Completer());
    return requests.last.future;
  }

  void answer(List<PlansResponse> plans) => requests.last.complete(plans);

  void fail() => requests.last.completeError(const ApiException('No answer'));
}
