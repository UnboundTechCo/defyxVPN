import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';
import 'package:defyx_vpn/features/connection_methods/domain/imported_plan.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_secure_storage.dart';

// Shared by the marketplace tests: a plan with a subscription link, a fake
// premium server and the fakes around it.

const marketplaceLabel = 'Premium 1M DE';
const marketplaceLink = 'https://panel.example.com:2096/sub/1c5e7a42';
const marketplaceJumpedLink = 'https://sub2.example.com:9449/tiger/1c5e7a42';
const marketplaceUsageJson = {
  'used_volume_gb': 201,
  'remaining_volume_gb': 99,
  'total_volume_gb': 300,
  'remaining_days': 3,
  'total_days': 60,
  'expire_at': '2026-11-27T18:02:55.918Z',
};

String marketplaceFlowLine(String link) => jsonEncode([
  {'label': 'WARP', 'enabled': true},
  {
    'label': 'Premium 1M SOS',
    'isPremium': true,
    'steps': [
      {'url': 'vless://id@host:1'},
    ],
  },
  {
    'label': marketplaceLabel,
    'isPremium': true,
    'steps': [
      {'url': 'base64://dmxlc3M6Ly8='},
      {'url': link},
    ],
  },
]);

class FakePremiumServer {
  late final HttpServer _server;
  final List<String> requests = [];
  final List<String> usageLinks = [];
  final List<Object?> transferBodies = [];
  final List<String?> authorizations = [];
  int? failStatus;
  Object failBody = const {'message': 'Unauthorized', 'statusCode': 401};

  String get baseUrl => 'http://127.0.0.1:${_server.port}/';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handle);
  }

  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    final segments = request.uri.pathSegments;
    requests.add('${request.method} ${request.uri.path}');
    authorizations.add(request.headers.value(HttpHeaders.authorizationHeader));

    final response = request.response;
    response.headers.contentType = ContentType.json;

    if (failStatus != null) {
      response.statusCode = failStatus!;
      response.write(jsonEncode(failBody));
    } else if (request.method == 'GET' &&
        segments.length == 3 &&
        segments[1] == 'usage-link') {
      usageLinks.add(segments.last);
      response.write(jsonEncode(marketplaceUsageJson));
    } else if (request.method == 'GET' &&
        segments.length == 3 &&
        segments.last == 'usage') {
      response.write(jsonEncode({...marketplaceUsageJson, 'devices': 5}));
    } else if (request.method == 'PATCH' &&
        request.uri.path == '/subscription/transfer-server') {
      transferBodies.add(jsonDecode(body));
    } else {
      response.statusCode = HttpStatus.notFound;
    }
    await response.close();
  }
}

class FakeMarketplaceFlowlineService implements IFlowlineService {
  final FakeSecureStorage storage;
  final List<({bool offlineMode, bool forceUpdate})> saves = [];

  FakeMarketplaceFlowlineService(this.storage);

  @override
  Future<void> saveFlowline({
    required bool offlineMode,
    bool forceUpdate = false,
  }) async {
    saves.add((offlineMode: offlineMode, forceUpdate: forceUpdate));
    storage.values[flowLineKey] = marketplaceFlowLine(marketplaceJumpedLink);
  }

  @override
  Future<String> getFlowline() async => '';

  @override
  Future<String> getCachedFlowLine() async => '';

  @override
  Future<String> decodeAndVerifyFlowline(String flowLine) async => flowLine;

  @override
  Future<FlowlineSettings> getFlowlineSettings() async =>
      FlowlineSettings(disabledAdmob: [], baseUrls: []);

  @override
  Future<FlowlineSettings?> getSavedFlowlineSettings() async =>
      FlowlineSettings(disabledAdmob: [], baseUrls: []);

  @override
  Future<void> dropAccountMethods() async {}

  @override
  Future<FlowlineImport> importFile(String content) async =>
      FlowlineImport.unreadable;

  @override
  Future<void> removeImported({String? planId}) async {}

  @override
  Future<List<ImportedPlan>> importedPlans(String method) async => const [];

  @override
  Future<void> countedAs(
    String planId,
    int deviceId, {
    List<Map<String, dynamic>> current = const [],
  }) async {}
}

class FakePremiumApiNotifier extends PremiumApiServiceNotifier {
  final String baseUrl;

  FakePremiumApiNotifier(this.baseUrl);

  @override
  Future<PremiumApiService> build() async =>
      PremiumApiService(baseUrl: baseUrl, token: 'test-token');
}
