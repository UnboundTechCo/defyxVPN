# Pipelines

How DefyxVPN is built, signed and published: the GitHub Actions workflows in
`.github/workflows`, the composite actions they share, and the local scripts
they call. Everything here runs on GitHub-hosted runners; there is no other
CI.

## At a glance

| Workflow | File | Trigger | What it does |
| --- | --- | --- | --- |
| Release a New Version | `release-new-version.yml` | Manual, on `release` or `pre-release` | Bumps `pubspec.yaml`; on `release` opens a pull request, on `pre-release` pushes and starts `build.yml` with publish on |
| Build (orchestrator) | `build.yml` | Push to `release` or `pre-release`, or manual | Checks the DXcore lock, builds every platform, publishes (pre-releases to testers only) |
| Test | `test.yml` | Every pull request, and every push except to `release` | Checks generated code, the release scripts, the 200-line limit, the layer rules, the analyzer, the tests and formatting |
| Update DXcore lock | `update-dxcore-lock.yml` | Called by `build.yml`, or manual (pick `into`: `pre-release` or `release`) | Pins the newest DXcore that branch takes (on `pre-release` pre-releases too) through a pull request into it |
| Android | `android.yml` | Called by `build.yml` | Play AABs (phone + TV) and GitHub APKs |
| iOS | `ios.yml` | Called by `build.yml` | Signed IPA |
| macOS | `macos.yml` | Called by `build.yml` | Signed `.pkg` |
| Windows (GitHub) | `windows.yml` | Called by `build.yml` | Portable zip and Inno Setup installer |
| Windows Store | `windows-store.yml` | Called by `build.yml` | MSIX |
| Linux | `linux.yml` | Called by `build.yml` | AppImage, `.deb`, `.rpm` via fastforge |
| Snap | `snap.yml` | Called by `build.yml` | Snap Store package (`snap/snapcraft.yaml`) |
| Snap Store | `snap-store.yml` | Called by `build.yml` when it publishes | Uploads the snap: pre-releases to `beta`, releases to `candidate` |
| TestFlight | `testflight.yml` | Called by `build.yml` when it publishes, once for iOS and once for macOS | Uploads the IPA or `.pkg` to TestFlight |
| Report failure | `report-failure.yml` | Called by `build.yml` when a run on `release` or `pre-release` fails | Posts the failed jobs to Telegram |
| GitHub release | `github-release.yml` | Called by `build.yml` when it publishes | Puts the APKs, Windows and Linux files on the GitHub release: published as a pre-release (not latest) on `release`, a draft on `pre-release` |
| Promote a release | `promote.yml` | Manual or from the admin panel, on `main` | Moves a finished build to beta testers and to the stores' users |
| Telegram | `telegram.yml` | Called by `build.yml` | Posts the build files to the Telegram channel |

Repository housekeeping outside Actions: `.github/dependabot.yml` (monthly
npm updates, no major bumps), `.github/stale.yml` (issues go stale after 60
days, close 7 days later; `discussion` and `security` are exempt) and
`.github/config.yml` (required headers in issue reports).

## Release flow

```mermaid
flowchart TD
    A[Release a New Version<br/>manual, on release] -->|opens a pull request<br/>with the new version| R[merge it]
    R -->|push to release| B[build.yml]
    B --> V{plan: new version above the newest release,<br/>build number above every published build?}
    V -- no --> N[nothing is built]
    V -- yes --> L{lock pins newest DXcore?}
    L -- no --> PR[dxcore-lock: open/refresh PR<br/>'ci: pin DXcore rX.Y.Z' into this branch<br/>nothing is built, nothing tagged]
    PR -->|merge = push of the same version| B
    L -- yes --> T[tag the version] --> AND[android] & IOS[ios] & MAC[macos] & WIN[windows] & WS[windows-store] & LIN[linux] & SNAP[snap]
    AND & IOS & MAC & WIN & WS & LIN & SNAP --> PUB[one upload job per destination]
```

