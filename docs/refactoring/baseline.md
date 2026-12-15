# Refactoring baseline

Recorded on 2026-12-15 on branch `refactor/structure-and-solid` at `15ce665`, which is `main` (`1c0f6af`) plus the plan documents only, so the production code matches `main`. Every later phase is compared with these numbers.

## Toolchain

| | |
|---|---|
| Flutter | 3.47.6 stable, the version every build workflow pins (Dart 3.13.5) |
| Host | macOS (Darwin 27) |
| `.env` | Tests pass both with a filled-in `.env` and with a plain copy of `.env.example`, so CI can use the template |

Older SDKs don't work: `sign_in_with_apple 8.2.0` in the lockfile needs Dart ≥ 3.12, so Flutter 3.41 (Dart 3.11) fails at `pub get`.

## `flutter analyze`

**63 issues: 0 errors, 42 warnings, 21 infos.** CI fails if the count goes above the number in `tool/analyzer_baseline.txt` (63 now).

| Lint | Count | Where |
|---|---|---|
| `invalid_annotation_target` | 40 | `@JsonKey` on freezed constructor parameters in `lib/common/dtos/*` |
| `use_build_context_synchronously` | 7 | `app.dart`, `settings_provider.dart` (4), `premium_plans_details.dart`, `premium_select_register.dart` |
| `deprecated_member_use` | 6 | `Matrix4.translate/scale` in `connection_button.dart` (4), `TapDetector` in `dino.dart`, `encryptedSharedPreferences` |
| `non_constant_identifier_names` | 4 | snake_case DTO fields in `login_response_dto.dart` and `plans_dto.dart` |
| `depend_on_referenced_packages` | 2 | `state_notifier` in `ads_state.dart`, `webview_flutter_android` in `custom_webview_screen.dart` |
| `unused_field` | 1 | `_scaleAnimation` in `connection_button.dart` |
| `unnecessary_import` | 1 | `state_notifier` in `ads_state.dart` |
| `constant_identifier_names` | 1 | `switching_method` in `logs_provider.dart` |
| `unnecessary_non_null_assertion` | 1 | `test/privacy_notice_dialog_test.dart` |

These are recorded, not fixed: fixing them is not part of the move. A phase may lower the number, but never raise it.

## `flutter test`

**256 tests in 29 files, all passing.** No pre-existing failures.

| File | Tests | File | Tests |
|---|---|---|---|
| `ad_connect_flow_test` | 28 | `premium_wallet_refresh_test` | 4 |
| `ad_flow_test` | 12 | `privacy_notice_dialog_test` | 3 |
| `ads_countdown_test` | 3 | `safe_back_button_dispatcher_test` | 2 |
| `animation_service_test` | 2 | `security_rules_test` | 8 |
| `app_integrity_test` | 4 | `signout_account_methods_test` | 6 |
| `auth_account_test` | 6 | `speed_test_calculations_test` | 27 |
| `consent_region_test` | 4 | `speed_test_client_test` | 8 |
| `desktop_analytics_test` | 8 | `split_tunnel_app_icons_test` | 2 |
| `dpad_navigation_test` | 11 | `split_tunnel_popular_apps_test` | 3 |
| `go_crash_test` | 7 | `split_tunnel_rule_validation_test` | 3 |
| `log_test` | 5 | `telemetry_consent_test` | 9 |
| `marketplace_info_api_test` | 16 | `tips_slider_test` | 1 |
| `marketplace_info_sheet_test` | 5 | `update_version_test` | 9 |
| `method_sections_test` | 35 | `usage_count_test` | 17 |
| `premium_ads_test` | 4 | | |

The table counts `test(`/`testWidgets(` calls; some run in loops, which is why the runner reports 256.

## File length

`dart run tool/check_file_length.dart` scans `lib/`, `test/` and `tool/`, skipping generated code. **66 files are over 200 lines: 57 in `lib/` and 9 in `test/`.** All 66 are on `tool/file_length_allowlist.txt` with today's length. The plan only listed the `lib/` files, but its definition of done covers `test/` too, so the test files are on the list and get split in the phase that touches their subject.

Hand-written `lib/` files by length (excludes `lib/l10n`, `*.g.dart`, `*.freezed.dart`, `firebase_options.dart`):

| Lines | ≤ 50 | 51–100 | 101–200 | 201–300 | 301–500 | > 500 |
|---|---|---|---|---|---|---|
| Files | 51 | 47 | 50 | 25 | 24 | 8 |

Totals: 221 Dart files in `lib/`, 39,646 lines including generated code. 325 `debugPrint` calls (the plan's 322 was counted slightly differently; the follow-up in §10 is unaffected).

## Code generation does not run on this lockfile

`dart run build_runner build` fails: the locked `analyzer` supports language 3.9, but the code already uses dot shorthands (Dart 3.10), so `riverpod_generator` throws `Missing implementation of visitDotShorthandPropertyAccess`. The generated files in git were produced before that syntax arrived and are still correct.

What this means for the plan:

- Phase 1 moves `*.g.dart` and `*.freezed.dart` together with their source and keeps their file names, so the `part`/`part of` lines stay valid without regenerating. Step 4 ("regenerate and compare") is replaced by a check that each generated file is byte-identical apart from its path.
- CI doesn't try to regenerate. Upgrading the generators is a dependency upgrade, which is out of scope (follow-up in §10).

## Safety net added in Phase 0

Characterization tests in `test/characterization/` exercise only public APIs and platform channels, so they must pass unchanged through every split. Editing one means the behaviour changed and needs a review note.

| File | Tests | Pins |
|---|---|---|
| `vpn_connect_test` | 12 | connect flow: permission, `startVPN` arguments, no network, refusals, connected, `getVPNStatus`, `initVPN` |
| `vpn_events_test` | 14 | every progress-event branch, token-expiry debounce, kill switch, crash events |
| `vpn_disconnect_test` | 18 | connection button and `disconnectIfRunning` in every status, cleanup |
| `settings_notifier_test` | 8 | storage keys, first start, saved switches across restarts, reset, failing keystore |
| `balance_purchase_test` | 11 | store loading, purchase, verification, failures, duplicates, restore (fake store platform) |
| `http_client_errors_test` | 15 | Dio failures → exception types and messages |
| `desktop_tunnel_ipc_test` | 9 | IPC line framing over loopback, session JSON, unsupported-platform API |
| `speed_test_notifier_test` | 7 | state machine, stop/reset, connection monitor, failure path |
| `ad_personalization_test` | 5 | non-iOS flow and its SharedPreferences keys |

Ads were already covered by `ad_flow_test`, `ad_connect_flow_test` and `ads_countdown_test` (43 tests), and settings sections and merges by `method_sections_test`.

Goldens in `test/goldens/` (26 images) cover `ConnectionButton` (6 states), `SettingsGroupWidget` (methods, escape mode), `PrivacyNoticeDialog` (3 variants) and `MainScreen` (disconnected, connected), each on a phone (393×852) and a TV (1280×720). They use the test font, allow 0.2% differing pixels, and run on macOS only, the host they were made on. CI on Linux skips them, so they guard the refactor locally rather than in CI.

After Phase 0: **378 tests, all passing; analyzer 63 issues.**
