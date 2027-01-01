import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/app/desktop/desktop_fit.dart';
import 'package:defyx_vpn/app/bootstrap/app_ad_flow.dart';
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/app/shell/desktop/desktop_platform_handler.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/insights/application/data_use_recorder.dart';
import 'package:defyx_vpn/features/insights/application/usage_recorder.dart';
import 'package:defyx_vpn/features/vpn/application/vpn.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/desktop_network_watch.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/platform/alert_service.dart';
import 'package:defyx_vpn/app/bootstrap/channel_invite_trigger.dart';
import 'package:defyx_vpn/app/bootstrap/crash_context.dart';
import 'package:defyx_vpn/app/bootstrap/imported_device_trigger.dart';
import 'package:defyx_vpn/app/bootstrap/usage_count_trigger.dart';
import 'package:defyx_vpn/app/shell/vpn_notice_texts.dart';
import 'package:defyx_vpn/app/shell/vpn_tile.dart';
import 'package:defyx_vpn/app/router/toasts_follow_page.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:toastification/toastification.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  bool _hasCheckedInitialization = false;
  late final AppAdFlow _adFlow = AppAdFlow(ref);

  // Started once, at the first build. It used to be started in build, so it
  // ran again whenever App rebuilt: App depends on MediaQuery, so on every
  // window resize, DPI change and minimize/restore on desktop. Each run made
  // another audio player (a Media Foundation engine on Windows) that was
  // never disposed, and more battery listeners.
  late final Future<void> _initialization = _initializeApp();

  bool get _isMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  void initState() {
    super.initState();
    // Native tray actions call back into Flutter over the VPN method channel.
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      DesktopPlatformHandler.initialize();
      unawaited(DesktopNetworkWatch.start());
    }
    // Keeps crash reports' custom keys and log lines current.
    CrashContext.attach(ref);
    // The anonymous once-a-day user count, on connect.
    UsageCountTrigger.attach(ref);
    // A device with an imported config counts among its owner's devices.
    ImportedDeviceTrigger.attach(ref);
    // The one invitation to our Telegram channel, after the first connect.
    ChannelInviteTrigger.attach(ref);
    // Each connection, kept on the device for the Insights screen.
    UsageRecorder.attach(ref);
    DataUseRecorder.attach(ref);
    // Android's Quick Settings tile and the iOS and macOS Control Center
    // control: who is premium, and what they asked for.
    VpnTile.attach(ref);
    // What Android's notification says, in the app's language.
    VpnNoticeTexts.attach(ref);
    // A toast goes with the page it came on.
    ToastsFollowPage.attach(ref);
  }

  @override
  Widget build(BuildContext context) {
    _adFlow.listen();

    // Keep the vibration alert backend in sync with the Haptic Feedback setting
    ref.listen(hapticsProvider, (previous, next) {
      if (_isMobilePlatform) {
        AlertService().setActionEnabled(next);
      }
    });

    return FutureBuilder<void>(
      future: _initialization,
      builder: (context, snapshot) {
        // Check ONCE if we need to initialize ads after app startup (e.g., after migration)
        if (snapshot.connectionState == ConnectionState.done &&
            !_hasCheckedInitialization) {
          _hasCheckedInitialization = true;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            _adFlow.maybeStart();
          });
        }
        return _buildApp(context);
      },
    );
  }

  Future<void> _initializeApp() async {
    final container = ProviderScope.containerOf(context, listen: false);
    // Initialize cache directory for VPN core
    try {
      final String vpnCacheDir = await VpnBridge().getSharedDirectory();
      await VpnBridge().setCacheDir(vpnCacheDir);
      AppLog.debug('VPN cache directory set to: $vpnCacheDir');
    } catch (e) {
      AppLog.error('Failed to set cache directory: $e');
    }

    await VPN(container).getVPNStatus();
    await AlertService().init();
    if (_isMobilePlatform) {
      AlertService().setActionEnabled(ref.read(hapticsProvider));
    }
    await AnimationService().init();
  }

  Widget _buildApp(BuildContext context) {
    final routerConfig = ref.watch(routerConfigProvider);
    final languageState = ref.watch(languageProvider);
    final media = MediaQuery.of(context);
    final pixelRatio = media.devicePixelRatio;

    AppTheme.updateFontFamilyForLocale(languageState.language.locale);

    return ToastificationWrapper(
      // Toasts show over the whole window: as wide as the app's column.
      config: DesktopFit.applies
          ? ToastUtil.config.copyWith(
              itemWidth: DesktopFit.columnWidth(
                media.size,
                pixelRatio: pixelRatio,
              ),
            )
          : ToastUtil.config,
      child: ScreenUtilInit(
        designSize: appDesignSize(media.size, pixelRatio: pixelRatio),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, __) {
          return MaterialApp.router(
            title: 'Defyx',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            routerConfig: routerConfig,
            builder: appFrameBuilder,
            debugShowCheckedModeBanner: false,
            locale: languageState.language.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('fa'),
              Locale('ru'),
              Locale('zh'),
            ],
          );
        },
      ),
    );
  }
}
