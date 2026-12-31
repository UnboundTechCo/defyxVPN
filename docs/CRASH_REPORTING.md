# Crash reporting

Where crashes are captured, what a report contains, and how to read them.
Crashlytics covers Android, iOS and macOS. Windows and Linux have no
Crashlytics; they log locally and, while sharing is on, send reports to Cloud
Firestore (`firebase/README.md`).

## Consent

Crash reports and analytics are on by default. The user turns them off with
Share Diagnostics in Settings › Privacy (`TelemetryConsent`),
and the privacy notice says so.

In the EU, the EEA, the UK and Switzerland they are off until the user
agrees: the notice asks with a checkbox, unticked. `ConsentRegion` decides
this on the device, from the time zone (the IP address is the VPN exit's),
and from the locales when the time zone is unknown or UTC.

Crashlytics and Analytics start switched off (the flags in
`AndroidManifest.xml` and `Info.plist`). At start-up they are switched on
when the user's choice, or the default for their region, allows it.

- **Crashes** are recorded either way. Until a user who is asked answers,
  they stay on the device, to be sent on a yes. While sharing is off, they
  are deleted at every start, so turning it back on never sends crashes from
  a time it was off. A copy stays for the user to read, never to send (Crash
  logs on the device, below).
- **Non-fatals** are recorded only while sharing is on:
  - Dart: `CrashReportingService.recordError`
  - Kotlin: `CrashReports.recordNonFatal`
- **Context** (custom keys and log lines) is written either way. It only
  travels inside reports, so the same rule applies to it.

Separate from crash reporting, and not covered by this choice: the anonymous
daily user count (`lib/core/telemetry/analytics/usage_count.dart`). Once a UTC
day while connected, each install tells DefyxVPN's servers its platform, TV or
not, version, channel and whether sharing is on, with no identifier. On Android
it adds the certificate it's signed with and the store it was installed from, as
one of the few names in `install_source.dart`. A repackaged copy also sends its
app name and package name (`copy_name.dart`); our own builds never do. The channel is the build type set
when we built it, so a copy keeps it wherever it is shared. It goes out at most
once a day: the day is marked before it's sent, so a count the server took but
whose answer was lost isn't sent again. The privacy notice says so
(`privacyNoticeUsageCount`).

## Crash logs on the device

Settings › Logs › Crash Logs shows the crashes of earlier runs that
`PreviousCrashReports` picked up: the core's fatal Go crashes, the iOS/macOS
tunnel extension's crashes and, on iOS and macOS, recovered Go panics (as their
stack). Before a report is sent or dropped, `CrashLogArchive` copies it to
`<cacheDir>/crash-logs/`, whatever the sharing choice. The copy leaves the
device only when the user copies it, to send to support: *Copy Logs* takes the
newest 150 KB of the log and the three newest crashes with it, *Copy Logs* over
the crashes all of them, each its first 16 KB (`copiedLogsText`), because
Android has less than 1 MB for copied text. The newest 10 of the last 30 days
stay, up to 256 KB each, and Clear deletes them.

- Until this list existed, a crash file was deleted once reported, so crashes
  from before it aren't in it.
- On Windows an upgrade clears the core's cache, and the copies with it.
- Android's recovered Go panics go to Crashlytics natively (`CrashReports`)
  and aren't in the list.

## What is captured

| Source | How | Reported as |
|---|---|---|
| Uncaught Dart errors | `FlutterError.onError`, `PlatformDispatcher.onError` (`app/bootstrap/error_reporting.dart`); installed right after `.env` loads | fatal |
| Start-up steps with no answer within 5 seconds | `StartSteps` (`app/bootstrap/start_steps.dart`): the app starts without them instead of staying black | non-fatal `StartStepsLate`, with the names of the steps |
| Failed image downloads | Same handler; `library == 'image resource service'` | non-fatal (the app keeps running) |
| Java/Kotlin crashes, ANRs | Crashlytics Android SDK | fatal / ANR |
| Native crashes on Android (signals in the engine, plugins, the core's non-Go code) | Crashlytics NDK library (`firebase-crashlytics-ndk`). Its handler is installed at start-up, before DXcore loads, so the Go runtime keeps its own faults and forwards only others | fatal, with native frames (addresses: no native symbols are uploaded) |
| Go crash that kills the process (unrecovered panic, `fatal error:`) | DXcore writes Go's crash output to `<cacheDir>/dxcore-crash.tmp` and moves it to `dxcore-crash.log` on the next `SetCacheDir`. `PreviousCrashReports` (`main.dart`) reports it and deletes the file | fatal `GoCrash`, with frames and the reason |
| ... from the iOS/macOS tunnel extension | Same file: the extension shares the app-group directory | same |
| Recovered Go panics (DXcore `SafeExec`) | Android: `CrashReports`, native, for the whole process. iOS and macOS, app and tunnel extension: `AppleGoCrashQueue` writes one file each to `<app group>/defyx/go-panics/`; `PreviousCrashReports` reports and deletes it | non-fatal: `GoPanic` on Android, `GoCrash` on iOS and macOS |
| Crashes in the iOS/macOS tunnel extension: uncaught Objective-C exceptions, Swift traps (SIGTRAP on arm64, SIGILL on Intel), `abort()` | `TunnelCrashRecorder` (`NSSetUncaughtExceptionHandler`, plus handlers for SIGTRAP, SIGILL, SIGABRT; Go only claims SIGSEGV, SIGBUS, SIGFPE, SIGPIPE and its preemption signal) appends to `<app group>/defyx/tunnel-exception.log`. The handler then restores the default action, so the crash still ends the process with Apple's report. `PreviousCrashReports` (`main.dart`) reports and deletes the file | fatal `GoCrash` with the reason "The tunnel extension crashed in an earlier run", backtrace in the log (addresses: symbolicate with `atos` and the build's dSYM) |
| Desktop tunnel process dying | `TunnelOutputLog.reportUnexpectedEnd`: link dropped without the app ending it; last 60 output lines, or the Go crash it printed | fatal; local log + Firestore |
| Native crashes on Windows (the runner, plugins, the engine) | Windows itself. Go turns that off for the whole process as `DXcore.dll` starts, so `DXCoreBridge::Load` turns it back on; the smoke test checks it | Windows event log (Application, 1000); Partner Center's health report for the Store version |
| iOS/macOS native crashes in the app | Crashlytics Apple SDK; dSYMs uploaded | fatal |

