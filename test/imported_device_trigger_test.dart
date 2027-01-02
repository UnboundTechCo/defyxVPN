// When the app asks to count this device for an imported config, and what it
// says when the config had to go.
import 'package:defyx_vpn/app/bootstrap/imported_device_trigger.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/imported_device_report.dart';
import 'package:defyx_vpn/features/premium/domain/imported_device_answer.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

class _FakeReport implements ImportedDeviceReport {
  final sent = <String>[];
  List<ImportedDeviceAnswer> answers = const [];

  @override
  Future<List<ImportedDeviceAnswer>> send(String method) async {
    sent.add(method);
    return answers;
  }
}

/// What app.dart does: attaches the trigger in initState.
class _Host extends ConsumerStatefulWidget {
  const _Host();

  @override
  ConsumerState<_Host> createState() => _HostState();
}

class _HostState extends ConsumerState<_Host> {
  @override
  void initState() {
    super.initState();
    ImportedDeviceTrigger.attach(ref);
  }

  @override
  Widget build(BuildContext context) => ToastificationWrapper(
    config: ToastUtil.config,
    child: ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (_, _) => const MaterialApp(home: Scaffold()),
    ),
  );
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late _FakeReport report;
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        languageProvider.overrideWith(() => LanguageNotifier(prefs)),
        importedDeviceReportProvider.overrideWithValue(report = _FakeReport()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _Host()),
    );
  }

  void use(String method) =>
      container.read(groupStateProvider.notifier).setGroupName(method);

  Future<void> connect(WidgetTester tester) async {
    container.read(connectionStateProvider.notifier).setConnected();
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('asks once per connect, and again for another method', (
    tester,
  ) async {
    await pump(tester);
    use('Gold DE');
    await tester.pump();
    expect(report.sent, isEmpty);

    await connect(tester);
    expect(report.sent, ['GOLD DE']);
    use('Gold NL');
    await tester.pump();
    expect(report.sent, ['GOLD DE', 'GOLD NL']);

    container.read(connectionStateProvider.notifier).setDisconnected();
    await tester.pump();
    await connect(tester);
    expect(report.sent, ['GOLD DE', 'GOLD NL', 'GOLD NL']);
    expect(find.byType(Toastification), findsNothing);
  });

  for (final (answer, message) in [
    (const DeviceLimitReached(), l10n.importedConfigsDeviceLimit),
    (const DeviceRemoved(), l10n.importedConfigsDeviceRemoved),
  ]) {
    testWidgets('$answer: says why the config is gone', (tester) async {
      await pump(tester);
      // Of two plans, one still counts the device.
      report.answers = [const DeviceCounted(1), answer, answer];
      use('Gold DE');
      await connect(tester);
      expect(find.text(message), findsOneWidget);
      // The connection in use stays.
      expect(
        container.read(connectionStateProvider).status,
        ConnectionStatus.connected,
      );
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });
  }
}
