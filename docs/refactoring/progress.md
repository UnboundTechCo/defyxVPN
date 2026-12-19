# Refactoring progress

What each phase of [`REFACTORING_PLAN.md`](REFACTORING_PLAN.md) changed, and where it departs from the plan. The numbers are compared with [`baseline.md`](baseline.md).

## Phase 1: folder moves

197 files moved to the feature-first layout with `tool/refactor/migrate_imports.dart` (reads [`move_map.tsv`](move_map.tsv)); every import is a `package:` import. Workflows, scripts, native comments and docs point at the new paths.

Correction made in Phase 2: the move had also rewritten the imports of the generated `lib/l10n/app_localizations*.dart`. `flutter gen-l10n` writes them back on every build, so they are committed as generated again and the tool skips them.

## Phase 2: dependency direction

`tool/check_layers.dart` checks the rules of plan §3.1 and runs in CI. It found 65 violations; there are none now.

| Problem | Fix |
|---|---|
| Features imported `app/router` for route names | `core/navigation/app_routes.dart` holds `DefyxVPNRoutes`, `rootNavigatorKey` and `currentRouteProvider`; `app/` overrides the provider with the router's location |
| `vpn.dart` → router, Private DNS dialog | `VpnUiPort` (vpn/application), implemented by `AppVpnUi` in `app/ports`. The notice itself is `PrivateDnsNotice` |
| core → features: `CrashContext`, `UsageCount.attach`, `AppIntegrity`, `AppApiResponse`, `open_link` | `CrashContext` and `UsageCountTrigger` in `app/bootstrap`; `AppIntegrity.check` gets the certificate lookup from `main.dart`; `AppApiResponse` next to `Hint` in home/data; `open_link` and the web view in `shared/web_view` |
| vpn/data held app wiring: quick-settings tile, desktop tray handler | `app/shell/vpn_tile.dart`, `app/shell/desktop/`; the providers features read stay in vpn/application |
| `MainScreenBackground` (shared) used `ConnectionStatus` | It takes a `BackgroundTone`; `ConnectionStatus.backgroundTone` maps onto it |
| `DefyxNavBar.coveredHeight` used by Home and Settings | `shared/layout/nav_bar_metrics.dart` |
| Six features called `VpnBridge`/`NetworkStatus` in vpn/data | One narrow port per need in `vpn/domain/vpn_ports.dart`, handed out by `VpnPorts` (vpn/application) over `VpnBridgePorts` |
| `FlowlineService` in data/ read application providers | Moved to connection_methods/application; its interface and `FlowlineSettings` to domain/ |
| Connection-method UI spread over three folders in an import cycle | All under `settings/presentation/widgets/{connection_methods,marketplace}`; `QuickMenuItem` to `shared/widgets` |
| Home built the ad box, update dialog and logs overlay; Settings opened the logs | `HomeUiPort`, `SettingsUiPort`, implemented by `AppFeatureUi` in `app/ports` |
| Layer slips inside features | `SettingsText` to application, `plans_price` to data, `speed_measurement_config` to domain, `register` to application, `SubscriptionUsageResponse` to premium/domain |

Constructor injection (step 3) was done for `NetworkStatus`, `BandwidthMeasurementService` and `SecretTapHandler`, with new tests. The allowlisted services (`VPN`, the ad strategies, `SpeedTestNotifier`, `BalancePurchaseService`, `AlertService`) get it in their Phase 5 splits, because the allowlist doesn't let them grow.

Departures from the plan:

- `open_link` is in `shared/web_view`, not `core/utils`: it opens the in-app web view, a widget.
- The main-screen golden test adds `appFeatureUiOverrides` to its `ProviderScope`, as `main.dart` does. Its images did not change.
- Two allowlist entries (`vpn.dart`, `settings_provider.dart`) were lowered after small extractions made to keep them from growing; `defyx_navbar.dart` left the allowlist.

Gates at the end of Phase 2: 63 analyzer issues (baseline 63), 384 tests passing, file-length check passing (65 entries), no layer violations, `flutter build bundle` compiles.

## Phase 3: pure leaf splits

Every Phase 3 file is now under 200 lines and off the allowlist (65 → 41 entries). Each split kept the public API its callers use, so the characterization tests were not edited; tests only gained imports where a type moved.

