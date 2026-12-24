# Pipelines

How DefyxVPN is built, signed and published: the GitHub Actions workflows in
`.github/workflows`, the composite actions they share, and the local scripts
they call. Everything here runs on GitHub-hosted runners; there is no other
CI.

## At a glance

| Workflow              | File                      | Trigger                                                                    | What it does                                                                                                            |
| --------------------- | ------------------------- | -------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Release a New Version | `release-new-version.yml` | Manual, on `release` or `pre-release`                                      | Bumps `pubspec.yaml`; on `release` opens a pull request, on `pre-release` pushes and starts `build.yml` with publish on |
| Build (orchestrator)  | `build.yml`               | Push to `release` or `pre-release`, or manual                              | Checks the DXcore lock, builds every platform, publishes (pre-releases to testers only)                                 |
| Update DXcore lock    | `update-dxcore-lock.yml`  | Called by `build.yml`, or manual (pick `into`: `pre-release` or `release`) | Pins the newest DXcore that branch takes (on `pre-release` pre-releases too) through a pull request into it             |
| Android               | `android.yml`             | Called by `build.yml`                                                      | Play AABs (phone + TV) and GitHub APKs                                                                                  |
| iOS                   | `ios.yml`                 | Called by `build.yml`                                                      | Signed IPA, optional TestFlight upload                                                                                  |
| macOS                 | `macos.yml`               | Called by `build.yml`                                                      | Signed `.pkg`, optional TestFlight upload                                                                               |
| Windows (GitHub)      | `windows.yml`             | Called by `build.yml`                                                      | Portable zip and Inno Setup installer                                                                                   |
| Windows Store         | `windows-store.yml`       | Called by `build.yml`                                                      | MSIX, optional Partner Center submission                                                                                |
| Linux                 | `linux.yml`               | Called by `build.yml`                                                      | AppImage, `.deb`, `.rpm` via fastforge                                                                                  |
| Snap                  | `snap.yml`                | Called by `build.yml`                                                      | Snap Store package (`snap/snapcraft.yaml`)                                                                              |
| Snap Store            | `snap-store.yml`          | Called by `build.yml` when it publishes                                    | Uploads the snap: pre-releases to `beta`, releases to `candidate`                                                       |
| TestFlight            | `testflight.yml`          | Called by `build.yml` when it publishes, once for iOS and once for macOS   | Uploads the IPA or `.pkg` to TestFlight                                                                                 |
| Report failure        | `report-failure.yml`      | Called by `build.yml` when a run on `release` or `pre-release` fails       | Posts the failed jobs to Telegram                                                                                       |
| GitHub release        | `github-release.yml`      | Called by `build.yml` on `release`                                         | Publishes the GitHub release as a pre-release (not latest) with the APKs, Windows and Linux files                       |
| Telegram              | `telegram.yml`            | Called by `build.yml`                                                      | Posts the build files to the Telegram channel                                                                           |

Repository housekeeping outside Actions: `.github/dependabot.yml` (monthly
npm updates, no major bumps), `.github/stale.yml` (issues go stale after 60
days, close 7 days later; `discussion` and `security` are exempt) and
`.github/config.yml` (required headers in issue reports).

## Release flow

```mermaid
flowchart TD
    A[Release a New Version<br/>manual, bump patch/minor/major] -->|commit version to release| B
    A -->|gh workflow run build.yml publish=true| B[build.yml]
    P[Push to release] --> B
    B --> V{plan: new version above the newest release,<br/>build number above every published build?}
    V -- no --> N[nothing is built]
    V -- yes --> L{lock pins newest DXcore?}
    L -- no --> PR[dxcore-lock: open/refresh PR<br/>'ci: pin DXcore rX.Y.Z' into this branch<br/>nothing is built, nothing tagged]
    PR -->|merge = push of the same version| B
    L -- yes --> T[tag the version] --> AND[android] & IOS[ios] & MAC[macos] & WIN[windows] & WS[windows-store] & LIN[linux] & SNAP[snap]
    AND & IOS & MAC & WIN & WS & LIN & SNAP --> PUB[one upload job per destination]
```

