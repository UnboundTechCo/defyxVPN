# DefyxVPN refactoring plan

Branch: `refactor/structure-and-solid` (from `main` @ `1c0f6af`)
Status: **done**. [`progress.md`](progress.md) says what each phase changed and what is still open, [`regression_report.md`](regression_report.md) how it was tested. The plan below is kept as it was written.

---

## 1. Goals and ground rules

1. **No behaviour change.** This is a refactor, not a rewrite. Platform-channel names, storage keys, analytics event names, route paths and public widget keys stay byte-for-byte the same.
2. **Feature-first folder structure.** You can tell from the path what a file is for and which layer it belongs to.
3. **SOLID and clean code**, applied where it makes the code easier to change. The rules in §4 are concrete enough to check in review.
4. **Hard limit: 200 lines per Dart file** (generated code is exempt, see §4.3). CI enforces it.
5. **Tests for every piece of logic we touch.** Characterization tests come *before* each risky extraction, so the refactor is checked against the old behaviour.
6. **Small, reviewable steps.** One commit per file or concern, with the phases as PR boundaries. Each commit compiles and passes the tests on its own, so `git bisect` stays useful.

Out of scope, because each one changes behaviour or needs its own review: migrating `StateNotifier` to `Notifier`, replacing `debugPrint` with a logger, changing the state-management approach, UI or UX changes, dependency upgrades. Ideas for these go in §10.

---

## 2. Where the code is today

| Metric | Value |
|---|---|
| Dart files in `lib/` | 221 (≈ 39.6k lines, ≈ 32k excluding generated) |
| Files over 200 lines | 66 total, **57 hand-written** |
| Largest hand-written files | `settings_group_widget.dart` 781, `google_ad_strategy.dart` 775, `vpn.dart` 756, `popular_app.dart` 618, `connection_button.dart` 590, `settings_provider.dart` 573 |
| Tests | 29 files, 252 test cases, ≈ 5.8k lines |
| CI running tests or `flutter analyze` | **none**: workflows only build and publish (see `docs/PIPELINES.md`) |
| Singletons (`static final _instance`) | 9 (`VPN`, `VpnBridge`, `NetworkStatus`, `Log`, `AlertService`, `AnimationService`, `FirebaseAnalyticsService`, `CrashReportingService`, `DesktopErrorLogger`) |
| `debugPrint` calls | 322 |

### 2.1 Structural problems

- **Four overlapping "shared" roots.** `common/`, `core/`, `shared/` and `modules/core/` all hold cross-cutting code with no clear rule for what goes where. `modules/core` (the VPN engine) sits next to `lib/core`, which is confusing.
- **Wrong nesting.** `core/data/local/remote/api/` puts "remote" under "local".
- **Business logic in `presentation/`.** Ad loading strategies, `AdsNotifier`, `UmpService` and `LogsNotifier` live under `modules/main/presentation/widgets/`.
- **One feature spread across many places.** Ads are in `app/`, `modules/main/presentation/widgets/ads/`, `shared/providers/` (2 files), `shared/models/` and `shared/services/`. Premium is in `core/premium`, `core/purchase`, `modules/premium` and `modules/settings/providers/auth_provider.dart`. Split tunnel lives inside settings.
- **Dependencies point the wrong way** (lower layers importing higher ones):
  - `core/*` → `modules/settings` (4 imports), `core` → `modules/core`
  - `shared/*` → `modules/settings` (4), `shared` → `app` (4), `shared` → `modules/speed_test`
  - `modules/core/vpn.dart` → `app/router/app_router.dart` and `modules/main/presentation/widgets/private_dns_dialog.dart`: the engine imports UI
  - `modules/core` → `modules/main` (3), `modules/speed_test` → `modules/main`
- **Typos in names:** `support_screeen.dart`, `_onFailerConnect`, `.env.exmaple`.

### 2.2 SOLID and clean-code hotspots