| File | Now |
|---|---|
| `connection_state_widgets`, `header_section` | One file per widget |
| `app_router` | `page_transitions`, `shell_back_handler`, `safe_back_button_dispatcher` |
| `go_crash` | `core_crash_log`, `tunnel_crash_log`, `crash_file`; `GoCrash` and `GoTrace` stay |
| `usage_count` | `usage_count_state`, `due_count` |
| `desktop_analytics` | `DesktopAnalyticsPayload`, `MeasurementTransport` |
| `alert_service` | `alert_sub`, `vibration_service`, `audio_service` |
| `speed_test_metric_item` | compact and horizontal items, `MetricStatusColors` (shared colour logic) |
| `internal_ad_view` | `ad_click_cue` |
| `tv_focusable` | `tv_focus_ring`, `FocusRingOverlay`, `SelectPressTracker` |
| `http_client` | `DioErrorMapper`, `http_interceptors`, `network_exceptions`, `connectivity_check` |
| `speed_test_client` | `transfer_sample`, `speed_test_exceptions`, `ServerTimeParser`, `UploadPayload`, `rateLimitRetryDelay`, `openSpeedTestDio` |
| `button` (`AppButton`) | `app_button_enums`, `AppButtonPalette`, `AppButtonMetrics` |
| `app_icons` | `AppIconPaths`, `app_icons`, `BrandIcons`; `quick_menu_dialog` into social row, footer and divider |
| `app_theme` | Facade over light, dark, text and TV-focus themes |
| `popular_app` | Model and rules; the catalogue in one file per category |
| `update_dialog` | `UpdateType`, `updateStoreUrl` (domain), feature item and alternative widgets |
| `method_sections` | `method_section_models`, `MethodLayout`, `reorderMethodBlocks`, `groupPlansByName`, `rewardsBySoonestEnd`; `method_sections.dart` re-exports models and layout |
| `settings_factory` | `SettingsConfig`, `FlowlineItemFactory`, `SettingsItemFactory`, `SettingsGroupFactory`; `SettingsFactory` stays as a thin facade |
| `flowline_service` | `FlowlineSaver`, `readSavedFlowlineSettings`, `withoutAccountMethods` (account_methods_filter) |

New unit tests cover the extracted helpers: `dio_error_mapper`, `server_time_parser`, upload payload and retry delay, `desktop_analytics_payload`, `metric_status_colors`, `select_press_tracker`, `app_button_palette`, `update_store_url`, the popular-apps order, `method_layout_helpers` (block reorder, plan grouping, rewards ordering), `settings_factories` and `flowline_saver`.

Departures from the plan:

- Some moved types are re-exported from their old file (`tv_focusable` → `tv_focus_ring`, `http_client` → `network_exceptions`, `app_button` → `app_button_enums`, `method_sections` → models and layout, `settings_factory` → `settings_config`). Callers on the allowlist could not take an extra import line. Phase 6 can replace them with direct imports once those callers are split.
- `MethodLayout`, `SettingsFactory`, `DesktopAnalytics` and the speed-test client keep delegate methods for what moved out, so the 1106-line `method_sections_test` and the other characterization tests run unchanged.

Gates at the end of Phase 3: 63 analyzer issues (baseline 63), 425 tests passing, file-length check passing (41 entries), no layer violations.

## Phase 4: widget splits

Every hand-written widget file is now under 200 lines (41 → 19 allowlist entries; the 19 left are Phase 5 services and Phase 6 test files). The goldens did not change at any step, and no characterization test was edited.

| File | Now |
|---|---|
| `settings_group_widget` | `SettingsGroupDpad` (focus and move state, a `ChangeNotifier`), caption helpers, method location, reorderable block list, method rows and sections, footer |
| `settings_screen` | Header, cards slider, `HorizontalVisibility`, groups list, diagnostics row |
| `settings_item_widget` | Title, drag handle and left icon, trailing; `method_title` and `dpad_move_keys` re-exported |
| `connection_button` | `ConnectionTimeStore` (same storage keys), `ConnectionTimer` and `formatElapsed`, pulse rings, shield button, content and painters |
| `main_screen` | `MainScreenStartup`, `MainScreenLayout`, ad box, `adBoxGeometry`, dino game box |
| `privacy_notice_dialog` | Style, `PrivacyNoticeRecord` (same version and key), parts, body, footer |
| `method_section_widgets` | One file per header widget; the old file is a barrel |
| `diagnostics_experiments_dialog` | Language row and menu option, switch and logs rows |
| `marketplace_info_sheet` | `formatVolume` and usage view, jump card |
| `logs_widget` | `LogsNotifier` moved to `logs/application/log_viewer_notifier.dart`; popup header, content, list, colours, screen and shake detector; the old file is a barrel |
| `tips_slider` | Size measuring, tip content, header and dots |
| `ads_widget` | AdMob and in-house frames; `AppReturnTracker` and `CountdownLabel` re-exported |
| `custom_webview_screen` | `webViewNavigation` policy, private controller, chrome |
| `splash_screen`, `speed_test_progress`, `sync_menu_dropdown`, `speed_test_screen` | One part each moved out |
| `premium_login`, `premium_logged_in`, `premium_wallet_topup_form` | Validators, sign-up row, account line, delete confirmation, top-up dialog and amount picker (same product ids) |
| `dino_game` | `DinoSprites`, component builders, `DinoJump`, `DinoTrack`, `DinoRules` |
| `app` | `AppAdFlow` (app-wide ad listeners), `app_frame` (design size, D-pad policy, route builder) |

