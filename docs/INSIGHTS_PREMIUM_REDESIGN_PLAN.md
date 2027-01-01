# Insights, Premium and nav bar redesign: implementation plan

> **Done.** All five parts are built, and in the app since 6.9.0 (25 December
> 2026). 6.6.2 already had them, switched off in
> `lib/core/config/app_features.dart`. This page stays as the record of what was
> asked for; the code has moved on since. The open questions were settled like
> this:
>
> 1. The DNS leak test uses a server of our own.
> 2. The headline is the same with and without a connection, as in the design.
> 3. The × on the Premium page fades out while scrolling (`FadeOnScroll`).
> 4. TOP PROTOCOLS ranks by protected time.
>
> New since then: the location check can also say that the exit is in the
> device's own country (`CheckResult.sameCountry`), which is no fault. A tap on
> the lock connects, and every part explains itself. Insights is for everyone:
> the Premium page no longer lists it. One part of it is Premium since January
> 2027: the weekly data usage, which lies under glass with a lock for others.

For the agent implementing this. Read `AGENTS.md` first; every rule there applies (RTL: menus
never change sides, all strings in four `.arb` files with informal Persian, 200 lines max per
Dart file, D-pad on TV, no IPs or configs in analytics, public repo).

## Designs

All in `docs/design/`. Design frames are 393 units wide; units map to `.w` / `.h` / `.sp`
(`appDesignSize` is 393×852 on phones).