| Principle | Where | Problem |
|---|---|---|
| SRP | `VPN` (725-line class) | Event-channel parsing, connect/disconnect flow, mobile and desktop tunnel lifecycle, private-DNS notice, ping, analytics, crash forwarding and navigation, all in one class |
| SRP | `GoogleAdStrategy` (723) | Ad unit IDs, loading (`_loadAdInstance` alone is 287 lines), rotation timers, retry/backoff, held-ad handling, widget building |
| SRP | `SettingsNotifier` (531) | Persistence, Flowline merge, static group building, reordering, localization |
| SRP | `_SettingsGroupWidgetState` (725), `_ConnectionButtonState` (443), `_MainScreenState` (418), `_SettingsScreenState` (496) | Widget states that also hold timers, persistence, geometry maths and many `_buildX` methods |
| SRP | `AdReadinessCoordinator` (409), `BalancePurchaseService` (386), `DesktopTunnel` (340) | Persistence, platform permission, IPC/flow and diagnostics mixed together |
| OCP | `StateSpecificWidget`, `_getConnectionStateInfo`, `_getLoggerStatusInfo`, `SettingsFactory` | `switch` chains that must be edited for every new status or method; replace with lookup tables or registries |
| DIP | `VPN`, `AlertService`, `NetworkStatus`… | Concrete singletons created inline (`final analyticsService = FirebaseAnalyticsService()`), which can't be swapped in tests. Engine depends on router and dialogs |
| ISP | `HttpClientInterface` (70 lines) | Callers need 1–2 verbs but depend on all of them |
| DRY | `MetricItemCompact` / `MetricItemHorizontal` | `_getColorByStatus` and `_getHighlightColorByStatus` duplicated verbatim |
| Long methods | `QuickMenuDialog.build` 203, `LogPopupContent.build` 231, `TipsSlider.build` 168, `MethodPlanHeader.build` 164, `CustomUpdateDialog.showUpdateDialog` 159, `SyncMenuDropdown.build` 149, `MainScreen.build` 140 | Hard to read and impossible to test in parts |

What's already good and should be kept: the strategy pattern for ads (`AdLoadingStrategy`), the speed-test feature (already split into `application/services`, `data`, `presentation`), the interfaces for secure storage, HTTP and Flowline, and the existing test suite.

---

## 3. Target folder structure

Same idea in every feature: **`domain/`** (pure models and rules, no Flutter), **`data/`** (platform channels, HTTP, storage, SDKs), **`application/`** (Riverpod providers, notifiers, controllers, use cases), **`presentation/`** (`screens/`, `widgets/`, `dialogs/`). Only the layers a feature needs exist.

```
lib/
├── main.dart                       # entrypoint only; init steps move to app/bootstrap
├── firebase_options.dart           # generated (flutterfire)
├── l10n/                           # generated localizations (l10n.yaml unchanged)
├── app/                            # composition root: wires features together
│   ├── app.dart
│   ├── bootstrap/                  # app_initializer, error zones, container setup
│   ├── router/                     # app_router, routes, page_transitions, back handling
│   └── shell/navbar/               # bottom navbar, quick menu, share, web view
├── core/                           # feature-agnostic infrastructure; imports nothing from features/
│   ├── config/                     # global_vars (env + build type)
│   ├── l10n/                       # language_provider, localization extension
│   ├── logging/                    # Log ring buffer
│   ├── network/                    # http_client, interceptors, error mapper, exceptions, models/
│   ├── platform/                   # alert (vibration/audio), animation, haptics
│   ├── security/                   # app_integrity
│   ├── storage/secure_storage/
│   ├── telemetry/{analytics,crash,consent}/
│   ├── theme/                      # colors, text styles, icons, light/dark theme
│   ├── tv/                         # D-pad traversal, TV detection, keyboard helper
│   └── utils/                      # small pure helpers (format, truncate, circuit breaker, open_link)
├── shared/                         # reusable UI with no feature knowledge
│   ├── layout/                     # main_screen_background
│   └── widgets/                    # buttons/, dialog, text field, switch, toast, shimmer, tv_focusable…
└── features/
    ├── vpn/                        # connection engine (was modules/core)
    │   ├── domain/                 # ConnectionStatus, ConnectionState
    │   ├── data/                   # vpn_bridge, network_status, app_traffic, vpn_tile, desktop/{tunnel/}
    │   ├── application/            # Vpn facade + collaborators, connection_state_provider
    │   └── presentation/           # private_dns_dialog
    ├── connection_methods/         # Flowline + method sections + groups (from settings/core/shared)
    ├── home/                       # main screen (was modules/main): header, connection button, tips, dino
    ├── ads/                        # everything ads + consent: domain, data (UMP), application, strategies/, presentation
    ├── premium/                    # account, auth, purchase, wallet, plans, marketplace sheet
    ├── split_tunnel/               # extracted from settings
    ├── settings/
    ├── speed_test/
    ├── logs/                       # log notifier, shake detector, log overlay
    ├── app_update/                 # update check + dialogs
    └── splash/
```

The full old → new path list for all 221 files is in [`move_map.tsv`](move_map.tsv): 197 files move and 24 keep their path.

### 3.1 Dependency rules (checked in review, optionally later with a custom lint)

```
app ──► features ──► core
  │         │          ▲
  └────► shared ───────┘
```

