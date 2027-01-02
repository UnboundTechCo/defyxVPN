# Architecture

How the Defyx VPN Flutter client is organized, the rules that keep it that way, and how to check a change against them locally. The connection engine itself (DXcore) is native and lives in its own repository. This app talks to it over platform channels.

## Folder layout

```
lib/
  main.dart            startup: the desktop tunnel process entry, error
                       reporting, storage, the native cache dir, consent
  app/                 the app shell: the only place that knows the router
    app.dart, app_frame.dart
    bootstrap/         error reporting, the time limits on start-up steps, and
                       app-wide listeners (ad flow, crash context, usage count,
                       Telegram channel invite)
    ports/             app/'s implementations of the features' UI ports
    router/            routes, the D-pad-aware shell page, back handling
    shell/             nav bar, desktop platform handling, the VPN tile
  core/                cross-cutting services with no feature knowledge
    config/ l10n/ logging/ navigation/ network/ platform/ security/
    storage/ telemetry/ theme/ tv/ utils/
  shared/              reusable widgets and layout (no feature knowledge)
  features/<feature>/  one folder per feature, split by layer:
    domain/            models and pure rules, no Flutter UI
    data/              platform channels, HTTP, storage, SDKs
    application/       Riverpod providers, notifiers, controllers, flows
    presentation/      screens, widgets, dialogs
  l10n/                generated localizations
```

A feature has only the layers it needs. The features are:

| Feature | What it covers |
|---|---|
| `vpn` | Connecting and disconnecting, the native bridge, the mobile and desktop tunnels, connection state |
| `connection_methods` | The flowline: connection methods, groups and steps |
| `settings` | The settings screen, its stored groups (connection methods, traffic control), and the panels Health checks and Privacy |
| `split_tunnel` | Per-app and per-domain rules |
| `ads` | Consent, the AdMob and in-house ad strategies, the ad box |
| `premium` | Account, plans, purchases, the marketplace |
| `home` | The main screen and the connect button |
| `speed_test` | The speed test |
| `insights` | Usage history, live and weekly data usage (both part of Premium), top connection methods and security checks |
| `support` | The support chat |
| `notifications` | The notices from `api.json` |
| `stories` | Tips from `api.json`, shown full screen |
| `logs` | The log viewer and the crashes kept on the device |
| `app_update` | Update checks and dialogs |
| `splash` | The splash screen |

## Dependency rules

```
app ──► features ──► core        shared ──► core
```

- `core/` imports nothing from `features/`, `shared/` or `app/`.
- `shared/` imports nothing from `features/` or `app/`.
- Only `app/` and `main.dart` import `app/`. Features that need navigation or another feature's widgets ask through a **port**: an interface in the feature's `application/` that `app/ports/` implements. Examples are `VpnUiPort`, `HomeUiPort` and `SettingsUiPort`.
- Inside a feature:
  - `domain/` imports only `domain/` and no Flutter UI (`material`, `widgets`, `cupertino`).
  - `data/` imports only `domain/` and `data/`.
  - `application/` never imports `presentation/`.
- Across features, only `domain/` and `application/` may be imported. The VPN feature offers narrow ports for the other features in `vpn/domain/vpn_ports.dart`, reached through `VpnPorts`.

`tool/check_layers.dart` checks these rules and fails on any violation.

## Code standards

- **File length: at most 200 lines** for every hand-written Dart file in `lib/`, `test/` and `tool/`. Generated files are exempt. `tool/check_file_length.dart` enforces this, and its allowlist (`tool/file_length_allowlist.txt`) is empty and must stay empty. When a file grows past the limit, split it by responsibility. Don't trim it to fit.
- **One reason to change per file.** Pull timers, persistence and maths out of widget `State` and notifiers into controllers or pure functions that can be tested without pumping widgets.
- **Inject what you depend on.** Classes take their store, platform wrapper or service as an optional constructor parameter whose default is the production one. Examples: `SettingsNotifier(ref, store: ...)`, `AdReadinessCoordinator(..., store, platform)` and `AdsNotifier(store: ...)`. Tests pass fakes.
- **Formatting:** `dart format`. CI fails on unformatted code.
- **Analyzer:** zero issues. `tool/analyzer_baseline.txt` is 0 and CI fails on any new issue.
- **Imports:** import the file that declares what you use. There are no re-export barrels.
- **Stable strings:** channel names, method names, storage keys, analytics event names and routes are a contract with native code, stored data and dashboards. Moving them is fine. Changing them is a behaviour change.

## Main flows

### VPN

