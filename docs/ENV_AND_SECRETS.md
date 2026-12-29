# Env, secrets and variables

Every value the app and CI read from configuration, in one place. This repo is
public: names only here, real values never go into git.

## Where values live

- **`.env`** at the repo root, git-ignored. Template: `.env.example`
  (placeholders). The app loads it with flutter_dotenv at start, and it is
  bundled as an asset, so it must exist even when empty: `test.yml` just
  copies `.env.example`.
- **GitHub**: repository secrets and variables (Settings › Secrets and
  variables › Actions). The `copilot` environment has none.
- **CI writes `.env`** with `.github/actions/create-env` (`writer.js`), from
  all secrets and variables. Windows builds (GitHub and Microsoft Store) get
  only the links, the app config, `FIREBASE_PROJECT_ID` and the four
  `FIREBASE_DESKTOP_*` keys.
- **Firebase native files are placeholders in git**:
  `android/app/google-services.json` and `ios/Runner/` +
  `macos/Runner/GoogleService-Info.plist`. `scripts/platform/firebase/*.sh`
  fill them from `.env` during `scripts/build_release.sh` and
  `scripts/run.sh`, then restore the placeholders. Never commit the filled
  files or their `.bak` copies. `lib/firebase_options.dart` reads `.env` at
  run time.

## `.env` keys

| Key | What it is | Read by | On GitHub as | If missing or empty |
| --- | --- | --- | --- | --- |
| `ANDROID_AD_APP_ID` | AdMob app ID, Android | build scripts (into the manifest) | secret | `build_release.sh` stops |
| `ANDROID_AD_UNIT_ID` | AdMob native ad unit, Android | app | secret | no ads on Android |
| `IOS_AD_APP_ID` | AdMob app ID, iOS | build scripts (into Info.plist) | secret | iOS build stops |
| `IOS_AD_UNIT_ID` | AdMob native ad unit, iOS | app | secret | no ads on iOS |
| `FIREBASE_PROJECT_ID` | Firebase project | app, Firebase scripts | secret | no Analytics or Crashlytics |
| `FIREBASE_PROJECT_NUMBER` | Firebase sender ID | app, Firebase scripts | secret | same |
| `FIREBASE_ANDROID_API_KEY`, `FIREBASE_ANDROID_APP_ID` | Firebase Android app | app, Firebase scripts | secret | Android reports nowhere |
| `FIREBASE_IOS_API_KEY`, `FIREBASE_IOS_APP_ID` | Firebase iOS app; macOS uses it too (same bundle ID) | app, Firebase scripts | secret | ios.yml and macos.yml stop at "Check secrets" |
| `FIREBASE_DESKTOP_API_KEY`, `FIREBASE_DESKTOP_APP_ID`, `FIREBASE_DESKTOP_MEASUREMENT_ID`, `FIREBASE_DESKTOP_MP_API_SECRET` | Firebase "Desktop" web app: Windows and Linux send events and errors to its GA4 stream (Measurement Protocol) | app | secret | Windows and Linux send nothing |
| `API_BASE_URL` | Defyx backend: the daily anonymous user count, and Premium's API and the split tunnel country lists when FlowLine names none | app | secret | count switched off; Premium and the country lists need FlowLine's URL |
| `UPDATE_FLOWLINE_PERIOD` | seconds between FlowLine refreshes | app | secret | unset means 60; empty or `undefined` throws a `FormatException` in `FlowlineService` |
| `WEBSITE_SIGN_UP` | Premium sign-up page | app | secret | the button opens nothing |
| `WEBSITE_DONATION` | donation page (Settings) | app | secret | same |
| `YOUTUBE_CHANNEL` | tutorials link (Settings) | app | secret | empty link |
| `LINK_APP_STORE`, `LINK_TEST_FLIGHT`, `LINK_GOOGLE_PLAY` | store links the update prompt opens | app | variable | empty link |
| `LINK_MICROSOFT_STORE` | Microsoft Store link (update prompt) | app | variable, **not set**: `writer.js` falls back to the Store listing | empty link (local `.env` only) |
| `LINK_GITHUB` | GitHub repository link (update prompt of GitHub builds) | app | none: `writer.js` builds it from the repository name | empty link (local `.env` only) |
| `IS_TEST_MODE` | asks DXcore for the test FlowLine | app | none: CI never writes it, so release builds use production | `false` |

`build_release.sh` runs `scripts/setup/validate_env.sh`, which checks that
every key it needs has a line in `.env`. It does not check the value.

**Gotcha:** `writer.js` writes the literal text `undefined` for a missing
secret, unless the line has a fallback (`?? ""`). Only `FIREBASE_PROJECT_ID`,
the four `FIREBASE_DESKTOP_*` keys and `LINK_MICROSOFT_STORE` have one. Before
`FIREBASE_IOS_*` were set (2026-11-27), iOS builds shipped `undefined`.

## CI-only secrets