- `core/` imports only Dart, Flutter and third-party packages, never `features/`, `shared/` or `app/`.
- `shared/` may import `core/`, never `features/` or `app/`.
- Inside a feature: `presentation → application → domain`, and `data → domain`. `domain/` imports no Flutter UI and no `data/`.
- A feature may use another feature's `domain/` and `application/` (for example home → vpn), **never** its `presentation/` or `data/`.
- Only `app/` knows the router. Features ask for navigation or dialogs through small interfaces that `app/` implements (this removes `vpn.dart → app_router` and `→ private_dns_dialog`).
- Imports are always `package:defyx_vpn/...` (the 126 relative imports are converted), except the `part`/`part of` lines for generated code.

---

## 4. Standards

### 4.1 Clean-code rules

| Rule | Limit |
|---|---|
| File length | **≤ 200 lines** (hard, enforced in CI) |
| Function or method length | ≤ 40 lines; `build()` ≤ 60 lines. Longer means extracting a widget, not a `_buildX` helper |
| Public widgets per file | 1, plus private helpers that only it uses |
| Public classes per file | 1 main type. Small closely related types (a sealed family, an exception family, a state plus its enum) may share a file |
| Parameters | ≤ 4 positional; use named parameters or a small value object beyond that |
| Nesting | ≤ 3 levels of control flow in a method |
| Magic numbers and strings | Durations, sizes, keys, URLs become named constants (`*_constants.dart` per feature) |
| Names | Intention-revealing, no abbreviations, no typos; files `snake_case` matching the main type (`ConnectionButton` → `connection_button.dart`) |
| Comments | Explain *why*, not *what*. Keep existing explanatory comments when code moves |
| Dead code | Remove only when unused anywhere, including tests and platform code; one commit per removal |

### 4.2 SOLID in this codebase

- **S – Single responsibility.** A file or class has one reason to change. Widget states keep only UI state; timers, persistence and maths move into controllers or pure helpers that can be tested without pumping widgets.
- **O – Open/closed.** Status→UI and method→item mappings become lookup tables or registries (`Map<ConnectionStatus, StatusPresentation>`). New ad sources keep plugging in through `AdLoadingStrategy`.
- **L – Liskov.** Every `AdLoadingStrategy` and every interface implementation (secure storage, HTTP, Flowline) passes one shared contract test suite.
- **I – Interface segregation.** Split wide interfaces where callers use only part of them (`HttpClientInterface` → read/write ports; `VpnBridge` grouped into tunnel / status / diagnostics surfaces).
- **D – Dependency inversion.** Singletons stay reachable for back-compat, but collaborators get their dependencies through constructors, with Riverpod providers as the composition point. Tests pass fakes.

### 4.3 Exemptions from the 200-line limit

Generated files only: `lib/l10n/app_localizations*.dart`, `*.freezed.dart`, `*.g.dart`, `lib/firebase_options.dart`. There is no exemption for hand-written data: catalogs such as `popular_app.dart` are split into several data files.

The checker (`tool/check_file_length.dart`, added in Phase 0) starts with a **baseline allowlist** of today's 57 files. It fails if a new file goes over 200 lines or a listed file grows. Each phase removes entries, and the plan is done when the allowlist is empty.

---

## 5. Per-file split plan (all 57 hand-written files over 200 lines)

Paths are the **new** locations after Phase 1. Line counts are today's. Code moves verbatim first; any logic clean-up is a separate commit.

### 5.1 VPN engine

| File (lines) | Split into |
|---|---|
| `features/vpn/application/vpn.dart` (756) | `vpn.dart`: facade with the unchanged public API (`handleConnectionButton`, `autoConnect`, `disconnectIfRunning`, `getVPNStatus`, `initVPN`, `refreshPing`, `dispose`) · `vpn_event_handler.dart`: progress and crash event-channel parsing (`_handleVPNUpdates`, `_handleCrashEvent`) · `vpn_connection_flow.dart`: `_connect`, `_onSuccessConnect`, `_onConnectFailed` (renamed), `_onLoading`, reconnect mode · `mobile_tunnel_manager.dart`: permission, create/close tunnel, kill switch · `desktop_tunnel_coordinator.dart`: prepare/start/stop/failure for desktop · `private_dns_notice.dart` · `vpn_telemetry.dart`: analytics and core Firebase messages · `vpn_ui_port.dart`: interface for navigation and dialogs, implemented in `app/` (DIP) |
| `features/vpn/data/desktop/tunnel/desktop_tunnel.dart` (351) | `desktop_tunnel.dart` (public API) · `tunnel_spawner.dart` (`_spawn`) · `tunnel_ipc_channel.dart` (socket framing, `_onMessage`, `_request`) · `tunnel_exit_reporter.dart` |
| `features/vpn/data/vpn_bridge.dart` (222) | `vpn_bridge.dart` (connect/disconnect/status) · `vpn_bridge_diagnostics.dart` (ping, ASN, logs, timezone) · `vpn_bridge_desktop.dart`. All share one `MethodChannel` constant; the singleton stays as a facade |