Go tracebacks are turned into real frames (`GoTrace` in
`lib/core/telemetry/crash/go_crash.dart`, `GoPanic` in `CrashReports.kt`), so
each Go crash site becomes its own Crashlytics issue.

What a core crash file holds, and how it is read:

- Go prints `fatal error: <reason>` (and, for a stack overflow, the
  `runtime: goroutine stack exceeds` lines) before it starts copying to the
  `SetCrashOutput` file, so a fatal error's file starts at `runtime stack:`
  or at the crashing goroutine. `GoTrace` then names the function that
  threw, and the reason where that function has one, e.g. `fatal error in
  runtime.newstack: stack overflow`. Panics keep their `panic:` line.
- The Android and iOS core is a Go library, which crashes at traceback level
  `crash`: every frame carries `fp= sp= pc=`. Until December 2026 `GoTrace`
  dropped those frames, keeping only inlined ones and `created by`.
- A stack overflow is blamed on the outermost recursive call, so one
  recursion is one issue wherever the stack ran out.
- Go's output stays on the device. A report carries the frames (function,
  file, line) and why the core ended, in the Go runtime's own words
  (`reportedGoReason`): the signal, the fatal error or the runtime error.
  The text of any other panic can quote an address or a config, so of that
  one only `panic` is sent.
- A signal in C code on goroutine 0, a thread's scheduler, leaves that
  goroutine without frames. The report then shows what the thread was
  running. When there are no frames at all, Crashlytics blames
  `PreviousCrashReports._deliver`; the reason still says what happened.
- On Android a Go fatal error ends in `abort()`, which the NDK reports as a
  SIGABRT in libgojni.so (or "Missing information" on 32-bit). The same
  crash then comes again as the `GoCrash` on the next start, with the
  frames, but with that start's app and core version, method and state.
  After an update that is the new version, which may have fixed the crash.
- `test/fixtures/go_stack_overflow.txt` is a real Go 1.27 crash file
  (`-trimpath`, `GOTRACEBACK=system`).

### Not captured

- Repackaged copies: signed by someone else than `AppIntegrity.officialSigners`
  lists, they don't report at all (see below).
- Go crashes in the desktop tunnel process are seen only through its output
  (above). It runs elevated, so it doesn't write the shared crash log.

## Crash-prone patterns this app has hit

- **Sending to a Flutter engine that isn't running (iOS).** With scenes, iOS
  can stop the engine while the app lives on. The resulting
  `NSInternalInconsistencyException` can't be caught. Native code sends to
  Dart only when `EngineGate.isRunning` (`AppDelegate.swift`) says it can.
  `google_mobile_ads` sends ad events regardless, so `AdMobEngineGuard`
  drops its messages while the engine has no isolate (tested in
  `ios/RunnerTests`).
- **Native → Dart floods (Android).** One main-thread task per core message
  stalled the main thread (ANR) and filled the heap (OOM).
  `ProgressStreamHandler` batches these, and drops plain log lines past a cap,
  never `Data:` state messages.
- **Blocking calls on the Android main thread.** Binder calls (battery level)
  and calls into the core (`Android.log`) can block for seconds. Run them on
  a background thread or task queue.
- **Unbounded app-group lists (iOS/macOS).** The extensions write logs for
  the app to collect. While the app is closed, nothing collects them, so
  every writer caps its list.
- **Channels registered after the engine starts.** Register them where the
  engine is made (`MainFlutterWindow`, `didInitializeImplicitFlutterEngine`,
  `configureFlutterEngine`). Otherwise Dart can listen first and gets
  `MissingPluginException`.
