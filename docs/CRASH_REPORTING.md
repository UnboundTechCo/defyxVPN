# Crash reporting

Where crashes are captured, what a report contains, and how to read them.
Crashlytics covers Android, iOS and macOS. Windows and Linux have no
Crashlytics; they log locally and, with consent, send analytics `exception`
events.

## Consent

Nothing leaves the device until the user agrees (`TelemetryConsent`).
Crashlytics starts switched off (the flags in `AndroidManifest.xml` and
`Info.plist`).

- **Crashes** are recorded either way. They stay on the device and are sent
  after the user agrees, or deleted if the user declines.
- **Non-fatals** are recorded only with consent:
  - Dart: `CrashReportingService.recordError`
  - Kotlin: `CrashReports.recordNonFatal`
- **Context** (custom keys and log lines) is written either way. It only
  travels inside reports, so the same rule applies to it.

## What is captured

| Source | How | Reported as |
|---|---|---|
| Uncaught Dart errors | `FlutterError.onError`, `PlatformDispatcher.onError` (`main.dart`); installed right after `.env` loads | fatal |
| Failed image downloads | Same handler; `library == 'image resource service'` | non-fatal (the app keeps running) |
| Java/Kotlin crashes, ANRs | Crashlytics Android SDK | fatal / ANR |
| Native crashes on Android 11+ (signals in the engine, plugins, the core's non-Go code) | `CrashReports`: `ApplicationExitInfo` `REASON_CRASH_NATIVE`, read on the next start | non-fatal `NativeCrash` (no frames) |
| Go crash that kills the process (unrecovered panic, `fatal error:`) | DXcore writes Go's crash output to `<cacheDir>/dxcore-crash.tmp` and moves it to `dxcore-crash.log` on the next `SetCacheDir`. `CoreCrashLog.reportPrevious` (`main.dart`) reports it and deletes the file | fatal `GoCrash`, Go output in the log |
| ... from the iOS/macOS tunnel extension | Same file: the extension shares the app-group directory | same |
| Recovered Go panics (DXcore `SafeExec`) | Android: `CrashReports`, native, for the whole process. iOS: `vpn.dart` → `recordGoPanic` | non-fatal `GoCrash` / `GoPanic` |
| Desktop tunnel process dying | `DesktopTunnel._reportUnexpectedEnd`: link dropped without the app ending it; last 60 output lines | fatal; local log + analytics |
| iOS/macOS native crashes in the app | Crashlytics Apple SDK; dSYMs uploaded | fatal |

Go tracebacks are turned into real frames (`GoTrace` in
`lib/shared/services/go_crash.dart`, `GoPanic` in `CrashReports.kt`), so
each Go crash site becomes its own Crashlytics issue.

### Not captured

- Swift crashes inside the iOS/macOS tunnel extensions: there is no Firebase
  in the extensions. Their Go crashes are captured, through the shared crash
  log.
- Recovered Go panics on macOS: the macOS core has no `SetCrashCallback`.
- Native crashes before Android 11. Native frames: there is no NDK library,
  because its signal handlers would sit next to the Go runtime's.
- Go crashes in the desktop tunnel process are seen only through its output
  (above). It runs elevated, so it doesn't write the shared crash log.

## What a report contains

Custom keys, kept current by `CrashContext` (`lib/shared/services/crash_context.dart`):

| Key | Value |
|---|---|
| `connection_status` | `disconnected`, `loading`, `connected`, `analyzing`, `disconnecting`, `error`, `noInternet`, `coreDown` |
| `connection_method` | Current method group, e.g. `MITM`, `GOOL` |
| `screen` | Route path, e.g. `/main`, `/settings/split_tunnel` |
| `app_state` | `resumed`, `inactive`, `paused`, ... |
| `premium` | `true`, `false` or `unknown` |
| `build_type` | `GlobalVars.appBuildType` (store flavour) |
| `tv`, `locale` | Android TV, device locale |
| `vpn_state`, `vpn_server`, `vpn_protocol`, `vpn_connection_method` | Set when a VPN error is recorded (`recordVpnError`) |
| `go_panic_function` | Set when a recovered Go panic is recorded |

Log lines (Crashlytics keeps the last 64 KB per session):

- `connection: loading -> connected`
- `method: GOOL`
- `screen: /settings`
- `app: paused`
- Go crash output, for core crashes

With analytics consent, analytics events show up as breadcrumbs too.

Only the app's own state goes into context. No server addresses, accounts or
traffic, and no raw core logs.

## Recording errors in new code

- **Something the user can't see but that breaks a feature:** record a
  non-fatal with a short reason.
  - Dart: `CrashReportingService().recordError(e, stack, reason: '...')`
  - Kotlin: `CrashReports.recordNonFatal("where", e)`
- **Don't swallow** an error with only `debugPrint`: release builds silence
  it, so it disappears.
- **Unawaited futures** need their own `catchError`. Otherwise a failure is
  an uncaught error, which counts as a fatal crash.

## Reading crashes without the console

`firebase-tools` has an MCP server with Crashlytics tools. With the CLI
logged in (`npx -y firebase-tools@latest login`), run
`npx -y firebase-tools@latest mcp`. Connect it to an MCP client, or speak
JSON-RPC to it over stdio. Useful calls:

- `crashlytics_get_report` with `report: topIssues`, filtered by
  `issueErrorTypes: [FATAL]`. Use `topVersions` with an `issueId` to see
  which builds an issue still hits.
- `crashlytics_batch_get_events` with each issue's `sampleEvent`, for stack
  traces, keys, logs and breadcrumbs.

Every call needs the Firebase app ID (`FIREBASE_*_APP_ID` in `.env`).

## Known noise

These issues are not from this app's code:

- `com.my.dialog.UpdateDialogHelper`, and `tg://resolve?domain=VPNbaz`: a
  repackaged copy of the app, with someone else's update dialog.
- `GoogleCertificatesRslt: not allowed` with an unknown certificate hash: a
  re-signed copy.
- `Could not find 'libflutter.so'`: an install without its native libraries
  (a sideloaded base APK).