### 5.2 Ads

| File (lines) | Split into |
|---|---|
| `ads/strategies/google/google_ad_strategy.dart` (775) | `ad_unit_ids.dart` (`AdHelper`) · `google_ad_strategy.dart` (orchestration ≤ 200) · `native_ad_loader.dart` (`_loadAdInstance` broken into request building, listener wiring and result mapping) · `native_ad_listener_factory.dart` · `google_ad_rotation.dart` (rotation timer, held-ad show) · `ad_retry_policy.dart` (pure backoff calculation) · `google_native_ad_view.dart` (`buildAdWidget`) |
| `ads/application/ad_director_provider.dart` (500) | `ad_environment.dart` + `ad_environment_notifier.dart` · `ad_strategy_manager.dart` · `ad_strategy_selector.dart` (pure `getActiveStrategy`) · `ad_connection_listener.dart` · `ad_providers.dart` (provider declarations only) |
| `ads/application/ads_notifier.dart` (495, was `ads_state.dart`) | `ads_state.dart` (state + `copyWith`) · `ads_notifier.dart` · `ad_countdown_controller.dart` (countdown timer, injectable clock) |
| `ads/application/ad_readiness_coordinator.dart` (438) | `ad_readiness_coordinator.dart` (state transitions) · `ad_readiness_store.dart` (load/persist) · `att_permission_service.dart` · `ad_consent_flow.dart` (`_runAdFlow`, `_completeConsent`, `_shouldRequestUMP`) |
| `ads/strategies/internal/internal_ad_strategy.dart` (309) | `internal_ad_strategy.dart` · `internal_ad_loader.dart` · `ad_click_opener.dart` · `internal_ad_connection_policy.dart` |
| `ads/presentation/ads_widget.dart` (308) | `ads_widget.dart` · `ad_corner_tab.dart` · `ad_countdown_label.dart` (`countdownLabel`) · `app_return_tracker.dart` |
| `ads/application/ad_personalization_provider.dart` (249) | `ad_personalization_state.dart` · `ad_personalization_notifier.dart` · `ad_personalization_store.dart` |
| `ads/presentation/internal_ad_view.dart` (203) | `internal_ad_view.dart` · `ad_click_cue.dart` |

### 5.3 Home

| File (lines) | Split into |
|---|---|
| `home/presentation/widgets/connection/connection_button.dart` (590) | `connection_button.dart` · `connection_timer_controller.dart` (load/save/start/reset; clock injected) · `connection_button_animations.dart` · `pulse_rings.dart` · `main_connect_button.dart` · `connection_status_icon.dart` · `connection_timer_display.dart` · `svg_shield_clipper.dart` · `shield_loading_painter.dart` |
| `home/presentation/widgets/dino/dino_game.dart` (502) | `dino_game.dart` (Flame lifecycle) · `dino_asset_loader.dart` (`onLoad`) · `dino_physics.dart` (`update`, collisions) · `obstacle_spawner.dart` · `cloud_spawner.dart` · `dino_score_board.dart` · `dino_constants.dart` |
| `home/presentation/dialogs/privacy_notice_dialog.dart` (465) | `privacy_notice_dialog.dart` · `privacy_notice_header.dart` · `privacy_notice_body.dart` · `privacy_notice_footer.dart` · `privacy_consent_section.dart` · `notice_bullet.dart` · `notice_scroll_keys.dart` |
| `home/presentation/screens/main_screen.dart` (454) | `main_screen.dart` · `home/application/main_screen_startup.dart` (tile action, initial connection check, privacy-dialog trigger) · `main_screen_body.dart` · `ad_box.dart` · `ad_box_geometry.dart` (pure) · `content_section.dart` |
| `home/presentation/widgets/connection/connection_state_widgets.dart` (400) | One file each: `no_internet_widget`, `connected_widget`, `flag_indicator`, `ping_indicator`, `default_state_widget`, `analyzing_content`, `logger_status_widget`. The status→text/colour maps become `logger_status_presentation.dart` (OCP) |
| `home/presentation/widgets/tips/tips_slider.dart` (281) | `tips_slider.dart` · `tip_card.dart` · `tips_page_indicator.dart` · `shared/widgets/measure_size.dart` |
| `home/presentation/widgets/header/header_section.dart` (270) | `header_section.dart` · `connection_status_text.dart` · `connection_state_widget.dart` · `state_specific_widget.dart` (switch → map) · `analyzing_status.dart` |
| `features/logs/presentation/logs_widget.dart` (470) | `logs/application/logs_state.dart` + `logs_notifier.dart` · `shake_log_detector.dart` · `log_popup_content.dart` (231-line `build` → `log_toolbar.dart`, `log_list_view.dart`, `log_actions.dart`) · `log_screen.dart` · `show_app_logs_overlay.dart` |
| `features/app_update/presentation/update_dialog.dart` (242) | `update_type.dart` · `update_dialog.dart` (159-line static method → widget) · `update_feature_item.dart` · `update_dialog_alternative.dart` |