`VPN` (`features/vpn/application/vpn.dart`) is a singleton facade. Its public methods are:
- `handleConnectionButton`
- `disconnectIfRunning`
- `getVPNStatus`
- `initVPN`
- `refreshPing`

The work is done by parts that share a `VpnContext`, which holds the provider container, services and current-attempt state:

| Part | Job |
|---|---|
| `VpnConnectionFlow` | Network check, permission, starting the core; the core's "connecting", "connected" and "failed" reports |
| `VpnTunnelManager` | The system tunnel per platform: permission, create, close, kill switch |
| `DesktopTunnelCoordinator` | The elevated tunnel process on Windows and Linux |
| `AppleTunnelWatch` | iPhone and Mac: ends an attempt whose tunnel is gone. The core runs in the tunnel, so it can't say so itself |
| `VpnStopFlow` | Cancelling or disconnecting from the UI |
| `VpnEventHandler` | Parsing the core's progress events (`Data: ...` lines), including the token-expiry debounce |
| `VpnTelemetry` | Core analytics messages and Go crash events |

The native side is reached through:
- the `com.defyx.vpn` method channel, via `VpnBridge`, whose calls are grouped into engine, tunnel, flowline and device mixins
- the `com.defyx.progress_events` and `com.defyx.crash_events` event channels
- on Android, the `com.defyx.vpn_notice` method channel, which gives the VPN's notification its texts in the app's language (`VpnNoticeTexts`)

Android's VPN service runs on when the app is closed, so there the core's messages are followed natively too. `CoreMessages` hands them to Flutter and to the service, `CurrentConnection` keeps what they say of the connection, and `ConnectionFollower` decides what the notification shows, when it pops up, and ends a move the app can't: one made from the notification, or while the app is closed. These are plain Kotlin classes, tested in `android/app/src/test` (`./gradlew :app:testDebugUnitTest`, in `android/`).

On Windows and Linux the tunnel runs as a separate elevated copy of the app (`--tun --session <file>`). `DesktopTunnel` talks to it over a loopback socket, one JSON object per line, after a token handshake (`TunnelChannel`, `TunnelRequests`).

### Ads

`AdStrategyManager` picks a strategy per slot, using `selectAdSlot`. The strategy is AdMob (`GoogleAdStrategy`) or in-house ads (`InternalAdStrategy`), both behind `AdLoadingStrategy`. Each strategy is split into loader, display and policy parts under `ads/strategies/`. Before AdMob may load, consent runs through `AdReadinessCoordinator` and `AdConsentFlow`, which handle UMP and the iOS tracking prompt. `AdsNotifier` holds what the ad box shows, and `AdCountdownController` runs its countdown.

### Settings and connection methods

`SettingsNotifier` keeps the settings groups, merges the flowline's connection methods into them (`mergeWithFlowline`) and saves them through `SettingsStore`. The group-editing rules are pure functions, so they're tested without a container. Examples are `withItemToggled` and `withBlockMoved`.

A list the user never sorted (the built-in methods, or the countries of one plan) is sorted for them (`AppsOrder`):

- **Built-in methods:** the core reports what connects best, and that row goes to the top (`BestFirst`).
- **A plan's countries:** the fastest first (`FastestFirst`). The backend measures that and sends the countries in this order. One that failed to connect in the last 3 days goes after the others, unless the core knows it to connect well.

This happens between connections, never during one. Dragging a row makes the list the user's (`builtInSorted`, `sortedPlans`), and so does switching a country on or off. The app then leaves the list alone until **Reset**, which puts every list back in the order above.

Every change to the saved flowline goes through `SavedFlowline`, one after the other, so a fetch under way can't undo an import.

**Import Config** (`importConfigFile`, in the sync menu under the methods; not on a TV, which has no app to pick files with) opens a `.dfx` file. The core checks and opens it. The Premium, Market and reward methods in it are saved with the mark `imported` (`imported_methods.dart`), next to the account's own:

- They stay through every later update, sign-in, purchase and sign-out, until they expire or the user taps *Remove* in the note under the list (`ImportedConfigsNotice`). Updates never pause for them.
- A plan's methods come and go together, by its `planId`: when the account has the same plan itself, its copy takes the imported one's place, and a newer file replaces an older one.
- **A file is no sign-in.** Whoever has it would otherwise get into its owner's account. Premium works all the same, without ads, and the app says so (`premiumFromFileProvider`): the Premium card in Preferences shows *Premium active* instead of *Login or register*, and a note above the login says that only the plan's owner needs it.
- An imported Premium method shows its description, not its usage and server jump: the server gives those only to the account that bought it.
- The file's built-in methods are replaced by the server's with the update that follows the import.
- **The device counts among the owner's.** A file needs no sign-in, where devices are counted otherwise. So on each connect through an imported method of a plan, the app tells the backend (`POST /subscription/imported-device`, through the tunnel) the plan, its link and this device: its id, OS and name, as at sign-in (`ImportedDeviceTrigger`, `ImportedDeviceReport`). The entry it gets is kept with the methods (`importedDevice`).
- **A file is a copy, the plan isn't.** The answer brings the plan's methods as they are now (`flowLine`), and they take the place of the imported ones (`withCurrentPlan`). So a renewal or a move to another server reaches the device without a new file. For a plan that counts the device already, the app asks on every connect, also through another method: one whose servers are gone can't be the one in use. Without `flowLine` in the answer the methods stay as they are. A plan that has run out isn't refreshed: that takes a new file.
- When the plan is on as many devices as it allows, or the owner removed this one, its methods go from the list and a toast says why. The connection in use stays, so nobody is suddenly unprotected. Without an answer, the next connect asks again.

### Screen readers

Blind users hear the app through VoiceOver (iPhone, Mac) or TalkBack (Android). What they hear is the semantics tree, and these rules keep it useful:

- **Every control has a name.** `TvFocusable` already makes its child a button. An icon also needs `Semantics(label: …)` around it, or a `tooltip` on an `IconButton`. Don't set `button: true` around a `TvFocusable` again: Flutter doesn't merge two buttons, and one of them ends up without a name. If a button is read as one with the text beside it, `Semantics(container: true)` around it keeps them apart.
- **A row with a switch is one switch**, named by its title: `Semantics(toggled: …)` around the row, `ExcludeSemantics` around the drawn switch. `LabeledSwitch` does this by itself. A switch that stands alone takes a `semanticLabel`.
- **Pictures that only decorate say nothing:** `excludeFromSemantics: true`.
- **The connection state is said in plain words.** The headline ("is chilling", "powered up") is a joke in two halves, so the header says `spokenState` instead ("Connected"), and says it by itself each time it changes. The shield's name is what pressing it does (`spokenAction`), with the state as its value. Both are in `features/home/presentation/spoken_connection.dart`.
- **Strings that are only heard** start with `spoken` in the `.arb` files.
- **No gesture is the only way.** The rows of a list the user can sort have "Move up" and "Move down" in the screen reader's menu, a story has "Previous story", and the info button has "Quick Menu" while a story waits, which others open by holding it.

`test/helpers/screen_reader.dart` reads a screen the way a screen reader does. `screen_reader_test.dart` walks through the whole app with it and fails on a control that has no name, can't be pressed, or is read as one with a heading.

## Tests

| Folder | Holds |
|---|---|
| `test/characterization/` | Tests that pin the behaviour of the large services through their public API. They were written before the refactoring and must not be edited to make a change pass. An edit there is a behaviour change and needs a review note. |
| `test/goldens/` | Golden images of the main screen, the connect button, the privacy notice, the settings groups and the Premium page. They run on macOS only, so CI skips them: run them before you merge a change to the UI. `GoldenComparator` allows for the way another macOS smooths edges, but not for an icon that is gone. |
| `test/helpers/` | Shared fakes and harnesses: `VpnHarness` drives the `VPN` through mocked channels, and there are fake storage, flowline, purchase and speed servers. |
| `test/*_test.dart` | Unit and widget tests, one subject per file. `whole_app_test.dart` starts the real `App` and goes through a customer's first day, so it also notices a part that is no longer hooked up. |

Fakes beat mocks here. Put a new fake in `test/helpers/` when a second test file needs it.

## Generated code

`*.freezed.dart` and `*.g.dart` are committed and produced by freezed and json_serializable. After changing a model, regenerate them:

```sh
dart run build_runner build --delete-conflicting-outputs
```

Never edit a generated file by hand. CI regenerates and fails if anything changes. `test/generated_models_test.dart` and `test/premium_dtos_test.dart` pin the models' JSON keys, equality and `copyWith`.

## Checking a change locally

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool
dart run tool/check_file_length.dart
dart run tool/check_layers.dart
flutter analyze            # compare the count with tool/analyzer_baseline.txt
flutter test
```

CI (`.github/workflows/test.yml`) runs the same steps on every pull request and push.

## History

`docs/refactoring/` records how the code got here:
- `REFACTORING_PLAN.md` holds the plan.
- `baseline.md` holds the starting numbers.
- `progress.md` records each phase and its departures from the plan.
- `move_map.tsv` lists every file's old and new path.
