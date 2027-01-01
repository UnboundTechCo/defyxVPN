import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_secure_storage.dart';

Map<String, dynamic> flowlineMethod(
  String label, [
  Map<String, dynamic> extra = const {},
]) => {'label': label, 'core': 'xray', 'enabled': true, 'steps': [], ...extra};

final builtInMethod = flowlineMethod('Built-in');
final premiumMethod = flowlineMethod('Gold DE', {
  'kind': 'premium',
  'isPremium': true,
  'planId': '1',
});
final marketMethod = flowlineMethod('Market NL', {
  'kind': 'market',
  'isMarket': true,
  'planId': '2',
});

String flowlinePayload(List<Map<String, dynamic>> methods) =>
    jsonEncode({'flowLine': methods});

/// The real flowline service over an in-memory storage and a stand-in core,
/// which opens every "file" but [brokenFile] and, as the real one does, keeps
/// the last flowline it got in its cache.
class FlowlineRig {
  FlowlineRig._();

  static const brokenFile = 'broken';
  static const _core = MethodChannel('com.defyx.vpn');

  final storage = FakeSecureStorage();
  late final ProviderContainer container;
  String cached = '';

  /// What the server sends; nothing while it is empty, as offline.
  String server = '';

  /// Runs while the server is asked, before it answers.
  Future<void> Function()? whileFetching;

  static Future<FlowlineRig> start({
    bool signedIn = false,
    List<Map<String, dynamic>>? saved,
    List<Override> overrides = const [],
  }) async {
    final rig = FlowlineRig._();
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(envString: 'UPDATE_FLOWLINE_PERIOD=60');
    if (signedIn) rig.signIn();
    rig.storage.values[flowLineKey] = jsonEncode(
      saved ?? [premiumMethod, marketMethod, builtInMethod],
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_core, rig._answer);
    addTearDown(() => messenger.setMockMethodCallHandler(_core, null));

    rig.container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(rig.storage),
        ...overrides,
      ],
    );
    addTearDown(rig.container.dispose);
    await rig.container.read(authProvider.future);
    return rig;
  }

  Future<Object?> _answer(MethodCall call) async {
    switch (call.method) {
      case 'getCachedFlowLine':
        return cached;
      case 'getFlowLine':
        final answer = server;
        await whileFetching?.call();
        if (answer.isNotEmpty) cached = answer;
        return answer;
      case 'decodeAndVerifyFlowline':
        final text = (call.arguments as Map)['flowLine'] as String;
        if (text == brokenFile) return '';
        return cached = text;
    }
    return null;
  }

  IFlowlineService get service => container.read(flowlineServiceProvider);

  void signIn() => storage.values[premiumTokenKey] = 'token';

  Future<void> signOut() => container.read(authProvider.notifier).logout();

  Future<void> fetch(List<Map<String, dynamic>> methods) {
    server = flowlinePayload(methods);
    return service.saveFlowline(offlineMode: false, forceUpdate: true);
  }

  /// Starts the app again, offline.
  Future<void> restart() => service.saveFlowline(offlineMode: true);

  List<String> get savedLabels => [
    for (final method in jsonDecode(storage.values[flowLineKey]!) as List)
      (method as Map)['label'] as String,
  ];
}