### 5.4 Settings, connection methods, split tunnel

| File (lines) | Split into |
|---|---|
| `settings/presentation/widgets/settings_group_widget.dart` (781) | `settings_group_widget.dart` · `reorderable_method_list.dart` · `method_row.dart` · `plan_row.dart` (`_buildPlan`) · `method_section_list.dart` (`_buildSection`) · `draggable_items.dart` · `static_items.dart` · `focused_description.dart` · `settings_item_caption.dart` (pure `_caption`) · `block_mover.dart` (pure `_moveBlock`) |
| `settings/application/settings_provider.dart` (573) | `settings_state.dart` · `settings_notifier.dart` (public API unchanged) · `settings_store.dart` (SharedPreferences load/save) · `connection_methods/application/flowline_settings_merger.dart` (`_mergeWithFlowline`, `_updateConnectionMethodFromFlowLine`; pure) · `static_settings_groups.dart` · `settings_localizer.dart` (`applyLocalization`) |
| `settings/presentation/screens/settings_screen.dart` (529) | `settings_screen.dart` · `settings_header_section.dart` · `settings_slider_section.dart` · `settings_content.dart` · `horizontal_visibility.dart` (pure scroll maths) · `diagnostics_experiments_row.dart` |
| `split_tunnel/domain/popular_app.dart` (618) | `popular_app.dart` (model + `popularAppRules`) · `popular_apps.dart` (the combined `const` list) · `popular_apps_messaging.dart`, `_social.dart`, `_streaming.dart`, `_productivity.dart`… (≤ 200 each). The list order is preserved exactly, and a test checks it |
| `settings/presentation/widgets/settings_item_widget.dart` (394) | `settings_item_widget.dart` · `settings_item_trailing.dart` · `settings_item_caption_row.dart` · `core/tv/dpad_move_keys.dart` (`handleDpadMoveKeys`) · `method_title.dart` |
| `settings/presentation/widgets/diagnostics_experiments_dialog.dart` (359) | dialog · `language_row.dart` · `language_option.dart` · `diagnostics_switch_row.dart` · `app_logs_row.dart` |
| `connection_methods/domain/method_sections.dart` (346) | `method_section_models.dart` · `method_layout.dart` · `method_block_reorder.dart` · `plan_grouping.dart` · `rewards_ordering.dart` |
| `premium/presentation/marketplace/marketplace_info_sheet.dart` (343) | sheet · `marketplace_header.dart` · `usage_section.dart` · `usage_error_view.dart` · `jump_card.dart` · `jump_button.dart` · `premium/application/marketplace_jump_controller.dart` |
| `connection_methods/presentation/method_section_widgets.dart` (319) | `method_section_header.dart` · `method_plan_header.dart` (164-line `build` → `plan_header_title.dart`, `plan_header_meta.dart`) · `chevron.dart` |
| `settings/application/settings_factory.dart` (318) | `settings_config.dart` · `settings_item_factory.dart` · `settings_group_factory.dart` · `flowline_item_factory.dart` |
| `connection_methods/data/flowline_service.dart` (249) | `flowline_service.dart` · `flowline_saver.dart` (110-line `saveFlowline`) · `account_methods_filter.dart` (pure `withoutAccountMethods`) |

### 5.5 Premium

| File (lines) | Split into |
|---|---|
| `premium/data/purchase/balance_purchase_service.dart` (398) | `balance_purchase_service.dart` (facade) · `product_catalog.dart` · `purchase_update_handler.dart` · `purchase_verifier.dart` · `purchase_diagnostics.dart` |
| `premium/presentation/widgets/premium_wallet_topup_form.dart` (248) | form · `topup_amount_picker.dart` · `premium/application/topup_payment_controller.dart` |
| `premium/presentation/widgets/premium_logged_in.dart` (228) | widget · `account_line.dart` · `premium/application/account_actions_controller.dart` (sign out, delete) |
| `premium/data/api/premium_api_service.dart` (223) | `premium_api_service.dart` · `premium_api_error_mapper.dart` · `premium_api_provider.dart` |
| `premium/presentation/widgets/premium_login.dart` (221) | widget · `login_form_fields.dart` · `premium/application/login_controller.dart` |

