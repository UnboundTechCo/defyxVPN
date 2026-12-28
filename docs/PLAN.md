# Plan

What is wrong or unfinished in this repository, the most urgent first. Last compared with the code on 28 December 2026.

**Keep it true.** You found a problem and don't fix it now: add it. You fixed one: delete it in the same commit. Then pass this page on to the central docs (`UnboundTechCo/docs`), as [AGENTS.md](../AGENTS.md) says.

**This repository is public.** A security problem never goes in here: it goes straight into the central docs, which are private.

## Open problems

| Problem | When | Who |
|---|---|---|
| [Android's always-on VPN doesn't connect after a restart](#androids-always-on-vpn-doesnt-connect-after-a-restart) | Next | the owner decides |
| [The Windows installer isn't signed](#the-windows-installer-isnt-signed) | Next | the owner |
| [GitHub still offers 6.6.2](#github-still-offers-662) | Next | the owner |
| [Like and Dislike don't help the next connection](#like-and-dislike-dont-help-the-next-connection) | Next | the owner decides |
| [After a failed connection, the app doesn't say what helps](#after-a-failed-connection-the-app-doesnt-say-what-helps) | Next | anyone |
| [Nobody gets the Snap](#nobody-gets-the-snap) | Later | the owner |
| [The speed test shows no ads](#the-speed-test-shows-no-ads) | Later | the owner decides |
| [Pull requests from outside wait without an answer](#pull-requests-from-outside-wait-without-an-answer) | Later | a maintainer |

**Now:** people, money or safety are at risk, or it is a quick check. **Next:** when somebody works here next. **Later:** nothing breaks without it.

### Android's always-on VPN doesn't connect after a restart

When the phone starts, Android starts our service, and the app does nothing with that. If the user also blocks connections without a VPN, there is no internet until they open the app and connect.

- **Where:** `onStartCommand` in `android/app/src/main/kotlin/com/defyx/defyx/VpnService.kt`.
- **Fix:** One of two ways. Connect when Android asks for it, as its documentation says. Or tell Android that the app can't do always-on (`SUPPORTS_ALWAYS_ON` in the manifest). The second also takes away *Block connections without VPN*.
- **Done when:** after a restart the VPN is up, or Android doesn't offer the switch.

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

### Like and Dislike don't help the next connection

After connecting, the app asks *How was your connection quality?* The answer goes only into our statistics, and only from people who share them. So somebody who disliked a connection can get the same one again next time.

- **Where:** `lib/features/vpn/presentation/config_feedback_host.dart`.
- **Fix:** Hand the answer to the core as well, once the core takes one. It stays on the device.
- **Done when:** after a Dislike, the next connection on the same network tries something else first.

### After a failed connection, the app doesn't say what helps

It says *failed*, and gives a reason only when there is no internet or the way abroad is cut. On a weak line *Deep Scan* often connects where the normal way fails, and *RESET* switches the built-in methods back on. Few people know either.

- **Where:** `lib/features/home/presentation/widgets/header/network_status_note.dart`.
- **Fix:** Suggest Deep Scan there when it is off, and RESET when no built-in method is on. Until then, staff can publish a tip with the tag `after_failure`. The app shows it first for 10 minutes after a failed connection.
- **Done when:** somebody whose connection failed sees what to try next.

### Nobody gets the Snap

The Snap is built, but not uploaded: the pipeline has no login for the Snap Store and only warns.

- **Where:** `.github/workflows/snap-store.yml`, [ENV_AND_SECRETS.md](ENV_AND_SECRETS.md).
- **Fix:** Create the login as that document says and save it as `SNAPCRAFT_STORE_CREDENTIALS`.
- **Done when:** a pre-release shows up in the Snap Store.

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
| 7 native files are longer than 200 lines, the longest 800 | `MainActivity.kt`, `vpn_channel_handler.cpp`, `AppDelegate.swift` | Split one when you touch it |

## Other plans

- Finished, kept for the record: [Insights](INSIGHTS_PREMIUM_REDESIGN_PLAN.md), [support chat](SUPPORT_CHAT_PLAN.md), [refactoring](refactoring/REFACTORING_PLAN.md)