- **`ref` or `setState` after an `await` in widgets.** The widget may be
  gone by then: read providers before the first await, check `mounted`
  before `setState`, and cancel a timer in `dispose`.
- **Closing one descriptor from two threads (Android).** A disconnect and
  Android destroying the service release the tunnel at the same moment. Up
  to Android 11 that closed the interface twice, and Android 11 ends the
  process for it (`fdsan`, a SIGABRT in `libc.so`). `TunnelHandle` gives the
  interface to one caller only.
- **Errors that aren't exceptions (Android).** Without a working WebView,
  `androidx.webkit` throws an `ExceptionInInitializerError` and then
  `NoClassDefFoundError`s. `catch (e: Exception)` misses both; `AppProxy`
  also catches `LinkageError`.
- **Quick Settings tile (Android 11 and 12).** `TileService.onBind` throws
  when System UI has just died. `VpnTileService` answers with no binder, as
  Android 13 does.
- **A scroll view inside a `MenuAnchor`.** The menu puts its own scroll
  controller in place, and a nested scroll view takes the same one unless it
  says `primary: false`.

## What a report contains

Custom keys, kept current by `CrashContext` (`lib/app/bootstrap/crash_context.dart`):

| Key | Value |
|---|---|
| `connection_status` | `disconnected`, `loading`, `connected`, `analyzing`, `disconnecting`, `error`, `noInternet`, `coreDown` |
| `connection_method` | Current method group, e.g. `MITM`, `GOOL`; `premium` or `market` for a method of the user's account |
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

While analytics is on, analytics events show up as breadcrumbs too.

After a native crash the app runs on until Crashlytics' handler, a process
of its own, has started: 1 to 1.5 s on a fast emulator, longer on an old
phone. Log lines and breadcrumbs can be from after the crash, and the
report's time is late by as much.

Only the app's own state goes into context. No server addresses, accounts or
traffic, and no raw core logs. A Premium or Market method's title is the name
of the user's plan or seller, so reports and analytics events name it through
`ReportedMethods`
(`lib/features/connection_methods/domain/reported_methods.dart`).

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

`firebase crashlytics:events:list --app <id> --issue-id <id> -o events.json`
writes the whole events, with every thread and the library of each frame. The
MCP tools leave those out, and they tell a foreign process from ours.

Every call needs the Firebase app ID (`FIREBASE_*_APP_ID` in `.env`).

## Repackaged copies

Repackaged copies carry our Firebase settings, so their crashes land in our
project. `AppIntegrity` (`lib/core/security/app_integrity.dart`) compares
the Android install's signing certificate with `officialSigners`. For any
other signer:

- `TelemetryConsent` keeps Crashlytics and Analytics off, deletes stored
  reports, and neither the notice nor Settings offers the choice.
- It connects and stays in the daily count. `UsageCount` sends the
  certificate's SHA-256, so the admin panel shows how many people use each
  key (Defyx VPN App → App builds). Stopping copies would hide them: the
  count only goes out while connected. The copy's app name and package name go
  with it, so the panel shows which ones were renamed; it leaves out names
  only a few people have.
- `CopyWarning` tells its user after connecting that it isn't the original
  and where that is: on the third day with a connection, then every three
  days.
- It gets no in-app update, since Android refuses ours over another signer.

A copy that fakes our certificate or has the check removed gets none of
this, and counts as ours.

`officialSigners` has the SHA-256 of every key we sign with; an empty list
turns the check off:

- Play's app signing key: Play Console → Protected with Play → Play app
  signing → App signing key. Not the upload key, which is the GitHub one.
- The key of the GitHub and website APKs:
  `apksigner verify --print-certs app-release.apk` or `keytool -list -v`.

Leave none out: an install signed with a missing key gets the warning and
loses its reports. Check the panel before adding or removing one; the
panel's own list is market-backend's `official-signers.ts`.

defyxAPI's `data/unofficialCopies.json` (on `main`) changes this without a
release, from the next time the app loads the flowline:

- `"warn": false` turns the warning off, for example while a key of ours is
  missing above.
- `"blockedSigners"` lists the SHA-256 of keys whose copies may not connect
  (`CopyBlock`), for one that proves harmful. Its users see why and where
  the original is, and are no longer counted. Our own keys can't be blocked.

## Known noise

These issues are not from this app's code:

- `com.my.dialog.UpdateDialogHelper`, and `tg://resolve?domain=VPNbaz`: a
  repackaged copy of the app, with someone else's update dialog.
- `GoogleCertificatesRslt: not allowed` with an unknown certificate hash: a
  re-signed copy.
- `Could not find 'libflutter.so'`: an install without its native libraries
  (a sideloaded base APK).
- Memory faults in the Go runtime on 64-bit phones (`runtime.stackpoolalloc`,
  `runtime.stackcache_clear`), at start-up and again and again: the app runs
  inside a virtual phone. The threads show a foreign `libvlitecore64.so`, or
  `libGLES_mali.so` on a model that has a Snapdragon chip.
- `libGLESv2_enc.so`: the Android emulator, whatever phone it claims to be.
