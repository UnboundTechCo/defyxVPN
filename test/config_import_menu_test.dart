// Import Config in the sync menu under the connection methods, and the note
// that removes what came with it.
import 'dart:convert';

import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/imported_methods_provider.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_group_footer.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'helpers/app_fonts.dart';
import 'helpers/fake_file_picker.dart';
import 'helpers/fake_flowline_service.dart';

void main() {
  late FakeFilePicker picker;
  late FakeFlowlineService flowline;

  setUpAll(loadAppFonts);
  setUp(() {
    final before = FilePickerPlatform.instance;
    FilePickerPlatform.instance = picker = FakeFilePicker();
    addTearDown(() => FilePickerPlatform.instance = before);
    flowline = FakeFlowlineService();
  });

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    bool hasImports = false,
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
          flowlineServiceProvider.overrideWithValue(flowline),
          hasImportedMethodsProvider.overrideWithValue(hasImports),
        ],
        child: ToastificationWrapper(
          config: ToastUtil.config,
          child: ScreenUtilInit(
            designSize: const Size(393, 852),
            builder: (context, child) => MaterialApp(
              theme: AppTheme.lightTheme,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: SettingsGroupFooter(onReset: () {})),
            ),
          ),
        ),
      ),
    );
    return lookupAppLocalizations(locale);
  }

  Future<void> openMenu(WidgetTester tester, AppLocalizations l10n) async {
    await tester.tap(find.text(l10n.synchronization.toUpperCase()));
    await tester.pumpAndSettle();
  }

  /// A toast comes up a few frames after it is asked for.
  Future<void> toastComesUp(WidgetTester tester) async {
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> import(WidgetTester tester, AppLocalizations l10n) async {
    await openMenu(tester, l10n);
    await tester.tap(find.text(l10n.importConfig));
    await toastComesUp(tester);
  }

  /// Lets the toast's own timer run out.
  Future<void> closeToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('says how the import went ($locale)', (tester) async {
      final l10n = await pump(tester, locale: locale);
      picker.file = FakePickedFile(utf8.encode('sealed'));
      for (final (outcome, message) in [
        (FlowlineImport.configs, l10n.configImportDone),
        (FlowlineImport.noConfigs, l10n.configImportEmpty),
        (FlowlineImport.unreadable, l10n.configImportFailed),
      ]) {
        flowline.importOutcome = outcome;
        await import(tester, l10n);
        expect(find.text(message), findsOneWidget);
        await closeToast(tester);
      }

      expect(picker.askedFor, everyElement(['dfx']));
      expect(flowline.imported, ['sealed', 'sealed', 'sealed']);
      // New methods from the server after each file that opened.
      expect(flowline.saves, hasLength(2));
      expect(flowline.saves.toSet().single.forceUpdate, isTrue);
    });
  }

  testWidgets('picking nothing says nothing', (tester) async {
    final l10n = await pump(tester);
    await import(tester, l10n);
    expect(picker.askedFor, hasLength(1));
    expect(flowline.imported, isEmpty);
    expect(find.text(l10n.configImportFailed), findsNothing);
  });

  testWidgets('a picture or a film never reaches the core', (tester) async {
    final l10n = await pump(tester);
    for (final file in [
      FakePickedFile([0x89, 0x50, 0xff, 0xfe]),
      FakePickedFile(utf8.encode('film'), size: 2 << 30),
    ]) {
      picker.file = file;
      await import(tester, l10n);
      expect(find.text(l10n.configImportFailed), findsOneWidget);
      await closeToast(tester);
    }
    expect(flowline.imported, isEmpty);
    expect(flowline.saves, isEmpty);
  });

  testWidgets('a TV, without an app to pick files, has no import', (
    tester,
  ) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    final l10n = await pump(tester);
    await openMenu(tester, l10n);
    expect(find.text(l10n.updateMethods), findsOneWidget);
    expect(find.text(l10n.importConfig), findsNothing);
  });

  testWidgets('imported configs are removed once the user confirms', (
    tester,
  ) async {
    final l10n = await pump(tester, hasImports: true);
    await tester.tap(find.text(l10n.importedConfigsRemove));
    await toastComesUp(tester);
    expect(find.text(l10n.importedConfigsRemoveQuestion), findsOneWidget);
    expect(flowline.removedImports, 0);

    await tester.tap(find.text(l10n.confirm.toUpperCase()));
    await tester.pumpAndSettle();
    expect(flowline.removedImports, 1);
    expect(flowline.saves.single.forceUpdate, isTrue);
  });

  testWidgets('no note while nothing is imported', (tester) async {
    final l10n = await pump(tester);
    expect(find.text(l10n.importedConfigsNotice), findsNothing);
  });
}
