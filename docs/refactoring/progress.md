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