1. Run **Release a New Version** on the `release` branch and pick `patch`,
   `minor` or `major`. It raises the version and the build number (Play needs
   a higher `versionCode` every time) and opens a pull request into `release`,
   titled `🚀 Build & Release | Defyx v<version>`. On `pre-release` it works
   differently, see [Pre-release track](#pre-release-track). To skip versions,
   type one (`X.Y.Z`) under `version` instead: it has to be above the newest
   release. The build number still counts on by itself.
2. Merge the pull request. That push starts `build.yml`.
3. Its first job, `plan`, decides whether anything is built at all: the
   version rules below, then the DXcore lock (see
   [DXcore lock](#dxcore-lock)). It tags `v<version>` at the commit before
   anything is built.
4. All platform builds run in parallel. They only build.
5. Each destination has an upload job of its own, which waits only for the
   build it ships: `github-release`, `google-play` (phone, then TV),
   `testflight-ios`, `testflight-macos`, `snap-store` and `telegram`.
6. Testers have the release now. [Promoting](#promoting-a-release-to-the-stores)
   it brings it to everyone, and to the Microsoft Store.

**An upload failed?** Choose "Re-run failed jobs" in the run: it sends the
same files again. Avoid "Re-run all jobs", because Play and TestFlight refuse
a build number they already have.

### When does it publish?

By hand, `build.yml` takes three inputs: `publish` (default off), `from-run`
(send an earlier run's files instead of building) and `only` (one
destination). On a push to `release` or `pre-release` it behaves as if
`publish` were on.

The build jobs (android, ios, macos, windows, windows-store, linux, snap) run
when `plan` says so, and publish nothing. These jobs publish, when `plan`
allows it and the build they ship succeeded:

| Job | From `release` | From `pre-release` |
| --- | --- | --- |
| github-release | a GitHub pre-release, not latest | a draft |
| google-play | `internal`, then `tv:internal`, live for testers | the same |
| testflight-ios, testflight-macos | TestFlight | TestFlight |
| snap-store | `candidate` | `beta` |
| telegram | a post with the files | the same, marked as a pre-release |
| microsoft-store | only when asked for, which `promote.yml` does | never |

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

| Destination | As |
| --- | --- |
| Google Play | `internal` (phone) and `tv:internal`, rolled out live (`status: completed`), as on `release`, also while Play reviews a production release (a warning says Play may start that review again) |
| TestFlight | iOS and macOS builds, for testers; nothing is submitted for review |
| Snap Store | the `beta` channel (`snap install defyx-vpn --beta`) |
| Telegram | the usual post, with the version as `vX.Y.Z-pre.<n> (pre-release for testers)` |
| GitHub release | a draft with the APKs, Windows and Linux files, which only the team sees. It keeps the files, as a run's own are deleted after a day |

The Microsoft Store gets no pre-release. The Releases page of the admin
panel sends a pre-release on to the beta testers and publishes its draft
(see "Promoting a release to the stores"). A push that doesn't qualify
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

| Destination | What it does |
| --- | --- |
| `play_phone`, `play_tv` | Puts the build on a Play track, both in one submission. The share is the phone's; TV goes to everyone |
| `ios`, `macos` | Creates the App Store version from the TestFlight build and submits it for review |
| `microsoft` | Runs `build.yml` with `from-run` and `only: microsoft-store`. The run's artifacts must not have expired |
| `play_phone_beta`, `play_tv_beta` | Puts the build on Play's open testing track (`beta`, `tv:beta`), for all its testers. TV is a destination of its own because its review takes long, and Play accepts nothing else while it reviews |
| `testflight_ios`, `testflight_macos` | Writes "What to Test", submits the TestFlight build to Apple's beta review if it needs one, and offers it to every external group. At least one must exist in App Store Connect. Apple reviews one build of each version at a time, so `vX.Y.Z-pre.2` can't be sent while `vX.Y.Z-pre.1` is in review |
| `github_beta` | For a pre-release only, after the stores: publishes its draft as a GitHub pre-release, never as the latest release |
| `github` | Makes the GitHub pre-release the latest release, only when every file the apps update themselves from is uploaded with its SHA-256 (`self_update_files.mjs`): defyxAPI offers the latest release to every GitHub build |

A release (`vX.Y.Z`, its commit on the `release` branch) can be promoted to
the beta destinations and on to production. A pre-release (`vX.Y.Z-pre.N`, on
the `pre-release` branch) goes to the beta destinations only, never to
production (`promotion_rules.mjs`).

`action` is `status` (changes nothing), `promote`, `rollout`, `halt` or `withdraw`. Every
run leaves `store-status.json`. Repeating one is safe: `promote` skips a store
that already has the build in review or live. When a store accepts a change
but its state can't be read afterwards, the run warns instead of failing. Reads are repeated after a
temporary store error (429 or 5xx, and 403 from Google Play, which can refuse a
read it allows seconds later), changes never. After an upload or a promotion
Google Play can refuse reads for minutes, so `promote`, `rollout` and `halt` wait up
to 25 minutes before they send their change (`play_upload_wait.mjs`); a `status` run
doesn't, and neither does the look at the state afterwards. A `status` run that
Google Play refuses this way only warns, and the panel keeps the last state it knew. When the first look at Google Play
fails, nothing is sent, and the run fails unless the build turns out to be
there already. Play changes are sent
with `changesInReviewBehavior=ERROR_IF_IN_REVIEW`, so they never cancel a
review. `build.yml` checks for one before it uploads to the testers: a
release then waits (re-run its Play jobs once the review is done, or use
`restart-review` below), a
pre-release goes to its testers anyway with a warning, since Play may start
that review again (`review_guard.mjs`).

`withdraw` cancels the App Store review of this version (`ios`, `macos`) and
sends nothing in its place (`apple_withdraw.mjs`). The version stays in App
Store Connect and can be promoted again, but its review then starts over. The
other stores refuse it and say where to do it: Google Play's API can only cancel
a review by sending the changes again, so there it takes Play Console
(Publishing overview, Changes in review, Remove changes); TestFlight could only
expire the build for good; Microsoft's certification is cancelled in Partner
Center.

`replace_review` (off by default) cancels a review in progress so that this
version takes its place; the review then starts over, it is never skipped. On
Google Play that is the app's one review: phone, TV and testing changes in it
are reviewed again together with this one. On the App Store it withdraws the
other version of that platform (`apple_withdraw.mjs`), but not an approved
one, a newer one or a review with other items. On TestFlight it expires the
older build of the same version and platform that is in review
(`testflight_review.mjs`), since Apple has no other way to end a beta review:
nobody can install that build again, the team's own testers included. It
changes nothing for the other destinations.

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
  - a newer build → runs `scripts/update_dxcore_lock.sh`, pushes branch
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
  The secrets reach `writer.js` through temporary files, because together
  they are over Linux's 128 KB limit for one environment variable.
- **`linux-flutter-setup`**: Flutter, `.env`, DXcore and the apt packages
  of a Linux build, with `appBuildType` set to the given build type. Shared by
  `linux.yml` (`github`) and `snap.yml` (`snapStore`).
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

| Job | Output | Artifact |
| --- | --- | --- |
| `googleplay` | `app-release.aab`, `app-tv-release.aab` | `android-googleplay`, `android-googleplay-tv` |
| `github` | APKs renamed `DefyxVPN-Android-<abi>.apk` | `android-github` |

Both attest build provenance.

### iOS (`ios.yml`, macos-26)

Checks the required secrets first, unpacks `IosDXcore.xcframework` into `ios/`, sets up signing,
builds the IPA through `build_release.sh` (App Store), attests it and uploads
`ios-release` and `ios-dsyms`. The upload is a job of its own, see
[`testflight.yml`](#testflightyml).

### macOS (`macos.yml`, macos-26)

Same pattern, producing a signed `.pkg` (artifacts `macos-release`,
`macos-dsyms`). After unpacking `MacDXcore.xcframework` it checks that the
core's minimum macOS (`minos`) is not newer than the app's single
`MACOSX_DEPLOYMENT_TARGET` (the Controls extension, which needs macOS 26 and
does not link the core, is ignored). If it is, the build fails and tells you
to rebuild DXcore with `MACOS_MIN_VERSION`.

### Windows, GitHub build (`windows.yml`, windows-2022)

Sets `appBuildType = 'github'` in `lib/core/config/global_vars.dart` (otherwise the
update button points to the store and analytics report the channel as
`other`), runs `flutter build windows --release` and smoke-tests the result
(`windows/test/smoke_test.ps1`): a new Windows user with a Cyrillic name
starts it, offline, and closes it as an update would. A failed check fails
the job. Then it produces:

- `DefyxVPN-Windows-Portable-x64.zip`
- `DefyxVPN-Windows-Installer-x64.exe`, built with Inno Setup from
  `windows/installer/defyx_vpn.iss`, bundling the VC++ redistributable
  downloaded at build time.

Artifact: `windows-release`. No provenance attestation.

### Windows Store (`windows-store.yml`, windows-2022)

Sets `appBuildType = 'microsoftStore'`, builds, runs the smoke test of the
GitHub build, and packages
`DefyxVPN-Windows-Store-x64.msix` with `msix:build` / `msix:pack` at version
`<version>.0`. Between the two it patches `AppxManifest.xml` to turn off
MSIX registry and file-system write virtualisation, so the system-proxy
writes to `HKCU\...\Internet Settings` reach the real hive. It fails if the
packaged version does not match `pubspec.yaml`. Artifact: `windows-store`.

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

Each destination is a job of `build.yml`. `google-play` and `microsoft-store`
are written there; the others call a workflow of their own.

### `github-release.yml`

Puts the Android APKs and the Windows and Linux files on the GitHub release of
the tag that `plan` made. It creates the release as a draft with the text of
`.github/release_message.md`, uploads the files, and then publishes it as a
**pre-release** that isn't marked latest. A build from `pre-release` stays a
draft.

A re-run replaces the files. Once the release has been promoted to a full
release, its files are left as they are, with a warning.

Its *What's Changed* section starts with a placeholder. Promoting the release
(`github`, or `github_beta` for a pre-release) puts the notes that
`promote.yml` was given in its place: the English lines, then the Persian ones
right to left (`release_body.mjs`). Promoting again replaces them.

### Google Play (job `google-play`)

Uploads the phone AAB to the track `internal`, then the TV AAB to
`tv:internal`, both live for testers (package `de.unboundtech.defyxvpn`). One
at a time, because Play refuses a change while another one is made. It checks
for a review in progress first, and tries a failed upload once more after two
minutes.

The TV app's review takes long and holds every release meanwhile. To upload
without waiting for it, use Run workflow on `release` with `publish` and
`restart-review` ticked, `from-run` set to the run that built the release, and
`google-play` under `only`. Play then cancels that review and sends the same
changes in again, so it starts over; users keep the version they have. To drop
the reviewed release instead, remove it in Play Console first.

### `testflight.yml`

Uploads the IPA or the `.pkg` to TestFlight, without waiting for Apple to
process it. The `.pkg` goes through `altool`, because the App Store Connect
API takes only an IPA.

### Microsoft Store (job `microsoft-store`)

Submits the MSIX to Partner Center (`msstore publish`, app ID `9N0QTBZZ4KX4`,
45-minute timeout). The submission is committed, which sends it to
certification. Whether it goes live straight after follows the
publishing-hold option copied from the last published submission. If somebody
started a submission in Partner Center by hand, delete it there first.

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

- The Telegram message lists Android, Windows and Linux only; iOS and macOS
  builds are not sent there.
- Windows (GitHub) and Linux artifacts get no build-provenance attestation;
  the other platforms do.
- The lock check counts four required hashes; a missing macOS hash does not
  stop the build, only the macOS job fails when it fetches its core.
