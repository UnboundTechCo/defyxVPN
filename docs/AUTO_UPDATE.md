# Auto update

How Defyx updates itself on each platform, and the FlowLine field that
lets builds from outside a store download and install their own updates.

Code: `lib/features/app_update/`. Downloading and installing by itself works
from 6.9.2 on: the core of 6.9.0 leaves `downloads` out of what it hands to the
app, and older versions open the download page.

## When the app offers an update

FlowLine's `version`, `recommendedVersion` and `forceUpdate` decide whether
an update is required, recommended or just available, the same as before
(see `domain/update_version.dart`). A required update shows a dialog that
can't be closed. An optional one is offered at most every 3 days (once per
launch when recommended).

## What "Update now" does

| Build (`appBuildType`) | How it updates |
| --- | --- |
| Google Play (`googlePlay`, phone and TV) | Play In-App Updates: required = Play's immediate flow; optional = Play downloads in the background, then a toast offers **Restart**. If Play offers no in-app update on the device, the store page opens. |
| GitHub APK (`github`, Android) | The app downloads the APK named in FlowLine `downloads`, checks its SHA-256 and opens Android's installer. The first time, Android asks the user to allow installs from Defyx. Android installs it only if it is signed with the same key. |
| Windows installer (`github`, installed by Inno Setup) | The app downloads the installer, checks its SHA-256, disconnects the VPN, runs it silently as admin (`/VERYSILENT /RELAUNCH=1`) and quits; the installer starts the new version. |
| Linux AppImage (`github`, run as an AppImage) | The app downloads the AppImage, checks its SHA-256, disconnects the VPN, swaps the file in place and starts the new one. |
| macOS DMG (`github`, installed from the macOS DMG) | The app downloads the DMG, checks its SHA-256, and opens it. The user replaces the app from the mounted disk image. |
| App Store, TestFlight (iOS, macOS) | Opens the store page; Apple doesn't let apps install their own updates. |
| Microsoft Store | Opens the Store page; the Store updates the app itself. |
| Windows zip, Linux `.deb` / `.rpm` | Opens the GitHub download page; the app can't replace these itself. |
| Repackaged copy (Android, see [CRASH_REPORTING.md](CRASH_REPORTING.md#repackaged-copies)) | Opens the store or download page; Android refuses our file over an app someone else signed. |

An optional update only downloads after the user taps **Update now**, and
the dialog shows the download size first. A required one starts at once;
its button shows the progress. When anything in the app's own flow fails
(no FlowLine entry, GitHub unreachable, a hash that doesn't match, a file
it can't write), the download page opens instead.

The download goes through the tunnel while the VPN is connected (Dart HTTP
uses the local proxy then) and resumes after a cut. Files are kept in the app's support folder under `updates/`; older
ones are deleted.

## FlowLine: `downloads`

Keyed by store like `version`. Only `github` is read today. Additive: older
app versions ignore it.

Nobody writes it by hand. Every run of defyxAPI's builder (every 30 minutes)
reads GitHub's latest release, the same one `version.github` comes from,
and writes `downloads.github` into the `test` and `v5` APIs
(defyxAPI `helpers/selfUpdateDownloads.php`). There are no mirrors: every
file comes from the GitHub release. So the files appear once a release is
made latest, which the admin panel's "Promote to GitHub" does
(`.github/workflows/promote.yml`, destination `github`). That step refuses a
release that lacks any of the files below
(`.github/scripts/stores/self_update_files.mjs`).

```json
"downloads": {
  "github": {
    "version": "6.7.0",
    "files": {
      "android-arm64-v8a": {
        "urls": [
          "https://github.com/UnboundTechCo/defyxVPN/releases/download/v6.7.0/DefyxVPN-Android-arm64-v8a.apk"
        ],
        "sha256": "<64 lower-case hex digits>",
        "size": 41234567
      }
    }
  }
}
```

- `version` is the same as `version.github`; the app installs only a
  version newer than its own.
- `urls`: the file's GitHub release download. The app reads it as a list
  and only uses `https`; the builder writes one URL.
- `sha256` and `size` are GitHub's own digest and size of the file. A file
  that doesn't match is thrown away. A release file without a digest is
  left out.

| Key | Release file |
| --- | --- |
| `android-arm64-v8a` | `DefyxVPN-Android-arm64-v8a.apk` |
| `android-armeabi-v7a` | `DefyxVPN-Android-armeabi-v7a.apk` |
| `android-x86_64` | `DefyxVPN-Android-x86_64.apk` |
| `android-universal` | `DefyxVPN-Android-universal.apk` (used when no ABI matches) |
| `windows-x64-installer` | `DefyxVPN-Windows-Installer-x64.exe` |
| `linux-x64-appimage` | `DefyxVPN-Linux.AppImage` |
| `macos-arm64-dmg` | `DefyxVPN-macOS.dmg` |

A missing key just means that platform opens the download page.

## Build requirements

- **Android:** only the GitHub APKs may ask to install packages. They are
  built with `-P sideload=true` (`scripts/platform/android.sh`), which adds
  `REQUEST_INSTALL_PACKAGES` and a FileProvider from
  `android/app/src/sideload`. The Play bundles never get them.
- **Windows:** `windows/installer/defyx_vpn.iss` starts the app again after
  a silent install only when called with `/RELAUNCH=1`.

## Testing

- Play: only a build installed from Play runs the in-app flow; use internal
  app sharing or the internal track with a higher version available.
- GitHub builds: install a build older than the latest GitHub release
  (its FlowLine then lists the newer files) and check required, optional, a bad hash (falls back to the page), a cut
  download (resumes), and on Android the "allow installs" round trip.
