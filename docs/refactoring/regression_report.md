# Refactoring regression report

Branch `refactor/structure-and-solid`, compared with the baseline at `15ce665`: `main` at `1c0f6af` plus the plan documents (see `baseline.md`). Up to `c39fd94` there are 107 commits since the baseline, one per concern. Toolchain: Flutter 3.47.6 (Dart 3.13.5) on macOS.

The first 94 commits are the plan's six phases, and none of them changes behaviour on purpose. The 13 after them fix the follow-ups that the phases found and left alone (see [Follow-ups fixed after Phase 6](#follow-ups-fixed-after-phase-6)). Three of those 13 change behaviour on purpose, and that section lists each one.

## Summary

| | Before | After |
|---|---|---|
| `flutter test` | 256 passing in 29 files | **571 passing in 103 files** |
| ├ characterization tests (Phase 0) | — | 91 in 8 files |
| └ golden tests | — | 26 in 4 files |
| `flutter analyze` | 63 issues (0 errors, 42 warnings, 21 infos) | **0 issues** |
| Hand-written files over 200 lines | 66 (57 in `lib/`, 9 in `test/`) | **0** (allowlist empty) |
| Largest hand-written file | 1,106 lines (`method_sections_test.dart`) | 200 lines |
| Layer-rule violations (`tool/check_layers.dart`) | 65 when Phase 2 added the check | **0** |
| `dart format` | Not enforced | Clean, and blocking in CI |
| CI test workflow | None | `test.yml` runs format, file length, layers, analyzer (baseline 0) and tests with coverage |
| Debug builds | Not checked | Android, iOS and macOS build. macOS launches to the main screen (see [Builds and smoke test](#builds-and-smoke-test)) |

## Analyzer issues

The six phases fixed none of the 63 issues on purpose, because the plan treats them as out of scope. Three went away with code that moved, which left 60. The follow-up commits then cleared the other 60:

| Lint | Before | After Phase 6 | Now | How it was cleared |
|---|---|---|---|---|
| `invalid_annotation_target` | 40 | 40 | 0 | Turned off in `analysis_options.yaml`. `@JsonKey` on freezed constructor parameters is how freezed documents it, and the generated code is correct |
| `use_build_context_synchronously` | 7 | 6 | 0 | Read `l10n` or the provider container before the `await`, or check `mounted`. `SettingsText` resolves its localizations when it is built |
| `deprecated_member_use` | 6 | 6 | 0 | `Matrix4.translateByDouble` and `scaleByDouble`; Flame `TapCallbacks` instead of `TapDetector`; dropped the ignored `encryptedSharedPreferences` option |
| `non_constant_identifier_names` | 4 | 4 | 0 | Premium DTO fields in camelCase. Their JSON keys stay snake_case |
| `depend_on_referenced_packages` | 2 | 1 | 0 | `webview_flutter_android` added to `pubspec.yaml` |
| `unnecessary_import` | 1 | 0 | 0 | |
| `unused_field` | 1 | 1 | 0 | Removed the unused `_scaleAnimation` |
| `constant_identifier_names` | 1 | 1 | 0 | `LoggerStatus.switching_method` → `switchingMethod` |
| `unnecessary_non_null_assertion` | 1 | 1 | 0 | |

`tool/analyzer_baseline.txt` is now 0.

## Line-count histogram

Hand-written Dart in `lib/`, `test/` and `tool/`. Generated files are skipped the same way `tool/check_file_length.dart` skips them.

| Lines per file | Before | After |
|---|---|---|
| 1–50 | 53 | 181 |
| 51–100 | 59 | 159 |
| 101–150 | 36 | 118 |
| 151–200 | 20 | 84 |
| 201–300 | 29 | 0 |
| 301–500 | 26 | 0 |
| over 500 | 11 | 0 |
| **Files** | 234 | 542 |
| **Lines** | 38,105 | 46,716 |

By folder:

| Folder | Before: files / lines | After: files / lines |
|---|---|---|
| `lib/` | 205 / 32,325 | 422 / 35,220 |
| `test/` | 29 / 5,780 | 117 / 11,124 |
| `tool/` | 0 / 0 | 3 / 372 |

`lib/` grew by about 9% (2,895 lines). Most of that is imports, constructors and doc comments on the new, smaller files. Almost all the `test/` growth is new tests: 315 more test cases, the characterization suite and the shared helpers.

## Behaviour checks

What guards "no behaviour change":
- **Characterization tests.** The Phase 0 tests pin these through their public APIs:
  - the VPN connect, disconnect and event flows
  - the settings notifier
  - the speed-test notifier
  - balance purchases
  - HTTP client errors
  - the desktop tunnel's IPC

  All 91 pass. During the six phases none was edited. The follow-up commits touched two of them, and both are exceptions to the plan's rule:
  - `ad_personalization_test.dart` (5 tests) was deleted with the code it pinned. `AdPersonalizationProvider` had no users in `lib/`: `AdReadinessCoordinator` had replaced it. The legacy storage keys it read are still migrated by `ad_readiness_store`, and `ad_consent_rules_test` pins that migration.
  - `vpn_events_test.dart` changed one identifier, `LoggerStatus.switching_method` → `switchingMethod`. No assertion changed.
- **Goldens.** All 26 match the images generated before Phase 4: main screen, connect button, privacy notice, settings groups. No image was regenerated.
- **Unchanged contracts.** Platform-channel names, method names, storage keys, analytics event names, routes and the premium API's JSON keys are byte-identical. They moved as constants or stayed in place, and new tests pin several of them (bridge method names, store keys, DTO JSON keys).
- **Existing tests.** Only their import paths changed. Phase 6 split the six long test files into smaller ones without touching any test body or name. The test counts per split file group match the originals: 35, 11, 28, 16 + 5 and 12.

## Builds and smoke test

Debug builds on this Mac, at `c39fd94`:

| Platform | Result |
|---|---|
| Android | `flutter build apk --debug` compiled and packaged the APK for arm64, armv7 and x86_64. `apksigner` verifies it (debug key) and the archive tests clean. The last step, Flutter copying the APK to `flutter-apk/`, failed only because the disk was full |
| iOS | `flutter build ios --no-codesign --debug` built `Runner.app`, including the PacketTunnel extension |
| macOS | `flutter build macos` stops at signing: this Mac has no "Mac Development" certificate for the team. An `xcodebuild` with signing turned off builds the app, the PacketTunnel extension and the Controls extension |
| Windows, Linux | Not built: they can't be built on macOS |

**macOS smoke test.** The unsigned debug app was launched on its own:
- It reached the main screen. The widget tree has `MainScreen`, `HeaderSection`, `ConnectionButton`, `ShieldButton`, `ConnectionStateWidget` and `AdsWidget`.
- The native VPN manager loaded and reported `disconnected`.
- Settings initialized.
- It ran with no Dart exception until it was closed.

Two things in that run come from the local setup, not from the refactor:
- **Firebase placeholders.** The committed `GoogleService-Info.plist` is a placeholder, the same file as on `main`; release builds inject the real one. With the placeholder, Firebase throws during plugin registration, before any Dart code runs. For the smoke test only, the API key in the built app bundle was replaced with a dummy of the right format. No source file changed.
- **Keychain errors.** Without signing the app has no keychain-access-groups entitlement, so secure-storage writes fail with `-34018`. A signed build doesn't have this problem.

What the builds needed on this machine:
- **Native cores.** The local DXcore cores were older than the release in `.github/dxcore.lock`, and the Kotlin and Swift code calls APIs that only the pinned core has (`setSocketProtector`, `startTunnel`, `IosStartTunnel`…). The Android and iOS cores were replaced with `r6.4.5`, and each zip's SHA-256 matched the lock. The macOS core already matched. CI downloads the pinned cores, so it isn't affected.
- **CocoaPods.** `Podfile.lock` was written by CocoaPods 1.17.0, so CocoaPods was upgraded from 1.16.2 and the specs repo updated. `Podfile.lock` didn't change.

Still not verified:
- **A connected VPN session.** Testing one needs a signed build with the network-extension entitlements on a real device.

Since verified:
- **Every platform builds in CI.** `build.yml`, run by hand with publishing off on this branch, built Android, iOS, macOS, Windows (GitHub and Store) and Linux (see [Merge of dev](#merge-of-dev)).
- **Required checks.** The `contribution-control` ruleset, which covers `dev`, `release` and `main`, now requires the `test` job of the Test workflow on pull requests. Its other rules are unchanged.

## Follow-ups fixed after Phase 6

The phases kept these quirks on purpose, because fixing them would change behaviour. Each one is now fixed in its own commit:

| Commit | Fix | Behaviour change | Test |
|---|---|---|---|
| `59f9693` | `premiumApiError`: a 500 now gives "Server error. Please try again later." A 403 shows the server's message, or "Access denied." when there is none. Before, a 500 got the generic message from an empty duplicate branch, and a 403 with no body threw `NoSuchMethodError` | Yes | `premium_api_errors_test` |
| `de4b32a` | `VpnContext` takes `Log`, analytics, crash reporting, `AlertService`, `VpnBridge` and `NetworkStatus` as optional constructor parameters, defaulting to the same instances as before | No | `vpn_tunnel_manager_test` |
| `f52fb35` | `VPN.dispose` now cancels the two event subscriptions. Before, they were never stored, so dispose did nothing | Yes | `vpn_dispose_test` |
| `395c3a3` | Removed the unused `AdPersonalizationProvider` and its store and state | No | |
| `b4aa96d` | Removed the unused `AdReadinessCoordinator.resetAll` and `resetInitializationState` | No | |
| `082ebe7` | Removed every re-export barrel and re-export. Importers now import the file that declares what they use | No | |
| `7e2ce26`, `8a26d54`, `001aaae`, `1c7a3c7`, `6ae306f`, `c39fd94` | The 60 analyzer issues (see [Analyzer issues](#analyzer-issues)) and the baseline lowered to 0 | One small one: `context` (localizations, provider container) is now read before the `await`s instead of after. The dino game keeps its timing: `TapDetector.onTap` also ran straight after `onTapUp`, and that is where the tap logic now runs | `premium_dtos_test` for the DTO renames |

## Merge of dev

The pull request now targets `dev`. `origin/dev` was merged in once (`a83f737`), with every conflict resolved in that commit. Dev's work kept its behaviour and moved under the refactor's rules:
- **New paths.** Changes dev made to files at their old paths were applied to the new ones, and the old paths stay deleted.
- **200-line limit.** New parts files keep every file within it: `device_identity`, `purchase_recovery`, `balance_products`, `vpn_update_queue`, `premium_landing_parts`, `next_config_parts` and `tip_link`.
- **Layer rules.** `premiumApiServiceProvider` moved to `premium/application`, and the purchase service takes a `premiumApi` function in place of a `Ref`.
- **Tests.** Dev's new tests are split to fit the limit. The golden fakes set `connectedAt`, which the timer now needs. The two connected main-screen goldens were regenerated, because dev's next-config slider appears on that screen.

The first CI runs after the merge found three problems:

| Commit | Problem | Fix |
|---|---|---|
| `58c506f` | Four consent tests failed on the Linux runner. `TelemetryConsent` took the desktop path there, where a build without telemetry endpoints says sharing isn't supported | The tests pin the Firebase path with `TelemetryConsent.isDesktopOverride` |
| `892aa5a` | "The tunnel not being created" failed on Linux. `VpnTunnelManager` started a desktop tunnel process instead of the mocked `startTunnel` call | `VpnTunnelManager.platformOverride`, which the test rig sets to `macos` |
| `cb4921d` | The Android build didn't compile. Dev's login change (#328) passes a device argument to `Android.login` and `loginByCode`, which the Android core of DXcore r6.6.3 lacks | The lock pins r6.6.4, as written on `release` by the Update DXcore lock workflow. `dev` itself still pins r6.6.3, so its Android build fails the same way until it gets the new lock |

Gates at `cb4921d`: analyzer 0 issues, 658 tests passing, file-length and layer checks passing, format clean, and every platform building in CI.

## Follow-ups after the merge

These land on `refactor/follow-ups`, on top of this branch:

| Fix | Behaviour change | Test |
|---|---|---|
| **Code generators.** freezed and json_serializable are upgraded and `build_runner` runs again. CI regenerates and fails if anything changes. The unused retrofit, retrofit_generator and riverpod_generator are dropped | No | `generated_models_test` pins the models' JSON keys, equality and `copyWith` |
| **`StateNotifier` → `Notifier`.** Every one is migrated; none is left. What each constructor did now happens in `build`, on the first read, and `dispose` becomes `ref.onDispose` | Only when that setup work runs: on the first read instead of on construction | `simple_notifiers_test` and the existing notifier tests |
| **`debugPrint` → `AppLog`.** `core/logging/app_log.dart` adds debug, info, warning and error levels. Every line still goes through `debugPrint`, which release builds silence, and none goes into `Log`, the log screen. All 294 calls use it now | Debug console only: warnings and errors are tagged | `app_log_test` |
| **Pre-release track.** Pushes to the `pre-release` branch publish `vX.Y.Z-pre.N` to testers (see `docs/PIPELINES.md`, "Pre-release track") | CI only | Plan script checked by hand against the repository's tags |

## Still open

- The plan's remaining follow-ups:
  - one barrel per feature, if it's still wanted now that there are no re-exports
  - a custom lint for the layer and length rules
  - `StateProvider` (10 left): legacy in Riverpod 3 like `StateNotifier`, though the plan didn't list it
- **Old secrets.** A `.env` file was committed and later removed in October 2025 (#29, #31), so it is still in the git history. Rotate any secret it held.