### 5.6 Speed test

| File (lines) | Split into |
|---|---|
| `speed_test/application/speed_test_provider.dart` (349) | `speed_test_state.dart` · `speed_test_notifier.dart` · `speed_test_runner.dart` (`_TestRun`, `_runMeasurements`) · `speed_test_result_builder.dart` |
| `speed_test/data/speed_test_client.dart` (323) | `speed_test_client.dart` · `transfer_sample.dart` · `speed_test_exceptions.dart` · `server_time_parser.dart` |
| `speed_test/presentation/widgets/speed_test_metrics/speed_test_metric_item.dart` (246) | `metric_item_compact.dart` · `metric_item_horizontal.dart` · `metric_status_colors.dart` (removes the duplicated colour mapping, DRY) |
| `speed_test/presentation/screens/speed_test_screen.dart` (241) | screen · `speed_test_content.dart` · `speed_test_toast_overlay.dart` |
| `speed_test/presentation/widgets/speed_test_progress/speed_test_progress_indicator.dart` (205) | indicator · `progress_animation_controller.dart` |

### 5.7 App shell, core, shared

| File (lines) | Split into |
|---|---|
| `core/theme/app_theme.dart` (405) | `app_theme.dart` (facade keeps `AppTheme.lightTheme/darkTheme`) · `light_theme.dart` · `dark_theme.dart` · `app_text_theme.dart` |
| `shared/widgets/tv_focusable.dart` (347) | `tv_focusable.dart` · `tv_focus_ring.dart` · `focus_ring_overlay.dart` |
| `core/network/http_client.dart` (337) | `http_client.dart` · `http_interceptors.dart` · `dio_error_mapper.dart` (pure) · `network_exceptions.dart` |
| `app/shell/navbar/widgets/custom_webview_screen.dart` (321) | screen · `webview_navigation_policy.dart` (pure `webViewAllows`/`_decide`) · `webview_initializer.dart` · `webview_scroll_keys.dart` |
| `app/router/app_router.dart` (313) | `app_router.dart` · `routes.dart` (`DefyxVPNRoutes`) · `page_transitions.dart` · `shell_back_handler.dart` · `safe_back_button_dispatcher.dart` |
| `core/telemetry/analytics/desktop_analytics.dart` (263) | `desktop_analytics.dart` · `desktop_analytics_payload.dart` (pure) · `measurement_transport.dart` |
| `app/app.dart` (252) | `app.dart` · `app/bootstrap/app_initializer.dart` · `app_material_builder.dart` |
| `core/platform/alert_service.dart` (250) | `alert_service.dart` · `vibration_service.dart` · `audio_service.dart` · `alert_sub.dart` |
| `shared/widgets/buttons/app_button.dart` (245) | `app_button.dart` · `app_button_enums.dart` · `app_button_palette.dart` (colour getters) · `app_button_size.dart` |
| `app/shell/navbar/widgets/quick_menu_dialog.dart` (241) | dialog · `quick_menu_items.dart` · `quick_menu_social_row.dart` |
| `core/theme/app_icons.dart` (238) | `app_icons.dart` (UI icons) · `brand_icons.dart` (social/brand) · `app_icon_paths.dart`, with call sites updated |
| `core/telemetry/analytics/usage_count.dart` (237) | `usage_count.dart` · `usage_count_state.dart` · `due_count.dart` · `usage_count_transport.dart` |
| `app/shell/navbar/widgets/sync_menu_dropdown.dart` (236) | dropdown · `sync_menu_item.dart` · `sync_menu_items.dart` |
| `app/shell/navbar/defyx_navbar.dart` (215) | navbar · `share_dialog.dart` |
| `features/splash/presentation/splash_screen.dart` (211) | screen · `splash_title.dart` · `always_spinning_indicator.dart` · `splash/application/splash_navigator.dart` |
| `core/telemetry/crash/go_crash.dart` (207) | `go_crash.dart` · `go_trace.dart` · `core_crash_log.dart` · `tunnel_crash_log.dart` |

---

## 6. Phases

Each phase is one PR into this branch (or a stack of PRs). It must pass every gate before the next one starts.

**Gates for every phase:**
`flutter analyze` (no new issues compared with the Phase 0 baseline) · `flutter test` (all green, no test deleted or weakened) · `dart run tool/check_file_length.dart` · `flutter build` smoke builds for macOS and iOS (no codesign), plus Android debug if the toolchain is present · a manual smoke test of connect, disconnect, speed test, settings reorder, split tunnel and premium screens on macOS.