| File | What it shows | Use |
| --- | --- | --- |
| `insights.png` | Insights, secure (left) and not secure (right) | Target for the Insights screen. **Ignore its nav bar**: it is an old version. |
| `premium.png` | Premium landing, unscrolled (right) and scrolled (left) | Target for the Premium landing page. |
| `navbar-insights-tab.jpg` | The current nav bar with the Insights tab | Already built (#357). Reference only. |
| `navmenu-story-ring.png` | Story ring states on the info button | `story_ring.dart` already matches. No work. Its nav shows "VPN" with another tab selected: superseded by PR 1 below. |

Colours below were sampled from the PNGs; check them against the images before you use them.

## Owner decisions (2026-12-18)

- Insights measures **all five checks** in the design. DXcore may be changed for it.
- Insights **saves exit countries** (country codes only) for TOP LOCATIONS.
- Insights keeps **14 days** (was 7) and matches the design: the extras go (reliability, connect
  time, "What works", speed tests, connect prompt, "Sites see you in…"), but **Clear history
  and the privacy note stay**, below the cards.
- On every tab but VPN, the **VPN pill loses its label** and becomes an icon tab, so the
  tabs get more room (PR 1).

## Still open: ask the owner; until then use the default

1. **DNS leak test server.** Own server (recommended) or a public third-party leak-test
   service, which would see the user's resolvers. Default: "No DNS leaks" shows *not checked*.
2. **Headline when disconnected.** The design shows "Defyx is yours to trust" in both states;
   the current screen says "You're not protected" when disconnected. Default: follow the design.
3. **Premium × while scrolled.** The scrolled frame hides it. Default: fade it out when
   scrolled on touch screens; always visible on TV (focus starts on it).
4. **TOP PROTOCOLS ranking.** By protected time (recommended, default) or by successful connects.

## PR sequence

Branch each PR from this branch (`feat/insights-premium-redesign`), so the plan and images
reach `dev` with PR 1. Open PRs into `dev`; the owner merges (dev needs one approval and a
squash merge; never use `--admin`). Before each PR: `dart format . && flutter analyze &&
flutter test`, `dart run tool/check_file_length.dart`, `dart run tool/check_layers.dart`.

### PR 1: nav bar, VPN pill collapses on other tabs

Files: `lib/shared/layout/nav_bar_metrics.dart`, `lib/app/shell/navbar/defyx_navbar.dart`,
`lib/app/shell/navbar/widgets/defyx_nav_item.dart`.

- Selected VPN tab: as now. The pill is 85 wide, with shield + "VPN", and the 4 icon slots
  share the rest (38 each at the designed 264 bar).
- Any other tab selected: the VPN tab becomes an icon tab like the others (shield only, no
  label), with no pill gap. The bar keeps its width, so the 5 slots share 246, about 49.2
  each, and the 48-wide selected circle fits its slot (today it overhangs a 38 slot).
- Animate between the two, about 250 ms easeOutCubic. Animate the pill width, fade the label
  and the slot widths. Skip the animation when `MediaQuery.disableAnimationsOf` is true.
- Keep the label as the VPN tab's semantics label when collapsed. TV focus order and LTR
  order are unchanged.
- Tests:
  - extend `test/nav_bar_layout_test.dart` (11 sizes × en/fa) to cover each tab selected
    - at the design width, the selected circle stays inside its slot
    - nothing reaches the info button
  - update the nav goldens, checking each diff before `--update-goldens`.

### PR 2: Premium landing

Files: `lib/features/premium/presentation/screens/premium_landing_screen.dart` (192 lines:
split it), `premium_landing_parts.dart`.

- **CTA** (the main mismatch). Today it is `AppButton` secondary: grey #EAEAEA, grey text,
  scrolls with the content. The design differs:
  - shape and colour: a white #FFFFFF pill, full width minus 24 each side (345), 64 high,
    fully rounded
  - label: black #000000, uppercase, about 15sp w500, centred ("LET'S EXPLORE", or "UNLOCK
    ACCESS" when signed out; both keys exist)
  - icon: a ↘ arrow 16 wide at the right, about 28 from the edge (add an SVG to `assets/icons/`)
  - layout: the row stays LTR in fa too
  - **pinned to the bottom**, about 24 above the safe area. The content scrolls above it and
    has bottom padding, so the last chip clears the button.
  - press feedback: scale to 0.97 with a short opacity dip
  - TV: focusable via `TvFocusable`
  - Make it a new widget (e.g. `PremiumExploreButton`) in its own file.
- Lock image: about 191 tall (now `256.h`, too big).
- Spacing, from the top of the safe area:
  - × at 24 from the left, centred about 39 down, 40 diameter (keep `RoundCloseButton`)
  - "Premium" centred on the same line
  - lock about 50 below the title
  - "UNLOCK" about 15 below the lock
- Background: #4C8E80 at the top → #1C2026 at about 45% → #18181F. Today it is 5E8F82 →
  topGradient at 50%: compare with the image.
- Chips: background ≈ #2E4C49 (now #354B49), tick ≈ #8ADF9A (now #9EDDA0). The headline,
  description and "More Possibilities" (Lato w300) already match.
- × fades on scroll (open decision 3).
- Goldens for both frames, in en and fa.

### PR 3: Insights screen and history

Files: everything under `lib/features/insights/`. Insights is unreleased: no `insights*` key
is on `origin/main` or `origin/release` (re-check with `git show origin/release:lib/l10n/app_en.arb`),
so unused insights keys and widgets can be deleted, not deprecated.

**Layout** (phone 393×852; the screen fits without scrolling; keep `SingleChildScrollView`
for smaller screens and the existing `maxWidth: 393.w`; 24 side padding):

1. **Background**: one gradient for both states, not `status.backgroundTone`: #18181F at 0
   and 0.30 → #1F614D at 1.0.
2. **Headline**:
   - "**Defyx** is" / "yours to trust"; "Defyx" gold #FFC927 bold, the rest white regular.
   - About 40sp in en (now 32; scale fa the same way from 24), line height 1.2.
   - About 25 below the safe-area top.
   - Keep the LTR wrapper that `insights_header.dart` uses for the logo.
3. **Shield + checklist row**, about 55 below the headline:
   - **Shield** (`security_shield.dart`): 102×121, the shape in the image (shallow peak at
     the top, straight sides, pointed bottom). The gradient fades into the background.
     - Green: top #326639 → bottom ≈ #192626, with a lock-and-check icon #92FF99.
     - Amber: top #745A30 → #433F32 → background, with an open-lock icon, pale yellow ≈
       #D1DF7F (verify).
     - The icon is about 30 wide, a little above centre. Add the two icons as stroke SVGs
       (stroke 2, round caps) like the nav icons.
     - Cross-fade the states over 400 ms.
   - **Checklist** (`security_checklist.dart`): 5 rows at a 26 pitch, centred on the shield
     and starting about 198 from the screen's left. Each row:
     - a 16 circle icon, a 10 gap, then the label: uppercase white, about 15sp
     - in fa, keep the same side and order as en (menu rule); only the text follows the locale
     - row order: CONNECTED TO VPN, DNS IS ACTIVE, NO DNS LEAKS, LOCATION IS HIDDEN, IP IS
       HIDDEN
4. **"LAST 14 DAYS ACTIVITY"**, about 32 below the shield: grey #8E8E93, about 13sp,
   uppercase, inset 14.
5. **Chart** (`activity_chart.dart`, `activity_bar.dart`; keep its LTR wrapper):
   - 14 bars, oldest left; one slot each of the width, about 26
   - bar about 12 wide, fully rounded, max 150 high
   - behind each bar, a full-height track, white about 4%
   - bars #0A9396; the selected bar #20FAFF; today is selected by default; tapping selects
   - **tooltip**: a light pill (≈ #E0E0E0), dark text #282828, ⏱ icon + `H:MM` protected
     that day, beside the selected bar's top; it slides with the selection
   - under each bar, on two lines: the day number (about 10sp) and the month (about 9sp,
     lowercase, `DateFormat('MMM', locale)`), grey #9D9D9D, white when selected
   - bars grow in on first show (400 ms); colour changes animate; use a `RepaintBoundary`
6. **TOP PROTOCOLS | TOP LOCATIONS**, about 27 below the chart:
   - The labels are like item 4, 8 above the cards.
   - Two cards with a 19 gap, each half the rest, at least 121 high, radius 12, white about 8%.
   - Up to 5 rows at a 19 pitch, 16 inner padding:
     - a teal bar #0A9396 on the left, 11 high, rounded; its width is in proportion to the
       top entry (the top entry gets about 45% of the inner width, at least 4)
     - the label right-aligned, white, about 13sp, uppercase
   - Layout stays LTR. Rank by protected seconds. With more than 5 entries, show the top 4
     plus OTHER (the rest summed).
   - Protocols are method groups as the core names them (GOOL, XRAY, …); locations are exit
     country codes.
   - With no data, show the cards empty with the no-activity text.
7. **Footer**: the privacy note and Clear history (`history_footer.dart`), below the cards.

Delete: `reliability_row.dart`, `what_works_card.dart`, `speed_history_card.dart`,
`connect_prompt.dart`, `speed_record.dart`, the speed listener in `usage_recorder.dart`.

**Checks: three states.** Each check is `passed`, `failed` or `unknown`. Never pass a check
on a guess.

- Icons:
  - passed: a circle with a tick
  - failed: an empty circle
  - unknown: an empty circle at 40% that pulses while it is measured
- Semantics: name the state.
- How each check is worked out:
  - **Connected to VPN**: `ConnectionStatus.connected`.
  - **DNS is active**, **No DNS leaks**, **IP is hidden**: from the core's security report
    (PR 4/5); `unknown` until then.
  - **Location is hidden**: the core report once it lands. Until then, use the current
    exit-vs-time-zone rule, **fixing a bug**: `SecurityInputs.passed` passes it when the home
    country is unknown (`exit != null`). An unknown home country must give `unknown`.
- Shield:
  - green when connected and no check failed
  - amber when disconnected or any check failed

**History** (`insights_history.dart`, `day_usage.dart`, `connection_tracker.dart`):
- `keepDays = 14`; the summary shows 14 days.
- Per day, protected seconds in total, **per method group** and **per exit country** (country
  code only; skip unknown and `xx`). Drop attempts, successes, connect time and speeds
  (unless decision 4 goes to "successful connects").
- The tracker splits protected time into segments: it closes a segment when the method or
  the exit country changes, at midnight, and on disconnect. While connected it saves the open
  segment every 5 minutes and when the app pauses, so a killed app loses at most 5 minutes.
  Feed the exit country from `flagProvider` (already fetched while connected).
- Storage `v: 2`. `fromJson` still reads v1, keeping each day's total and dropping the rest;
  never wipe history on upgrade.
- Still off on TV (`insightsHistoryEnabledProvider`); TV shows the headline, shield and checks only.
- Country codes stay on the device: never in logs, analytics or crash reports.

**Strings** (all four `.arb`; Persian informal; suggestions to adapt):

- New keys:
  - `insightsCheckDnsActive`: "DNS is active" / «DNS فعاله»
  - `insightsCheckNoDnsLeaks`: "No DNS leaks" / «DNS نشت نمی‌کنه»
  - `insightsCheckIpHidden`: "IP is hidden" / «IPت مخفیه»
  - `insightsActivityDays` with `{days}`: "Last {days} days activity" / «فعالیت {days} روز اخیر»
  - `insightsTopProtocols` / `insightsTopLocations` / `insightsOther`
  - semantics strings for the three check states
- Changed: `insightsPrivacyNote` → 14 days.
- Removed: the keys of the deleted widgets.
- Uppercase in the widget, not in the `.arb`.

**Smooth UI**:
- On open, sections fade and slide in, staggered by 60 ms (300 ms easeOutCubic).
- Checks tick in one by one as their results arrive.
- Watch providers with `select`, so ping updates don't rebuild the screen.
- Honour reduced motion.

**Tests**:
- domain:
  - 14-day pruning
  - segments split at midnight, method and exit changes
  - the top 4 + OTHER ranking
  - reading v1 JSON
  - the three-state logic, including the unknown-home regression
- widgets:
  - the check states
  - chart selection and tooltip
  - the cards
  - no overflow at the 11 sizes × en/fa (see `test/helpers/nav_bar_harness.dart`)
  - TV
- goldens: secure and not secure, phone, en and fa.

### PR 4: DXcore security report (in `DXcore-private`, closed)

Describe and implement it there. This public repo only gets the contract below; don't copy
DXcore internals, hosts or file names into this repo or its commits.

- A call `SecurityReport()` returning JSON:
  `{"dnsActive": bool|null, "noDnsLeaks": bool|null, "locationHidden": bool|null, "ipHidden": bool|null}`.
  `null` = not measured (not connected, probe failed or timed out). Never `true` on failure.
- What each field means:
  - `dnsActive`: names resolve through the tunnel's DNS path.
  - `noDnsLeaks`: a test zone's server saw lookups only from resolvers that aren't on the
    device's own network (decision 1 picks the server; until then `null`).
  - `locationHidden`: the exit country differs from the device's own country, as measured
    before connecting.
  - `ipHidden`: the public IP through the tunnel differs from the one measured before
    connecting.
- Every comparison happens inside the core, which returns booleans only: no IPs, resolvers,
  networks or hosts leave the core, and none go to its logs.
- It runs once per connection and again after a method change, with all probes through the
  tunnel and a total timeout of 10 s or less; the core caches the result until the tunnel
  changes.
- Release a tag, then run the **Update DXcore lock** workflow in this repo and let its PR
  update `.github/dxcore.lock` (never by hand).

### PR 5: app bridge

- A `SecurityReport` value class in `lib/features/vpn/domain/`, plus a provider in
  `lib/features/vpn/application/` that refetches when the status becomes connected or the
  method changes. Insights reads it through the provider (layer rule).
- Channel method `getSecurityReport` in a new mixin next to `vpn_engine_calls.dart`.
- Native side: mirror how `getFlag` is wired:
  - Android: `MainActivity.kt`, `VpnService.kt`
  - iOS and macOS: `VPNPlugin.swift`; the core runs in the packet tunnel extension, so use
    the same IPC `getFlag` uses
  - Windows and Linux: `vpn_channel_handler.cpp`
- On `MissingPluginException`, a `PlatformException` or an older core, every field is `unknown`.
- Tests: the parsing; a fake channel that returns a map, throws, or is missing.
- Check on a device or emulator for each platform you change, and say in the PR which you
  could not run.
