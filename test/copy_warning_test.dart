import 'dart:convert';

import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/vpn/application/copy_warning.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_secure_storage.dart';

/// Remembers the notices it was asked to show.
class _RecordingUi extends NoVpnUi {
  final shownBlocked = <bool>[];

  @override
  Future<void> showUnofficialCopy(
    BuildContext context, {
    required bool blocked,
  }) async => shownBlocked.add(blocked);
}

void main() {
  late FakeSecureStorage storage;
  late _RecordingUi ui;
  final start = DateTime(2026, 12, 26, 20);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = FakeSecureStorage();
    ui = _RecordingUi();
  });
  tearDown(AppIntegrity.reset);

  Future<void> signedBy(String signer) => AppIntegrity.check(
    official: const {'OURS'},
    signers: () async => [signer],
  );

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(navigatorKey: rootNavigatorKey, home: const SizedBox()),
  );

  /// Connects on each of [days], counted from [start]. A new [CopyWarning]
  /// each time, as after an app start.
  Future<void> connectOn(Iterable<int> days) async {
    for (final n in days) {
      final now = start.add(Duration(days: n));
      await CopyWarning(storage, ui, now: () => now).show();
    }
  }

  testWidgets('warns on the third day, then every three days', (tester) async {
    await signedBy('THEIRS');
    await pumpApp(tester);

    await connectOn([0, 0, 1]);
    expect(ui.shownBlocked, isEmpty);
    await connectOn([2, 2, 3, 4]);
    expect(ui.shownBlocked, [false]);
    await connectOn([5, 6, 7]);
    expect(ui.shownBlocked, [false, false]);
    await connectOn([8]);
    expect(ui.shownBlocked, hasLength(3));
  });

  testWidgets('never warns in our own builds, nor counts their days', (
    tester,
  ) async {
    await signedBy('OURS');
    await pumpApp(tester);
    await connectOn([0, 1, 2, 3, 4, 5]);
    expect(ui.shownBlocked, isEmpty);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  testWidgets('never warns while the signer is unknown', (tester) async {
    await AppIntegrity.check(
      official: const {'OURS'},
      signers: () async => const [],
    );
    await pumpApp(tester);
    await connectOn([0, 1, 2, 3]);
    expect(ui.shownBlocked, isEmpty);
  });

  testWidgets('the flowline can turn it off and on again', (tester) async {
    await signedBy('THEIRS');
    await pumpApp(tester);
    storage.values[apiVersionParametersKey] = jsonEncode({
      copyWarningOffField: true,
    });
    await connectOn([0, 1, 2, 3]);
    expect(ui.shownBlocked, isEmpty);

    storage.values[apiVersionParametersKey] = jsonEncode({
      copyWarningOffField: false,
    });
    await connectOn([4]);
    expect(ui.shownBlocked, [false]);
  });

  testWidgets('a warning nobody could see comes at the next connect', (
    tester,
  ) async {
    await signedBy('THEIRS');
    await connectOn([0, 1, 2]); // No app on screen yet.
    expect(ui.shownBlocked, isEmpty);

    await pumpApp(tester);
    await connectOn([2]);
    expect(ui.shownBlocked, [false]);
  });
}