### Phase 0: safety net (no production code changes)
1. Run `flutter pub get`, `flutter analyze` and `flutter test` on untouched `main`, and record the baseline in `docs/refactoring/baseline.md` (analyzer issue count, test pass list, any pre-existing failures).
2. Add `.github/workflows/test.yml`: on PRs and pushes to non-release branches, run analyze, test, the size check and `dart format --set-exit-if-changed` (format is advisory until Phase 6). Flutter is pinned to the version the build workflows use (`3.47.6` stable), and `.env` comes from `.env.example`.
3. Add `tool/check_file_length.dart` and the baseline allowlist.
4. Rename `.env.exmaple` → `.env.example` (nothing references it) and update the README.
5. Write **characterization tests** for the code that phases 3–5 will cut open, at the public seams:
   - `Vpn` with mocked `MethodChannel` and `EventChannel` (`TestDefaultBinaryMessengerBinding`): connect success, failure, token-expired, crash event, disconnect, kill switch
   - `SettingsNotifier`: load/save round-trip, toggle, reorder, Flowline merge
   - `AdStrategyManager`, `AdsNotifier` countdown, `AdReadinessCoordinator` state transitions (extending the existing `ad_flow_test` and `ad_connect_flow_test`)
   - `BalancePurchaseService` with a fake `InAppPurchase` stream
   - `HttpClient` error mapping, `DesktopTunnel` IPC framing (fake socket), `SpeedTestNotifier`
   - Golden tests for `ConnectionButton`, `SettingsGroupWidget`, `PrivacyNoticeDialog` and `MainScreen` at one phone and one TV size

### Phase 1: folder restructure (moves only, zero logic edits)
1. Apply `move_map.tsv` with `git mv` (history preserved). Generated `*.freezed.dart`/`*.g.dart` move with their source.
2. Rewrite every import with a script, and convert relative imports to `package:` imports.
3. Update the non-Dart references: `global_vars.dart` paths in `.github/workflows/windows.yml`, `windows-store.yml`, `linux.yml` and `scripts/setup/paths.sh`; the paths in `docs/CRASH_REPORTING.md` and `docs/AD_ARCHITECTURE_REFACTOR.md`.
4. Run `dart run build_runner build --delete-conflicting-outputs` and confirm the generated files come out byte-identical.
5. Gates. Because this PR touches almost every file, merge it quickly and announce it so open branches can rebase (see §8).

### Phase 2: dependency direction fixes
1. Introduce `VpnUiPort` (navigate to route, show private-DNS dialog) and implement it in `app/`. `vpn.dart` stops importing `app_router` and `private_dns_dialog`.
2. Remove `core → features` and `shared → features/app` imports by moving the offending code to its owner or inverting it with an interface (each case is listed by `tool/check_layers.dart`, a small import-graph checker added in this phase).
3. Turn concrete singleton construction inside classes into constructor parameters with defaults, keeping the existing factory or singleton accessors for back-compat.

### Phase 3: pure leaf splits (lowest risk)
Files that are only several top-level types side by side, or pure logic: `connection_state_widgets`, `header_section`, `go_crash`, `alert_service`, `http_client`, `speed_test_client`, `speed_test_metric_item` (+ DRY fix), `usage_count`, `app_router`, `app_theme`, `app_icons`, `popular_app`, `tv_focusable`, `internal_ad_view`, `update_dialog`, `method_sections`, `settings_factory`, `desktop_analytics`, `flowline_service`, `button`. Each extracted pure helper gets unit tests.

### Phase 4: widget splits (UI, guarded by goldens)
`settings_group_widget`, `settings_screen`, `settings_item_widget`, `connection_button`, `main_screen`, `privacy_notice_dialog`, `diagnostics_experiments_dialog`, `marketplace_info_sheet`, `method_section_widgets`, `logs_widget`, `tips_widget`, `ads_widget`, `custom_webview_screen`, `quick_menu_dialog`, `sync_menu_dropdown`, `defyx_navbar`, `splash_screen`, `speed_test_screen`, `speed_test_progress_indicator`, the premium widgets, `dino` and `app.dart`. Timers, persistence and maths move to controllers with unit tests. Goldens must not change.

### Phase 5: service and god-class splits (highest risk, one PR each)
In this order: `settings_provider` → `ad_readiness_coordinator` → `ad_personalization_provider` → `ad_director_provider` → `ads_state` → `internal_ad_strategy` → `google_ad_strategy` → `purchase_service` → `api_premium` → `speed_test_provider` → `desktop_tunnel` → `vpn_bridge` → **`vpn.dart` last**. The characterization tests from Phase 0 must stay green without being edited. New collaborator classes get their own unit tests.

