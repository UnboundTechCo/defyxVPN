# Plan

What is wrong or unfinished in this repository, the most urgent first. Last compared with the code on 29 December 2026.

**Keep it true.** You found a problem and don't fix it now: add it. You fixed one: delete it in the same commit. Then pass this page on to the central docs (`UnboundTechCo/docs`), as [AGENTS.md](../AGENTS.md) says.

**This repository is public.** A security problem never goes in here: it goes straight into the central docs, which are private.

## Open problems

| Problem | When | Who |
|---|---|---|
| [UDP through some servers closes the app](#udp-through-some-servers-closes-the-app) | Now | the owner releases |
| [The app refuses a Defyx file from the Mini App](#the-app-refuses-a-defyx-file-from-the-mini-app) | Now | the owner |
| [Android's always-on VPN doesn't connect after a restart](#androids-always-on-vpn-doesnt-connect-after-a-restart) | Next | the owner decides |
| [An iPhone has no internet when the user leaves the app while it connects](#an-iphone-has-no-internet-when-the-user-leaves-the-app-while-it-connects) | Next | anyone |
| [The Windows installer isn't signed](#the-windows-installer-isnt-signed) | Next | the owner |
| [GitHub still offers 6.6.2](#github-still-offers-662) | Next | the owner |
| [Like and Dislike don't reach the core on iPhone and Mac](#like-and-dislike-dont-reach-the-core-on-iphone-and-mac) | Next | anyone |
| [Some error messages are always English](#some-error-messages-are-always-english) | Next | anyone |
| [Nobody gets the Snap](#nobody-gets-the-snap) | Later | the owner |
| [The app ignores the phone's larger text](#the-app-ignores-the-phones-larger-text) | Later | anyone |
| [The speed test shows no ads](#the-speed-test-shows-no-ads) | Later | the owner decides |
| [Pull requests from outside wait without an answer](#pull-requests-from-outside-wait-without-an-answer) | Later | a maintainer |

**Now:** people, money or safety are at risk, or it is a quick check. **Next:** when somebody works here next. **Later:** nothing breaks without it.

### UDP through some servers closes the app

While the phone is connected through a VLESS server with Vision, a call, a game or another app's UDP can end the whole app, and the VPN with it. A tester's Android log of 2 January 2027 shows it. 6.11.0 to 6.12.1 have it on every platform.

- **Where:** DXcore r7.4.1 and r7.4.2, in `.github/dxcore.lock`.
- **Fix:** It is fixed on DXcore's `dev` since 2 January 2027. Release the core, pin it with the *Update DXcore lock* workflow, then release the app.
- **Done when:** a released app has a core with the fix, and a call through such a server works on an Android phone.

### The app refuses a Defyx file from the Mini App

On 2 January 2027 a tester imported a file from the Mini App in 6.12.1 on Android. The app said that it can't read the file. The core reads the file, but doesn't know who signed it. Files made with test keys work, and Android hands the file over unchanged. So the likely cause is that the server signs with another key than the one the released apps know. Nobody has compared the two yet.

- **Where:** the server's signing key. In the app `importFile` in `lib/features/connection_methods/application/flowline_service.dart`, which needs no change for this.
- **Fix:** Check a real file against the key in the released core. If it differs, sign on the server with the key that the apps know. Then every released app opens the files, without an update.
- **Done when:** a real Premium and a real Market file were imported on a phone and on a computer. The config shows in the list, connects, and is still there after *Update Methods* and after signing in and out. The device shows in the owner's device list, and removing it there takes the config away at the next connect.

### Android's always-on VPN doesn't connect after a restart

When the phone starts, Android starts our service, and the app does nothing with that. If the user also blocks connections without a VPN, there is no internet until they open the app and connect.

- **Where:** `onStartCommand` in `android/app/src/main/kotlin/com/defyx/defyx/VpnService.kt`.
- **Fix:** One of two ways. Connect when Android asks for it, as its documentation says. Or tell Android that the app can't do always-on (`SUPPORTS_ALWAYS_ON` in the manifest). The second also takes away *Block connections without VPN*.
- **Done when:** after a restart the VPN is up, or Android doesn't offer the switch.

### An iPhone has no internet when the user leaves the app while it connects

iOS sends everything into the VPN from the moment the user taps *Connect*. But the tunnel only starts to read it once the app heard "connected" and says so, and iOS stops an app some seconds after the user left it. Until they come back to the app, no page loads. Read in the code, not tried on a phone yet.

- **Where:** `startTunnel` in `ios/PacketTunnel/PacketTunnelProvider.swift`; `onConnected` in `lib/features/vpn/application/vpn_connection_flow.dart`.
- **Fix:** Send the split tunnel's settings along with `START_VPN`, and let the extension start the tunnel itself once it is connected. The Mac has the same code.
- **Done when:** with a slow connection, the user taps *Connect*, goes to Safari at once, and pages load there as soon as the VPN is connected.

### The Windows installer isn't signed

Windows says *Unknown publisher* and warns people before they install it.

- **Where:** `.github/workflows/windows.yml`.
- **Fix:** Get a certificate for signing code, sign the installer in the pipeline, and check the signature in the app too.
- **Done when:** Windows shows our name.

### GitHub still offers 6.6.2

Google Play and the Microsoft Store have 6.9.2. On GitHub the latest release is 6.6.2, so people with the APK, the Windows installer, the AppImage or the Linux packages aren't offered the new version.

- **Where:** GitHub releases; the workflow *Promote to stores*.
- **Fix:** Promote a 6.9 release to GitHub. The owner decides when.
- **Done when:** the latest release on GitHub is the version in the stores.

### Like and Dislike don't reach the core on iPhone and Mac

After connecting, the app asks *How was your connection quality?* and hands the answer to the core, so that it chooses better the next time. Since 6.11.0 it gets there on Android, Windows and Linux. iPhone and Mac still need a call of their own, because the core runs in the tunnel's process there.

- **Where:** `TunnelCommands.swift` and `VPNPlugin.swift`, for iOS and for macOS.
- **Fix:** Pass the channel method `rateConnection` on to the core's `RateConnection`, as `CoreMoves.swift` does for *Next*. Android's `CoreRating.kt` can then call it directly instead of by name.
- **Done when:** after a Dislike, the next connection on the same network tries something else first, on every system.

### Some error messages are always English

When a login or a Premium page gets no proper answer, the app shows a fixed English sentence such as *Connection timeout. Please check your connection.*, also to people who read Persian. Only a login that reaches no server says it in the app's language.

- **Where:** `lib/features/premium/data/api/premium_api_errors.dart`, `premium_api_service.dart` beside it, `lib/features/premium/application/register.dart`.
- **Fix:** Give each case a name, as `ApiException.serverUnreachable` has one, and take its words from the `.arb` files, as `login_error_text.dart` does. What the server itself says stays as it is.
- **Done when:** in Persian and with the network off, every Premium page says in Persian what is wrong.

### Nobody gets the Snap

The Snap is built, but not uploaded: the pipeline has no login for the Snap Store and only warns.

- **Where:** `.github/workflows/snap-store.yml`, [ENV_AND_SECRETS.md](ENV_AND_SECRETS.md).
- **Fix:** Create the login as that document says and save it as `SNAPCRAFT_STORE_CREDENTIALS`.
- **Done when:** a pre-release shows up in the Snap Store.

### The app ignores the phone's larger text

People who see badly set a larger text size on their phone. Every page of the app stays at the normal size, because the app turns that setting off for all of them. VoiceOver and TalkBack work since [#88](https://github.com/UnboundTechCo/defyxVPN/issues/88).

- **Where:** `TextScaler.linear(1.0)` in `lib/app/app_frame.dart`.
- **Fix:** Let the text grow to a limit, 1.3 times to begin with, and make room for it on the pages where it doesn't fit: many have fixed heights.
- **Done when:** with the phone's text at its largest, the app's text is larger too and nothing is cut off.

### The speed test shows no ads

The code for them is commented out in four places, *after fixing ads issue*. Nobody wrote down what the issue is.

- **Where:** `lib/features/speed_test/presentation/screens/speed_test_screen.dart`.
- **Fix:** Bring the ads back, or delete the dead code.
- **Done when:** no commented-out code is left there.

### Pull requests from outside wait without an answer

#181, #185, #186, #191 and #222 are from January to June and aim at `main`. #237 (July) and #488 (December) aim at `dev`.

- **Where:** [Open pull requests](https://github.com/UnboundTechCo/defyxVPN/pulls).
- **Fix:** Answer each one: take it over into `dev`, or close it with a thank you and the reason.
- **Done when:** none is older than a month without an answer.

## Small things

| What | Where | Fix |
|---|---|---|
| Six secrets and a variable that nothing reads | [ENV_AND_SECRETS.md](ENV_AND_SECRETS.md#set-on-github-but-unused) | The owner deletes them |
| Apple's certificates and profiles expire on 27 November 2027 | [ENV_AND_SECRETS.md](ENV_AND_SECRETS.md#expiry-and-rotation) | Renew them in October 2027 |
| The Windows build removes Firebase by editing generated files | `windows/CMakeLists.txt`, the TODO | Find a cleaner way |
| 14 native files are longer than 200 lines, the longest 840 | `MainActivity.kt`, `vpn_channel_handler.cpp`, `AppDelegate.swift` | Split one when you touch it |
| A file that no build uses | `linux/runner/defyx_linux_plugin.cc` | Delete it |

## Ideas

Nothing is broken without these, and none is decided: the owner picks. The best first.

### Insights

Everything stays on the device, as the page promises. New parts need a design first.

| Idea | What it takes | Done when |
|---|---|---|
| **Compare with last week:** "12 GB this week, 20% more than last week" | Small. Compare the last 7 whole days with the 7 before them, as today isn't over yet. That needs 15 days, and `InsightsHistory.keepDays` is 14. | the line is right, and missing while there aren't two whole weeks to compare |
| **Warn before a data limit:** the user sets one for the month and hears at 80%, for people who pay per GB | Larger. A sum for the month beside the 14 days, and a notification that also comes while the app is closed, so the platforms' own code has to check it. | the warning comes once a month, with the app closed too |
| **A longer history for Premium:** 30 or 90 days | Medium. Keep more days, a chart that holds them, and a decision on what happens to them when Premium ends. `insightsPrivacyNote` says 14 days in all four languages. | Premium users see the longer time, and the note says the right number |
| **Data for each connection method and country,** not only time | Medium. `DayUsage` keeps seconds for each, and the data only as one sum for the day. Each run's data has to be stored with its method and country. | the top lists can show GB, and they add up to the day's data |
| **Live and weekly usage on the Premium page:** who taps a lock sees there what they would get | Small. One more entry in `premium_landing_content.dart`, in all four languages. | the page names both |

## Other plans

- Finished, kept for the record: [Insights](INSIGHTS_PREMIUM_REDESIGN_PLAN.md), [support chat](SUPPORT_CHAT_PLAN.md), [refactoring](refactoring/REFACTORING_PLAN.md)