1. Run **Release a New Version** on the `release` branch and pick
   `patch`, `minor` or `major`. It refuses any other branch. It raises the
   semantic version, always adds 1 to the build number (Play needs a higher
   `versionCode` every time), commits `🚀 Build & Release | Defyx v<version>`
   to `release`, and dispatches `build.yml` with `publish=true`. The dispatch
   is needed because a push made with `GITHUB_TOKEN` starts no workflow.
2. `build.yml` runs. Its first job, `plan`, decides whether anything is
   built at all: the version rules below, then the DXcore lock (see
   [DXcore lock](#dxcore-lock)).
3. The `version` job reads the version from `pubspec.yaml` (without `+build`)
   and checks whether tag `v<version>` already exists. A new tag means a new
   release.
4. All platform builds run in parallel.
5. `release` and `release-to-telegram` collect the artifacts and publish.

### When does it publish?

`build.yml` takes one input, `publish` (default off). On a push to `release`
it behaves as if `publish` were on.

| Job                     | Runs when                              | Publishes when                                                                                                                                                             |
| ----------------------- | -------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| android, windows, linux | lock is current                        | never themselves; they only produce artifacts                                                                                                                              |
| ios, macos              | lock is current                        | `publish` (or push) **and** the version tag is new → TestFlight                                                                                                            |
| windows-store           | lock is current                        | `publish` (or push) **and** the version tag is new → Partner Center                                                                                                        |
| snap                    | lock is current                        | never itself; `snap-store` uploads it: `candidate` from `release`, `beta` from `pre-release`. Moving it on to `stable` is done in the Snapcraft dashboard                  |
| release                 | `publish` (or push)                    | new tag → tag, GitHub release published as a pre-release (not latest), Play internal release (live). Existing tag → replaces the pre-release's assets until it is promoted |
| release-to-telegram     | `publish` (or push) **and** tag is new | always, when it runs                                                                                                                                                       |

Running `build.yml` manually with `publish` off is a build-only check: every
platform builds and uploads artifacts to the run, nothing leaves GitHub.

`.github/scripts/plan_release.sh` (the `plan` job) decides. On `release`
and `pre-release` alike, something new (nothing tagged at the commit yet)
publishes only when, checked in this order and before anything is tagged:

1. its version (`X.Y.Z`) is above the newest release tag;
2. its build number (`+N`) is above the build of the newest release tag and
   of the newest pre-release tag. Google Play and TestFlight refuse a build
   number they have seen, and the two tracks share them;
3. `.github/dxcore.lock` pins the newest DXcore that branch takes (see
   [DXcore lock](#dxcore-lock)). If it doesn't, the
   `dxcore-lock` job opens a pull request pinning it into that branch (see
   [DXcore lock](#dxcore-lock)).

A push that fails one builds nothing, and the run's summary says which. A
commit that already has its tag (a re-run) publishes again without these
checks. Run workflow builds any branch, from the pinned lock; with
`publish` ticked it also publishes from `release` or `pre-release`, under
the same rules. Use a manual run with `publish` off to check a branch
before merging.

### Pre-release track

The `pre-release` branch puts a build in testers' hands before it reaches
`release`. A push there publishes under the rules above; its version must
also not be released yet (tag `vX.Y.Z` doesn't exist).

The `plan` job then tags `vX.Y.Z-pre.<n>` at the commit (`n` counts up per
version) and the run publishes to:

| Destination | As                                                                                                                                                                                           |
| ----------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Google Play | `internal` (phone) and `tv:internal`, rolled out live (`status: completed`), as on `release`, also while Play reviews a production release (a warning says Play may start that review again) |
| TestFlight  | iOS and macOS builds, for testers; nothing is submitted for review                                                                                                                           |
| Snap Store  | the `beta` channel (`snap install defyx-vpn --beta`)                                                                                                                                         |
| Telegram    | the usual post, with the version as `vX.Y.Z-pre.<n> (pre-release for testers)`                                                                                                               |

Neither GitHub releases nor the Microsoft Store get a pre-release. A push that doesn't qualify
builds nothing and publishes nothing; the run's summary says which rule
held it back. Run workflow on `pre-release` still builds such a commit, so
a build can be had on demand. To publish the next pre-release, run
**Release a New Version** on `pre-release` with bump `build` (or `patch`,
`minor`, `major` once the version has been released). When a release made
on `release` is newer than `pre-release`'s version, it raises from that
release instead (6.6.1 with `patch` after v6.6.2 gives 6.6.3), and `build`
asks for a bigger bump. It raises the `+N`
past every published build, pushes to `pre-release` and starts `build.yml`
with `publish` ticked. Raising it by hand and pushing works too.

Re-runs work as on `release`: a commit that already has a pre-release tag
publishes again under that tag, and Run workflow on `pre-release` with
`publish` ticked and `from-run` sends an earlier run's files.

On `release`, a push held by the version rules builds nothing and Run
workflow with `publish` fails. **Release a New Version** counts on from the
newest published build number, so it never collides.

Once testers are happy, a pre-release becomes a release:

1. Merge `pre-release` into `release`. The one conflict is the `version:`
   line of `pubspec.yaml`: keep release's. The push builds nothing, because
   release's version is already tagged.
2. Run **Release a New Version** on `release` with the bump the version
   needs, for example `minor` for 6.2.1+354 → 6.3.0+356 after
   v6.3.0-pre.1 (build 355). Merging its pull request publishes the release.
3. Merge `release` into `dev`.

## Promoting a release to the stores

`promote.yml` moves a release that `build.yml` has built to the stores' users.
It is started from the admin panel or by hand, always on `main`, and builds
nothing:

| Destination             | What it does                                                                                                                                                                                                           |
| ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `play_phone`, `play_tv` | Puts the build on a Play track, both in one submission. The share is the phone's; TV goes to everyone                                                                                                                  |
| `ios`, `macos`          | Creates the App Store version from the TestFlight build and submits it for review                                                                                                                                      |
| `microsoft`             | Runs `build.yml` with `from-run` and `only: microsoft-store`. The run's artifacts must not have expired                                                                                                                |
| `github`                | Makes the GitHub pre-release the latest release, only when every file the apps update themselves from is uploaded with its SHA-256 (`self_update_files.mjs`): defyxAPI offers the latest release to every GitHub build |

`action` is `status` (changes nothing), `promote`, `rollout` or `halt`. Every
run leaves `store-status.json`. Repeating one is safe. Play changes are sent
with `changesInReviewBehavior=ERROR_IF_IN_REVIEW`, so they never cancel a
review. `build.yml` checks for one before it uploads to the testers: a
release then waits (re-run its Play jobs once the review is done), a
pre-release goes to its testers anyway with a warning, since Play may start
that review again (`review_guard.mjs`).

The scripts and their tests are in `.github/scripts/stores`. Inputs, logs and
results are public: versions, tracks, states and notes only.

## DXcore lock

The VPN core (DXcore) comes as prebuilt release assets from the private repo
`UnboundTechCo/DXcore-private`. `.github/dxcore.lock` pins one release tag
and the SHA-256 of each asset:

```
tag=r6.4.5
DXcore-android.zip=<sha256>
DXcore-ios.zip=<sha256>
DXcore-linux.zip=<sha256>
DXcore-windows.zip=<sha256>
DXcore-macos.zip=<sha256>   # optional
```

Each branch takes its own DXcore:

- `pre-release` takes the newest DXcore release or pre-release. DXcore
  publishes a pre-release, `rX.Y.Z-pre.N`, for every push to its own
  `pre-release` branch, so testers get a new core first. A release counts as
  newer than the pre-releases of its own version: `r7.1.1` after
  `r7.1.1-pre.3`.
- `release` takes the newest DXcore release (`rX.Y.Z`) only, never a
  pre-release. When a pre-release is promoted with a DXcore pre-release in
  its lock, release opens a pull request pinning that version's DXcore
  release; if DXcore hasn't released it yet, the run fails and says so,
  rather than pin an older core than testers had.

Never edit it by hand. Two ways to change it:

- **Update DXcore lock** (`update-dxcore-lock.yml`). It pins into one
  branch, `into`: `pre-release` (the default) or `release`. It checks out
  that branch and compares its lock with the newest DXcore that branch
  takes:
  - same tag and all four required hashes present → `build=true`, nothing
    to do;
  - a newer release → runs `scripts/update_dxcore_lock.sh`, pushes branch
    `dxcore-lock/<tag>-into-<into>`, opens (or updates) a PR into that
    branch with a compare link, and returns `build=false`;
  - any error → the run fails.

  Run it by hand (Actions → Update DXcore lock → Run workflow, pick `into`)
  to bring a new core in. The usual way is `pre-release`: testers get the
  core first, and `release` gets it when `pre-release` is promoted. Pick
  `release` to pin there directly.

  `build.yml` calls it on its own when a push to `release` or `pre-release`
  would publish a new version but the lock there is old (`plan` output
  `pin`). That push builds nothing and tags nothing, so merging the PR
  pushes the same version with the new core, which then publishes. Pushes
  that wouldn't publish anyway (merging `dev`, a DXcore pin) don't check the
  lock and open no PR.

  This keeps a core update a reviewed change (audit item APP-04). Runs are
  serialised per branch by the `update-dxcore-lock-<into>` concurrency
  group.

- **Locally**: `GITHUB_TOKEN=<token that reads DXcore-private> scripts/update_dxcore_lock.sh r6.4.5`.
  It downloads every asset, checks them against the release's `SHA256SUMS`
  when published, and writes the lock. The four non-macOS assets must exist;
  `DXcore-macos.zip` is pinned only if the release has it.

Every platform build fetches its asset with the `fetch-dxcore` action, which
downloads the pinned tag's asset and fails unless its SHA-256 matches the
lock.

## Shared composite actions

Under `.github/actions`:

- **`get-version`**: prints the version from `pubspec.yaml` without the
  build number (`get_version.py`). Used for tags, file names and the MSIX
  version.
- **`fetch-dxcore`**: downloads and verifies one DXcore asset (above).
- **`create-env`**: writes `.env` from repository secrets and variables
  (`writer.js`). Windows gets the public values plus only the desktop
  Firebase keys; every other platform also gets the AdMob and mobile Firebase
  keys.
  <<<<<<< HEAD
  The secrets reach `writer.js` through temporary files, because together
  they are over Linux's 128 KB limit for one environment variable.
  =======
- **`linux-flutter-setup`**: Flutter, `.env`, DXcore and the apt packages
  of a Linux build, with `appBuildType` set to the given build type. Shared by
  `linux.yml` (`github`) and `snap.yml` (`snapStore`).
  > > > > > > > release
- **`apple-signing`**: imports the Apple Distribution certificate (and, for
  macOS, the Mac Installer certificate) into a temporary keychain, installs
  the App Store provisioning profiles for the app, the PacketTunnel extension
  and the DefyxControls extension, and switches iOS to manual signing with an
  `ExportOptions.plist`. The Xcode projects in git stay on automatic signing
  for local builds.

## Platform builds

All builds use Flutter **3.47.6** (stable). Actions are pinned to commit
SHAs.

### Android (`android.yml`, ubuntu-24.04)

Two parallel jobs with the same setup: JDK 17, NDK 29.0.13846066 forced
through `android/local.properties`, a full cache wipe, DXcore unpacked into
`android/app/libs`, `.env`, and the release keystore decoded from secrets.
Both build through `scripts/build_release.sh` (see
[Local build script](#local-build-script)).

| Job          | Output                                    | Artifact                                      |
| ------------ | ----------------------------------------- | --------------------------------------------- |
| `googleplay` | `app-release.aab`, `app-tv-release.aab`   | `android-googleplay`, `android-googleplay-tv` |
| `github`     | APKs renamed `DefyxVPN-Android-<abi>.apk` | `android-github`                              |

Both attest build provenance.

### iOS (`ios.yml`, macos-26)

Checks the required secrets first (App Store Connect keys only when
publishing), unpacks `IosDXcore.xcframework` into `ios/`, sets up signing,
builds the IPA through `build_release.sh` (App Store), attests it and uploads
`ios-release` and `ios-dsyms`. With `publish`, uploads to TestFlight without
waiting for processing.

### macOS (`macos.yml`, macos-26)

Same pattern, producing a signed `.pkg` (artifacts `macos-release`,
`macos-dsyms`). After unpacking `MacDXcore.xcframework` it checks that the
core's minimum macOS (`minos`) is not newer than the app's single
`MACOSX_DEPLOYMENT_TARGET` (the Controls extension, which needs macOS 26 and
does not link the core, is ignored). If it is, the build fails and tells you
to rebuild DXcore with `MACOS_MIN_VERSION`. TestFlight upload uses `altool`.

### Windows, GitHub build (`windows.yml`, windows-2022)

Sets `appBuildType = 'github'` in `lib/core/config/global_vars.dart` (otherwise the
update button points to the store and analytics report the channel as
`other`), runs `flutter build windows --release`, then produces:

- `DefyxVPN-Windows-Portable-x64.zip`
- `DefyxVPN-Windows-Installer-x64.exe`, built with Inno Setup from
  `windows/installer/defyx_vpn.iss`, bundling the VC++ redistributable
  downloaded at build time.

Artifact: `windows-release`. No provenance attestation.

### Windows Store (`windows-store.yml`, windows-2022)

Sets `appBuildType = 'microsoftStore'`, builds, and packages
`DefyxVPN-Windows-Store-x64.msix` with `msix:build` / `msix:pack` at version
`<version>.0`. Between the two it patches `AppxManifest.xml` to turn off
MSIX registry and file-system write virtualisation, so the system-proxy
writes to `HKCU\...\Internet Settings` reach the real hive. It fails if the
packaged version does not match `pubspec.yaml`. Artifact: `windows-store`.

With `publish`, it submits to Partner Center (`msstore publish`, app ID
`9N0QTBZZ4KX4`, 45-minute timeout). The submission is committed, which sends
it to certification; whether it goes live straight after follows the
publishing-hold option copied from the last published submission.

### Linux (`linux.yml`, ubuntu-24.04)

Uses `linux-flutter-setup` with `appBuildType = 'github'` (plus `rpm`,
`libfuse2` and `plocate`), installs `appimagetool`, then runs **fastforge 0.6.12**
(`release --name=production`). Before running it patches three bugs in
fastforge's dependencies in the pub cache: lost shell output in
`unified_distributor`, stack traces in the AppImage maker, and the RPM
`%install` working directory. Outputs are renamed `DefyxVPN-Linux.AppImage`,
`.deb` and `.rpm`. Artifact: `linux-release`. No provenance attestation.

### Snap (`snap.yml`, ubuntu-24.04)

Uses `linux-flutter-setup` with `appBuildType = 'snapStore'`, runs
`flutter build linux --release` and packs that bundle with
`snapcore/action-build` (`snap/snapcraft.yaml`: core24, GNOME extension,
strict confinement). The `snapStore` build type has no in-app updater, as
the store updates the app, and its usage count goes out as channel `other`.
In the sandbox the system proxy is set through `gsettings` only (GNOME); the
KDE, XFCE, systemd and Firefox steps of `proxy_manager.cpp` don't reach the
host. Artifact: `snap-store` (`DefyxVPN-Linux.snap`), with provenance
attestation.

## Publishing

### `release.yml`

- **New tag**: creates and pushes `v<version>`, writes the body from
  `.github/release_message.md`, creates the GitHub release as a **pre-release** (not latest; promote it by hand) with the
  Android APKs, Windows and Linux files, and uploads the phone AAB to Play
  track `internal` and the TV AAB to `tv:internal`, both rolled out live to testers (package
  `de.unboundtech.defyxvpn`).
- **Existing tag**: deletes every asset of that release and uploads the
  Android APKs and Windows files again. It fails if the release has no
  assets. Play is not touched.

iOS and macOS are not part of it; their TestFlight uploads happen inside
`ios.yml` and `macos.yml`, which have the macOS runner they need.

### `snap-store.yml`

Uploads the `snap-store` artifact with `snapcore/action-publish` and
releases it to the channel `build.yml` gives. Without the
`SNAPCRAFT_STORE_CREDENTIALS` secret it only warns, so runs stay green
until the store account is set up.

### `telegram.yml`

Posts a version message to the Telegram chat, then sends every Android,
Windows and Linux file. Files over 50 MB are zipped; if the zip is still too
large the file is skipped.

## Secrets and variables

Every secret, variable and `.env` key (what it is for, which workflow reads
it, what breaks without it, when it expires) is in
[ENV_AND_SECRETS.md](ENV_AND_SECRETS.md).

## Local build script

`scripts/build_release.sh` is the same entry point CI uses for Android, iOS
and macOS. It is interactive; CI feeds the answers on stdin:

1. Environment: `1` Test, `2` Production (sets `IS_TEST_MODE` in `.env`).
2. Platform: `1` iOS TestFlight, `2` iOS App Store, `3` Android Google Play,
   `4` Android GitHub, `5` Windows Store, `6` Windows GitHub, `7` macOS
   TestFlight, `8` macOS App Store, `9` exit.
3. Version: `1` major, `2` minor, `3` patch, `4` keep.

CI always answers Production and keep version, e.g. `2 / 3 / 4` for the Play
AAB. The script validates `.env`, writes the real AdMob app IDs and Firebase
config into the native projects for the build, sets `appBuildType`, and
restores the placeholders afterwards, also when the build fails. Platform
steps live in `scripts/platform/*.sh`, shared helpers in `scripts/setup/`.

Other scripts:

- `scripts/run.sh`: run the app locally with the same `.env` and Firebase
  injection.
- `scripts/build-and-run.sh`: builds DXcore from a sibling `../DXcore-private`
  checkout, copies the framework in, then runs the app.
- `scripts/update_dxcore_lock.sh`: see [DXcore lock](#dxcore-lock).
- `scripts/prepare_firebase_builtin_kotlin.sh`: patches the Android Gradle
  scripts of the Firebase, Google Mobile Ads and WebView plugins in the pub
  cache so they use the built-in Kotlin plugin. `build_release.sh` runs it
  first.
- `scripts/find_hardcoded_strings.sh`: finds UI strings not yet in l10n.
- `Makefile` (`make build-ios`): clean and `flutter build ipa`, for local use.

## Known gaps

Things the pipeline does today that are worth knowing before relying on it:

- No tests or `flutter analyze` run in CI, and nothing runs on pull requests.
- `release.yml` re-uploads Android and Windows files when the tag exists,
  but not the Linux files, so a rebuild of an existing version leaves the
  GitHub pre-release without Linux assets.
- The Telegram message lists Android, Windows and Linux only; iOS and macOS
  builds are not sent there.
- Windows (GitHub) and Linux artifacts get no build-provenance attestation;
  the other platforms do.
- The lock check counts four required hashes; a missing macOS hash does not
  stop the build, only the macOS job fails when it fetches its core.