| Group | Names | Used by | Notes |
| --- | --- | --- | --- |
| DXcore | `DXCORE_PRIVATE_ACCESS_TOKEN` | every platform build (`fetch-dxcore`), Update DXcore lock | Reads the `DXcore-private` releases. When it expires, every build fails at the DXcore download. |
| Android signing | `KEYSTORE_BASE64`, `STORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS` | android | The Play upload key. Losing it means an upload-key reset with Google. |
| Google Play | `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | build (Play upload jobs), promote | |
| Apple signing | `IOS_BUILD_CERTIFICATE_BASE64`, `IOS_BUILD_CERTIFICATE_PASSWORD`, `IOS_PROVISION_MAIN`, `IOS_PROVISION_TUNNEL`, `IOS_PROVISION_CONTROLS` | ios; the certificate also macos | Apple Distribution certificate and App Store profiles (app, PacketTunnel, Controls widget). **Expire 2027-11-27.** |
| macOS signing | `MACOS_INSTALLER_CERTIFICATE_BASE64`, `MACOS_INSTALLER_CERTIFICATE_PASSWORD`, `MACOS_PROVISION_MAIN`, `MACOS_PROVISION_TUNNEL`, `MACOS_PROVISION_CONTROLS` | macos | Mac Installer certificate and Mac App Store profiles; iOS profiles can't sign the Mac app. **Expire 2027-11-27.** |
| App Store Connect | `APPSTORE_API_KEY_ID`, `APPSTORE_API_KEY_ISSUER`, `APPSTORE_API_PRIVATE_KEY` | build and testflight (TestFlight uploads), promote | |
| Partner Center | `PARTNER_CENTER_TENANT_ID`, `PARTNER_CENTER_SELLER_ID`, `PARTNER_CENTER_CLIENT_ID`, `PARTNER_CENTER_CLIENT_SECRET` | build (Microsoft Store submission), promote | The client secret has the expiry chosen when it was created. |
| Snap Store | `SNAPCRAFT_STORE_CREDENTIALS` | build (Snap Store upload) | The output of `snapcraft export-login --snaps=defyx-vpn --channels=beta,candidate --acls=package_access,package_push,package_update,package_release --expires=<date> credentials.txt`. **Not set yet**: until it is, the upload only warns. |
| Telegram | `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` | telegram, build's failure alert | |
| Telegram (optional) | `TELEGRAM_ALERT_CHAT_ID` | build's failure alert | **Not set** in the repository: alerts go to `TELEGRAM_CHAT_ID`. |

Everything else on GitHub (releases, pull requests, run logs) uses the
automatic `GITHUB_TOKEN`.

iOS and macOS check their required secrets up front and list any that are
missing. The other workflows fail where a secret is first used.

## Set on GitHub but unused

Nothing in the repo reads these. They are left over from the iOS pipeline
replaced on 2026-11-27 (`APPSTORE_API_*` replaced the `APPSTORE_*` trio) and
from an older keychain step:

- secrets `APPLE_TEAM_ID`, `APPSTORE_ISSUER_ID`, `APPSTORE_KEY_ID`,
  `APPSTORE_PRIVATE_KEY`, `IOS_CODE_SIGN_IDENTITY`,
  `IOS_GITHUB_KEYCHAIN_PASSWORD`
- variable `LINK_GITHUB`

Deleting them is the owner's call.

## Expiry and rotation

- **2027-11-27**: Apple Distribution certificate, Mac Installer certificate
  and all six provisioning profiles. Renew a few weeks early, then update the
  ten Apple secrets. Adding a capability to an App ID also invalidates its
  profiles.
- `DXCORE_PRIVATE_ACCESS_TOKEN`, `PARTNER_CENTER_CLIENT_SECRET` and
  `SNAPCRAFT_STORE_CREDENTIALS` expire on the dates set where they were
  created; check them there.
- Replace a secret with `gh secret set NAME < file` (or paste in the UI);
  GitHub never shows a value again.

## Adding a key

1. Add it to `.env.example` with a placeholder, and to your own `.env`.
2. Add a line to `.github/actions/create-env/writer.js`, with `?? ""` if it
   is optional. Add it to the Windows block too if Windows needs it.
3. If builds can't work without it, add it to
   `scripts/setup/validate_env.sh` and to the "Check secrets" step of
   `ios.yml` / `macos.yml`.
4. Set it on GitHub: `gh secret set NAME`, or `gh variable set NAME` for a
   public value such as a store link (variables show in logs).
5. Add it to this file.

Never print a secret in a workflow, and never send IPs, configs or keys to
analytics. Workflows started from a fork get no secrets, so fork PRs run
`test.yml` on `.env.example` only.

## Local setup

1. `cp .env.example .env` and get the values from the owner.
2. Build and run through `scripts/run.sh` or `scripts/build_release.sh`, so
   the Firebase files are filled. A plain `flutter run -d macos` reports to
   Firebase nowhere.
3. Don't run two build scripts at once: both swap the Firebase files through
   `.bak` copies and can leave real values behind. Check `git status` before
   committing.