New unit tests cover the extracted logic: settings captions and item helpers, `HorizontalVisibility`, the connection timer, `adBoxGeometry`, privacy-notice parts, language labels, `formatVolume`, log line colours, tips card height, the web-view navigation policy, progress-arc targets, login validators, dino rules and jump, and the app design size.

Departures from the plan:

- More re-export barrels: `method_section_widgets`, `logs_widget`, `settings_item_widget` (title, move keys), `ads_widget` (return tracker, countdown) and `custom_webview_screen` (`show webViewAllows, webViewDefaultHosts`). They keep imports in unsplit callers and tests unchanged. Phase 6 reconsiders them.
- The log viewer's notifier moved to `log_viewer_notifier.dart`, because the name `logs_provider.dart` was already taken by the logger status provider.
- State that used to live in widget `State` classes became `ChangeNotifier` controllers (`SettingsGroupDpad`, `ConnectionTimer`) that the `State` listens to, so the logic can be tested without pumping widgets.
- `DinoGame` dropped its public `spawnObstacle`/`spawnClouds` methods and the sprite fields, which nothing outside the game used. Its constructor and Flame lifecycle are unchanged.

Gates at the end of Phase 4: 63 analyzer issues (baseline 63), 489 tests passing, file-length check passing (19 entries), no layer violations.

## Phase 5: service and god-class splits

Every hand-written file in `lib/` is now under 200 lines, and the allowlist is down from 19 entries to 6, all of them test files left for Phase 6. The splits ran in the plan's order with `vpn.dart` last, one commit each. No characterization test was edited.

| File | Now |
|---|---|
| `settings_provider` | `SettingsNotifier` in its own file. `SettingsStore` keeps the same keys. Flowline merge, connection-method group helpers, group edits, static groups and the localizer are separate files. |
| `ad_readiness_coordinator` | `ad_consent_rules` (pure), `AdReadinessStore` (same keys, legacy keys included), `AdConsentPlatform`, `AdConsentFlow` with an `AdFlowSteps` interface, `AdTrackingPrompt` |
| `ad_personalization_provider` | State (re-exported) and `AdPersonalizationStore` |
| `ad_director_provider` | `AdEnvironment` and its notifier, `selectAdSlot` and return-ad rules (pure), `AdConnectionListener`, `AdStrategyManager` |
| `ads_notifier` | `AdsState` (re-exported), countdown rules (pure), `AdCountdownStore` (same key), `AdCountdownController` |
| `internal_ad_strategy` | URL check, click opener, `InternalAdLoader`, connection policy |
| `google_ad_strategy` | `AdHelper` (re-exported), `AdMobSlots`, retry policy, request, preflight, listener, loader, display, preloader |
| `balance_purchase_service` | Diagnostics, messages and stream update, verification, `PurchaseStreamHandler` |
| `premium_api_service` | `premiumApiError` |
| `speed_test_provider` | State (re-exported), `SpeedTestRun`, `SpeedTestMeasurements` |
| `desktop_tunnel` | `TunnelChannel` (loopback link and hello), `TunnelRequests`, `TunnelOutputLog` and `goPanicStart`, process watching, session file |
| `vpn_bridge` | One mixin per group of calls (engine, tunnel, flowline and login, device) over the same channel. `VpnBridge` stays the singleton. |
| `vpn` | `VPN` facade with the same public API. Shared state and services in `VpnContext`. Split into `VpnConnectionFlow`, `VpnTunnelManager`, `DesktopTunnelCoordinator`, `VpnStopFlow`, `VpnEventHandler` (with `TokenExpiryDebounce`) and `VpnTelemetry` (with `coreFirebaseEvent`). |

New unit tests cover:
- the settings store and group helpers
- consent rules and the consent flow
- the personalization store
- the ad slot selector and the countdown controller
- the internal-ad and AdMob parts
- the purchase parts and premium API errors
- the speed-test run
- the tunnel channel, requests and output log
- the bridge's method names and fallbacks
- the VPN's pure parts

Departures from the plan:

- **Re-exports.** Provider files re-export the types that moved out of them: settings, ads state, personalization state, ad environment, `AdHelper` and speed-test state. Importers didn't have to change. Phase 6 reconsiders these re-exports along with the barrels.
- **Coordinator interface.** `AdReadinessCoordinator` implements `AdFlowSteps` itself instead of passing an adapter. An adapter would have had to read the notifier's protected `state`.
- **File names that differ from the plan:**

  | Plan | Now | Why |
  |---|---|---|
  | `vpn_bridge_diagnostics`, `vpn_bridge_desktop` | engine, tunnel, flowline and device mixins | Grouped by what the calls do |
  | `tunnel_spawner` | Spawning stays in `DesktopTunnel` | The process watching moved out instead |
  | `mobile_tunnel_manager` | `VpnTunnelManager` | It serves every platform |

  `VpnStopFlow` was added so the facade fits under 200 lines.
