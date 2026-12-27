import 'dart:async';

import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';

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
