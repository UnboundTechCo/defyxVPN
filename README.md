<div align="center">

# Defyx VPN

**One tap to get online on unstable and censored networks.**

Defyx tries its connection methods by itself until one works.<br />
Free to use, with no account and no manual setup.

[![Latest release](https://img.shields.io/github/v/release/UnboundTechCo/defyxVPN?label=release&color=21ad86)](https://github.com/UnboundTechCo/defyxVPN/releases/latest)
[![Tests](https://github.com/UnboundTechCo/defyxVPN/actions/workflows/test.yml/badge.svg?branch=dev)](https://github.com/UnboundTechCo/defyxVPN/actions/workflows/test.yml?query=branch%3Adev)
[![Telegram channel](https://img.shields.io/badge/Telegram-@defyxvpn-26a5e4?logo=telegram&logoColor=white)](https://t.me/defyxvpn)

[Download](#download) · [Features](#features) · [Privacy](#privacy) · [Development](#development) · [Support](#support) · [License](#license)

<img src=".github/images/cover.jpg" alt="Defyx VPN: crafted for secure internet access, designed for everyone, everywhere" />

</div>

## Download

<a href="https://apps.apple.com/us/app/defyx/id6746811872"><img height="48" src=".github/images/download/apple-store.png" alt="Download on the App Store" /></a>
<a href="https://play.google.com/store/apps/details?id=de.unboundtech.defyxvpn"><img height="48" src=".github/images/download/google-play.png" alt="Get it on Google Play" /></a>
<a href="https://apps.microsoft.com/detail/9n0qtbzz4kx4?hl=en-us"><img height="48" src=".github/images/download/microsoft.png" alt="Get it from the Microsoft Store" /></a>
<a href="https://github.com/UnboundTechCo/defyxVPN/releases/latest"><img height="48" src=".github/images/download/github.png" alt="Download from GitHub Releases" /></a>

| Device | You need | Get it |
| --- | --- | --- |
| Android phone, tablet or TV | Android 7.0 or later | [Google Play](https://play.google.com/store/apps/details?id=de.unboundtech.defyxvpn) · APK: [ARM64](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Android-arm64-v8a.apk), [ARMv7](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Android-armeabi-v7a.apk), [x86-64](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Android-x86_64.apk), [universal](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Android-universal.apk) |
| iPhone and iPad | iOS or iPadOS 15 or later | [App Store](https://apps.apple.com/us/app/defyx/id6746811872?platform=iphone) |
| Mac | macOS 13 or later | [Mac App Store](https://apps.apple.com/us/app/defyx/id6746811872?platform=mac) |
| Windows PC | 64-bit Windows 10 (version 1809) or later | [Microsoft Store](https://apps.microsoft.com/detail/9n0qtbzz4kx4?hl=en-us) · [installer](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Windows-Installer-x64.exe) · [portable zip](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Windows-Portable-x64.zip) |
| Linux PC (preview) | 64-bit Ubuntu 24.04, Fedora 40, Debian 13 or later, with GTK 3 | [AppImage](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Linux.AppImage) · [.deb](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Linux.deb) · [.rpm](https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/DefyxVPN-Linux.rpm) |

**Which APK?** Most phones need ARM64, which is about 100 MB. The universal APK runs on every device but is almost three times as big.

**Stay safe:** get Defyx only from these links. A copy from another site or channel may have been changed. GitHub shows the SHA-256 of every file on the [release page](https://github.com/UnboundTechCo/defyxVPN/releases/latest), so you can check what you downloaded.

## Features

- **One tap to connect.** Defyx tries its connection methods, including WARP, Psiphon and Xray where available, one after another until one gets through.
- **Your order.** Turn methods on or off, and drag them into the order you want them tried.
- **Split tunneling.** Pick the apps, websites, IP ranges or countries that use the VPN, or the ones that skip it.
- **Kill switch.** If the connection breaks, traffic is held back instead of going out unprotected.
- **Speed test.** Measure download, upload, latency, jitter and packet loss, with or without the VPN.
- **Shortcuts.** Connect from the Quick Settings tile on Android, from Control Center on iPhone, iPad and Mac (iOS 18.2 or macOS 26 and later), or from the tray on Windows and Linux.
- **Desktop modes.** On Windows and Linux, run Defyx as a full VPN, as the system proxy or as a local proxy only.
- **Linux servers.** The `defyx` command line runs without a desktop: connect from scripts or over SSH, and manage methods, settings and Premium sign-in. See [linux/cli](linux/cli/README.md).
- **TV remote.** The Android TV app works with the remote's arrow keys.
- **Four languages.** English, Persian, Russian and Chinese.

### Free and Premium

Defyx is free and shows ads. **Defyx Premium** removes the ads and adds dedicated servers and a choice of location. The app shows how much data and time you have left, and lets you switch to another server in the same location. Premium plans have data, time and device limits.

### New in version 6.9

These came with version 6.9. If a store or the download page still offers you an older version, you get them with its next update.

- **Insights** checks that your IP address, location and DNS lookups are hidden, and shows your last 14 days of use. That history stays on your device.
- **Defyx Assistant** is an AI chat in the app that answers questions about Defyx.
- **Next config** moves you to another connection when the current one is slow or has stopped working.
- **Country split tunneling** opens your own country's sites without the VPN.
- **In-app updates** work for Google Play, the GitHub APKs, the Windows installer and the AppImage.

To try new versions before everyone else, join the [beta community on Telegram](https://t.me/+KuigyCHadIpiNDhi).

## Privacy

What the app sends, and where:

- **Connection settings.** When it starts and when you connect, the app fetches its settings from our servers. It also looks up your internet provider from your IP address, with services such as freeipapi.com and ip.sb.
- **Statistics and crash reports** go to Google Firebase, with your internet provider's name, the connection method and the country of the VPN exit. In the EU, the EEA, the UK and Switzerland they stay off until you allow them. Everywhere else you can turn them off in **Settings › Diagnostics & Experiments**.
- **Ads** in the Android and iOS apps come from Google AdMob.
- **Speed tests** run against Cloudflare.
- **An anonymous count,** once a day while you're connected, tells us how many people use Defyx: the platform, the app version, where you got the app and whether you share statistics. We keep no identifier, account or IP address from it.

While the VPN is connected, the app's own traffic goes through it too, apart from what sets up the VPN. The [Privacy Policy](https://unboundtech.de/defyx/privacy-policy) has the details.

## How it works

The app is written in Flutter. The part that gets past blocking is [DXcore](https://github.com/UnboundTechCo/DXcore), a separate, closed-source engine: with its methods in the open, censors could block them more easily. The app controls DXcore over platform channels.

## Development

The current code is on the [`dev`](https://github.com/UnboundTechCo/defyxVPN/tree/dev) branch. `main` gets it later.

DXcore's binaries aren't public, so you can't build a working app from this repository alone. The Dart code, its tests and the checks below run without them. You need Flutter 3.47.6, the version our CI uses.

```bash
git clone -b dev https://github.com/UnboundTechCo/defyxVPN.git
cd defyxVPN
cp .env.example .env   # has to exist; the placeholders are enough for the checks
flutter pub get
```

Run what CI runs on every pull request:

```bash
dart format --output=none --set-exit-if-changed lib test tool
dart run tool/check_file_length.dart
dart run tool/check_layers.dart
flutter analyze
flutter test
```

If you have DXcore and the real values for `.env`, `scripts/run.sh` starts the app and `scripts/build_release.sh` builds a release.

The code is organized by feature, with Riverpod for state:

```
lib/
  app/        the app shell: router, nav bar, start-up listeners
  core/       network, storage, telemetry, theme, TV support
  shared/     reusable widgets and layout
  features/   one folder per feature, split into
              domain/, data/, application/ and presentation/
```

Dependencies point one way: `app → features → core`, and `shared → core`.

Read more: [Architecture](https://github.com/UnboundTechCo/defyxVPN/blob/dev/docs/ARCHITECTURE.md) · [Builds and releases](https://github.com/UnboundTechCo/defyxVPN/blob/dev/docs/PIPELINES.md) · [`.env` and secrets](https://github.com/UnboundTechCo/defyxVPN/blob/dev/docs/ENV_AND_SECRETS.md) · [Crash reporting](https://github.com/UnboundTechCo/defyxVPN/blob/dev/docs/CRASH_REPORTING.md) · [App updates](https://github.com/UnboundTechCo/defyxVPN/blob/dev/docs/AUTO_UPDATE.md) · [Known problems and plans](https://github.com/UnboundTechCo/defyxVPN/blob/dev/docs/PLAN.md)

## Support

- **Account, connection or billing:** [Defyx Support](https://unboundtech.de/defyx/contact)
- **Bugs and ideas:** [GitHub Issues](https://github.com/UnboundTechCo/defyxVPN/issues)
- **Security problems:** please don't open a public issue. [Report them privately on GitHub](https://github.com/UnboundTechCo/defyxVPN/security/advisories/new) or write to [security@defyxvpn.com](mailto:security@defyxvpn.com).
- **Code changes:** [open an issue](https://github.com/UnboundTechCo/defyxVPN/issues) first, so we can agree on the change before you build it.
- **News:** [Telegram](https://t.me/defyxvpn) · [X](https://x.com/defyxvpn) · [Instagram](https://instagram.com/defyxvpn)

## License

The Defyx VPN client is open source under the [GNU General Public License, version 3](LICENSE) (GPL-3.0-only). You may use, change and share it, but if you publish your own version, you have to release its source code under the same license.

- **Your own version** needs its own name, icon and app ID, and has to say that it's modified. Passing it off as Defyx breaks the license, see [NOTICE](NOTICE).
- **Name and logo:** the license gives no right to use the names Defyx and DXcore or our logos.
- **Other terms:** to use the code in something that isn't GPL-3.0, ask us first at [legal@unboundtech.de](mailto:legal@unboundtech.de).
- **Earlier versions:** what we published under the MIT License stays under it, see [NOTICE](NOTICE).

[DXcore](https://github.com/UnboundTechCo/DXcore) is separate and closed source.

---

<div align="center">

[Privacy Policy](https://unboundtech.de/defyx/privacy-policy) · [Terms](https://unboundtech.de/defyx/terms-and-conditions)

Made with ❤️ by the UnboundTechCo Team

</div>
