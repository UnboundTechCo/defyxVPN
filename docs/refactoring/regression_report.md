# Refactoring regression report

Branch `refactor/structure-and-solid`, compared with the baseline at `15ce665`: `main` at `1c0f6af` plus the plan documents (see `baseline.md`). There are 94 commits since the baseline, one per concern, and none changes behaviour on purpose. Toolchain: Flutter 3.47.6 (Dart 3.13.5) on macOS.

## Summary

| | Before | After |
|---|---|---|
| `flutter test` | 256 passing in 29 files | **573 passing in 102 files** |
| ├ characterization tests (Phase 0, never edited afterwards) | — | 96 in 9 files |
| └ golden tests | — | 26 in 4 files |
| `flutter analyze` | 63 issues (0 errors, 42 warnings, 21 infos) | **60 issues** (0 errors, 42 warnings, 18 infos) |
| Hand-written files over 200 lines | 66 (57 in `lib/`, 9 in `test/`) | **0** (allowlist empty) |
| Largest hand-written file | 1,106 lines (`method_sections_test.dart`) | 200 lines |
| Layer-rule violations (`tool/check_layers.dart`) | 65 when Phase 2 added the check | **0** |
| `dart format` | Not enforced | Clean, and blocking in CI |
| CI test workflow | None | `test.yml` runs format, file length, layers, analyzer (baseline) and tests with coverage |

## Analyzer issues

No issue was added. Three went away with code that moved. None was fixed on purpose, because the plan treats them as out of scope.

| Lint | Before | After | Change |
|---|---|---|---|
| `invalid_annotation_target` | 40 | 40 | |
| `use_build_context_synchronously` | 7 | 6 | One left with the old `settings_provider` code |
| `deprecated_member_use` | 6 | 6 | |
| `non_constant_identifier_names` | 4 | 4 | |
| `depend_on_referenced_packages` | 2 | 1 | The `state_notifier` import left `ads_notifier` |
| `unnecessary_import` | 1 | 0 | Same import |
| `unused_field` | 1 | 1 | |
| `constant_identifier_names` | 1 | 1 | |
| `unnecessary_non_null_assertion` | 1 | 1 | |

`tool/analyzer_baseline.txt` is now 60.

## Line-count histogram

Hand-written Dart in `lib/`, `test/` and `tool/`. Generated files are skipped the same way `tool/check_file_length.dart` skips them.

| Lines per file | Before | After |
|---|---|---|
| 1–50 | 53 | 184 |
| 51–100 | 59 | 161 |
| 101–150 | 36 | 118 |
| 151–200 | 20 | 85 |
| 201–300 | 29 | 0 |
| 301–500 | 26 | 0 |
| over 500 | 11 | 0 |
| **Files** | 234 | 548 |
| **Lines** | 38,105 | 47,025 |

By folder:

| Folder | Before: files / lines | After: files / lines |
|---|---|---|
| `lib/` | 205 / 32,325 | 429 / 35,530 |
| `test/` | 29 / 5,780 | 116 / 11,123 |
| `tool/` | 0 / 0 | 3 / 372 |

`lib/` grew by about 10% (3,205 lines). Most of that is imports, constructors and doc comments on the new, smaller files. Almost all the `test/` growth is new tests: 317 more test cases, the characterization suite and the shared helpers.

## Behaviour checks

What guards "no behaviour change":
- **Characterization tests.** The 96 tests from Phase 0 pin these through their public APIs:
  - the VPN connect, disconnect and event flows
  - the settings notifier
  - the speed-test notifier
  - balance purchases
  - ad personalization
  - HTTP client errors
  - the desktop tunnel's IPC

  All pass and none was edited.
- **Goldens.** All 26 match the images generated before Phase 4: main screen, connect button, privacy notice, settings groups. No image was regenerated.
- **Unchanged contracts.** Platform-channel names, method names, storage keys, analytics event names and routes are byte-identical. They moved as constants or stayed in place, and new tests pin several of them (bridge method names, store keys).
- **Existing tests.** Only their import paths changed. Phase 6 split the six long test files into smaller ones without touching any test body or name. The test counts per split file group match the originals: 35, 11, 28, 16 + 5 and 12.

## Not verified locally

- **iOS and Android smoke builds** could not run on this machine:
  - iOS: the CocoaPods spec repo is out of date.
  - Android: there is no Android SDK.
- **macOS smoke test** was not run in this session either.
- **Windows and Linux builds**, and so the desktop tunnel, can't be built on macOS.

The plan's mitigation applies: run `build.yml` with `workflow_dispatch` (publishing off) on this branch, and smoke-test macOS and iOS by hand before merging.

The plan's definition of done also asks for the test workflow to be **required on pull requests**. That is a GitHub branch-protection setting, so someone with admin rights has to turn it on.

## Follow-ups found along the way

These quirks were kept on purpose, because fixing them would change behaviour. Tests pin the first two.

1. `premiumApiError`:
   - A 500 gets the generic message instead of the server's.
   - A 403 with no body throws `NoSuchMethodError`.
2. `VPN.dispose` cancels two subscriptions that are never assigned, so it does nothing.
3. `AdReadinessCoordinator.resetAll` and `resetInitializationState` are unused.
4. `adPersonalizationProvider` is unused in `lib/`.
5. `VpnContext` still creates the VPN's services (`Log`, analytics, crash reporting, `AlertService`, `VpnBridge`, `NetworkStatus`) inline rather than taking them as constructor parameters. Phase 2 deferred this injection to the Phase 5 split. The split kept creation order and singleton identity unchanged, and the parts are tested through `VpnHarness`. Making the services injectable is the next step.
6. The re-export barrels and re-exports that kept importers unchanged can be removed by pointing importers at the new files:
   - barrels: `method_section_widgets`, `logs_widget`, `settings_item_widget`, `ads_widget`, `custom_webview_screen`
   - re-exports in the settings, ads, personalization, ad environment, `AdHelper` and speed-test files

   The plan's follow-up of one barrel per feature covers this.
7. The plan's own follow-ups still stand:
   - `StateNotifier` → `Notifier`
   - `debugPrint` → `core/logging`
   - feature barrels
   - a custom lint for the layer and length rules
   - the 60 remaining analyzer issues (40 of them are the freezed `@JsonKey` placement)