- **Quirks kept on purpose:**
  - `premiumApiError` turns a 500 into the generic message.
  - A 403 with no body throws `NoSuchMethodError`.
  - `VPN.dispose` cancels subscriptions that are never assigned.
  - The unused `resetAll` and `resetInitializationState` on the coordinator are still there.
  - `adPersonalizationProvider` is still unused in `lib/`.

  Tests pin the first two. All five are follow-ups.
- **Analyzer baseline 63 → 60.** Three issues went away with the code that moved out of `settings_provider` and `ads_notifier`.

Gates at the end of Phase 5:

| Gate | Result |
|---|---|
| Analyzer issues | 60 (baseline 60) |
| Tests | 573 passing |
| File-length check | Passing (6 entries) |
| Layer check | No violations |

## Phase 6: finish

- **Allowlist emptied.** Each of the six remaining long test files was split by subject. Their shared fakes, fixtures and pump helpers moved to `test/helpers/`. Test bodies and names are unchanged, and each split file group runs the same number of tests as the file it replaced:

  | Original file | Tests |
  |---|---|
  | `method_sections_test` | 35 |
  | `dpad_navigation_test` | 11 |
  | `ad_connect_flow_test` | 28 |
  | `marketplace_info_api_test` | 16 |
  | `marketplace_info_sheet_test` | 5 |
  | `ad_flow_test` | 12 |

  Where the tests used private names (`_item`, `_container`, `_FakePremiumServer`…), the new files alias the shared helpers to those names, so the bodies didn't change.
- **Formatting.** `dart format` was applied to `lib`, `test` and `tool` (38 files, formatting only). The CI format step is now blocking. One `if` in `tool/check_layers.dart` got braces after the formatter wrapped it onto two lines.
- **Docs.** The README has a new "Technical Architecture" section, and `docs/ARCHITECTURE.md` describes the layout, rules, flows, tests and local checks.
- **Regression report:** `regression_report.md`.

Departure from the plan: the re-export barrels noted in Phases 4 and 5 stay. Removing them is a mechanical follow-up that only touches imports, and the report lists it with the plan's feature-barrel follow-up.

Gates at the end of Phase 6:

| Gate | Result |
|---|---|
| Analyzer issues | 60 (baseline 60) |
| Tests | 573 passing |
| File-length check | Passing, allowlist empty |
| Layer check | No violations |
| `dart format` | Clean |

## After Phase 6: follow-ups and builds

- **Follow-ups fixed**, one commit each:
  - premium API errors for 500 and 403
  - injectable `VpnContext` services
  - `VPN.dispose`
  - unused ad-personalization and reset code removed
  - every re-export barrel removed, which resolves the Phase 6 departure above

  The regression report lists them, with the three that change behaviour on purpose.
- **Analyzer at zero.** The 60 remaining issues are fixed and `tool/analyzer_baseline.txt` is 0.
- **Characterization exceptions.** `ad_personalization_test.dart` was deleted with the unused provider it pinned. `vpn_events_test.dart` follows the `LoggerStatus.switchingMethod` rename. No assertion changed.
- **Builds.** Android, iOS and macOS build in debug. Some needed local setup: the pinned DXcore cores, CocoaPods 1.17.0, and signing turned off for macOS. The unsigned macOS app launches to the main screen. Details are in `regression_report.md`.

Gates at `c39fd94`:

| Gate | Result |
|---|---|
| Analyzer issues | 0 (baseline 0) |
| Tests | 571 passing |
| File-length check | Passing: 542 files, allowlist empty |
| Layer check | No violations |
| `dart format` | Clean |

## Merge of dev

- **Base.** The pull request now targets `dev`, merged in once at `a83f737`. Dev's features moved into the feature-first layout under the 200-line and layer rules. `regression_report.md` ("Merge of dev") lists what moved where.
- **CI fixes after the merge.** Two tests depended on the host platform and failed on the Linux runner (`58c506f`, `892aa5a`). The DXcore lock moved to r6.6.4, which dev's login change needs on Android (`cb4921d`).
- **Required check.** The `test` job is required on pull requests to `dev`, `release` and `main`, through the `contribution-control` ruleset.

Gates at `cb4921d`:

| Gate | Result |
|---|---|
| Analyzer issues | 0 (baseline 0) |
| Tests | 658 passing |
| File-length check | Passing: 583 files, allowlist empty |
| Layer check | No violations |
| `dart format` | Clean |
| CI builds | Android, iOS, macOS, Windows, Windows Store and Linux |
