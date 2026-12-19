# Defyx VPN

Defyx VPN is an open-source Flutter client for unstable and restricted networks. Connect in one step and let Defyx try available connection methods automatically, with no manual VPN setup required.

![Cover](.github/images/cover.jpg)

## Features

- One-step connection and automatic selection from available connection methods
- Connection methods powered by [DXcore](https://github.com/UnboundTechCo/DXcore), including WARP, Psiphon, Xray and Outline where available
- Built-in speed test
- Free access and optional Defyx Premium. On supported builds, Premium lets you choose a VPN location, see remaining data and time, and switch to another server in the same location.

## Download

See the [official download page](https://unboundtech.de/defyx/download) for iPhone, iPad, macOS, Android, Android TV, Windows and Linux pre-release builds.

<a href="https://apps.apple.com/us/app/defyx/id6746811872?platform=iphone" target="_blank">
    <img height="60" src=".github/images/download/apple-store.png" alt="Download for iPhone and iPad on the App Store" />
</a>
<a href="https://play.google.com/store/apps/details?id=de.unboundtech.defyxvpn" target="_blank">
    <img height="60" src=".github/images/download/google-play.png" alt="Download from Google Play" />
</a>
<a href="https://apps.microsoft.com/detail/9n0qtbzz4kx4?hl=en-us">
    <img height="60" src=".github/images/download/microsoft.png" alt="Download from the Microsoft Store" />
</a>
<a href="https://github.com/UnboundTechCo/defyxVPN/releases">
    <img height="60" src=".github/images/download/github.png" alt="Browse GitHub releases" />
</a>

[Native Mac app on the App Store](https://apps.apple.com/us/app/defyx/id6746811872?platform=mac)

## Installation

### Prerequisites

- Flutter SDK 3.47.6 (the version CI uses; it ships Dart 3.13)
- Xcode for iOS/macOS development

### 🧑‍💻 How to Set Up

1. Create your `.env` from the template and fill in the values you need (it is bundled as an asset, so the file must exist even if the values are empty). Every key is explained in [docs/ENV_AND_SECRETS.md](docs/ENV_AND_SECRETS.md):

```bash
cp .env.example .env
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run the application:

```bash
flutter run
```

4. Check your change the way CI does:

```bash
flutter analyze
flutter test
dart run tool/check_file_length.dart
```

5. Build for iOS:

```bash
make build-ios
```

This will:

- Clean the Flutter build
- Clean pub cache
- Build the IPA file

## Usage

1. Launch the app
2. Select the connect button
3. Use the speed test feature to check your connection performance

## Technical Architecture

The app is built with Flutter and Dart, uses Riverpod for state management, and talks to the native connection engine ([DXcore](https://github.com/UnboundTechCo/DXcore)) over platform channels.

The code is organized by feature:

```
lib/
  app/        the app shell: router, nav bar, start-up listeners, UI ports
  core/       cross-cutting services: network, storage, telemetry, theme, TV
  shared/     reusable widgets and layout
  features/   vpn, connection_methods, settings, split_tunnel, ads, premium,
              home, speed_test, logs, app_update, splash
    <feature>/domain        models and pure rules, no Flutter UI
    <feature>/data          platform channels, HTTP, storage, SDKs
    <feature>/application   Riverpod providers, notifiers, controllers
    <feature>/presentation  screens, widgets, dialogs
```

Dependencies point one way: `app → features → core`, and `shared → core`. Features use each other only through `domain/` and `application/`. They reach navigation and other features' widgets through small port interfaces that `app/` implements.

CI enforces these rules on every pull request:
- a 200-line limit per hand-written file
- the layer rules
- `dart format`
- no new analyzer issues

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the details and the local checks.

## License

The Defyx VPN client is licensed under the [MIT License](LICENSE). See [DXcore](https://github.com/UnboundTechCo/DXcore) for information on the separate connection engine.

## Support and policies

Use [Defyx Support](https://unboundtech.de/defyx/contact) for account, connection or billing help. Use [GitHub Issues](https://github.com/UnboundTechCo/defyxVPN/issues) for public technical bug reports and feature requests.

[Defyx Privacy Policy](https://unboundtech.de/defyx/privacy-policy) · [Defyx Terms](https://unboundtech.de/defyx/terms-and-conditions)

---

Made with ❤️ by the UnboundTechCo Team