### Phase 6: finish
Empty the size allowlist, make `dart format` blocking in CI, update `README.md` "Technical Architecture" with the new structure and dependency rules, add `docs/ARCHITECTURE.md`, and write the final regression report (test count before and after, analyzer issues before and after, line-count histogram).

---

## 7. Test strategy

- **Baseline first** (Phase 0). Pre-existing failures are recorded, not fixed silently, and not counted as regressions.
- **Characterization tests before surgery.** They exercise public APIs only, so they survive the internal restructuring unchanged. If one has to be edited during a split, that is a behaviour change and needs a review note.
- **Unit tests for every extracted pure helper**: `ad_retry_policy`, `ad_strategy_selector`, `ad_box_geometry`, `horizontal_visibility`, `settings_item_caption`, `block_mover`, `flowline_settings_merger`, `dio_error_mapper`, `server_time_parser`, `webview_navigation_policy`, `account_methods_filter`, `desktop_analytics_payload`, `metric_status_colors`, `countdownLabel`, `dpad_move_keys`, `method_block_reorder`, `plan_grouping`, `rewards_ordering`.
- **Controller tests with fakes** for timers (`fake_async`), storage (in-memory `SharedPreferences.setMockInitialValues`, a fake `ISecureStorage`) and platform channels.
- **Contract tests** shared across implementations (LSP): every `AdLoadingStrategy`, `ISecureStorage` and `IFlowlineService`.
- **Golden tests** pin the UI during Phase 4. They're generated on macOS and kept for the CI platform (or run with a tolerance comparator).
- **Coverage**: report `flutter test --coverage` in CI. Target ≥ 80% line coverage for `domain/` and `application/` of each touched feature. Coverage isn't gated for `presentation/`, which is covered by goldens and widget tests.
- Existing tests are moved and updated only for import paths. Their assertions stay untouched.

---

## 8. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Phase 1 conflicts with ongoing work on `main` (the repo gets daily pushes) | Do Phase 1 in one sitting from a fresh `main`, merge fast, and ship a tiny `tool/refactor/migrate_imports.dart` so others can rewrite imports in their open branches automatically |
| CI scripts edit `lib/shared/global_vars.dart` by path with `sed` | Update all 3 workflows and `scripts/setup/paths.sh` in the same commit as the move. Grep for the old path as a gate |
| Native code relies on channel names (`com.defyx.progress_events`, `com.defyx.crash_events`, method channel names) | Channel name strings move as named constants, unchanged. Grep gate on the channel strings before and after |
| Persistence keys change by accident (SharedPreferences, secure storage) | Keys become constants in their store classes, and a test asserts the literal key values |
| Generated code goes stale after moves | Regenerate with `build_runner`, then diff. CI fails if regeneration changes tracked files |
| Riverpod provider identity changes (a provider re-declared in two files) | Each provider is declared in exactly one file. The characterization tests catch broken overrides |
| `part`/`library` usage in `ads_widget.dart` and `ads_state.dart` | Convert to normal libraries during the Phase 4/5 split. Private members shared across parts become package-private by moving into the same small file or a controller |
| Desktop tunnel / Windows / Linux paths can't be smoke-tested on macOS | Run the CI build workflows manually (`workflow_dispatch`, publish off) on the branch before merging Phase 5 |
| Golden-test font differences between macOS and CI | Load app fonts in `flutter_test_config.dart`, and use a tolerance comparator or CI-only golden refresh |

---

## 9. Definition of done

- [ ] Every hand-written Dart file in `lib/` and `test/` is ≤ 200 lines, and the allowlist is empty
- [ ] The folder structure matches §3, with no `common/`, `modules/` or nested `core/data/local/remote`
- [ ] `tool/check_layers.dart` reports no dependency-rule violations
- [ ] `flutter analyze`: no new issues compared with the baseline (target: zero)
- [ ] `flutter test`: all green, with test count ≥ baseline + the new tests listed in §7
- [ ] The CI test workflow is running and required on PRs
- [ ] App smoke-tested on macOS and iOS, and CI builds green for Android, Windows and Linux
- [ ] README architecture section and `docs/ARCHITECTURE.md` updated

---

## 10. Follow-ups (separate PRs, after this plan)

- Migrate `StateNotifier` (14) → `Notifier`/`AsyncNotifier` (Riverpod 2 recommendation, a prerequisite for Riverpod 3)
- Replace `debugPrint` (322 calls) with `core/logging` levels that respect release mode and the `Log` ring buffer
- Feature barrel files (`features/x/x.dart`) as the only public import surface, enforced by `check_layers`
- A custom lint package (`custom_lint`) for the dependency rules and the file-length rule
