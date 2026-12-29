# AGENTS.md: defyxVPN

The open-source Defyx VPN client (public repository). These instructions apply to every AI agent and every task in this repo.

**Before you finish any task**, bring `docs/PLAN.md` (what is wrong or unfinished here) and the central
docs (`UnboundTechCo/docs`) up to date: see *Plan and central documentation* below.

## This repo

- **`dev` is the current code; `main` is old.** Read, check and answer from an up-to-date `dev`
  (`git fetch origin dev`), never from `main`, unless the task names another branch.
- Flutter/Dart (SDK ^3.8), Riverpod, go_router, freezed. Platforms: android, ios, macos,
  windows, linux (+ Android TV with D-pad navigation).
- Features in `lib/features/<feature>/` (home, settings, vpn, premium, support, …) split into
  `presentation/ application/ data/ domain/`; shared code in `lib/core` and `lib/shared`;
  app wiring and routes in `lib/app` (`lib/app/router`).
- Strings: `lib/l10n/app_{en,fa,ru,zh}.arb` (template `app_en.arb`).
- DXcore arrives as prebuilt assets from `DXcore-private`, pinned in `.github/dxcore.lock`.
- Read `docs/PIPELINES.md` (CI/CD), `docs/ENV_AND_SECRETS.md`, `docs/CRASH_REPORTING.md`,
  `CHANGELOG.md`.

## Commands

```sh
flutter pub get
flutter gen-l10n                     # after editing .arb files
dart run build_runner build --delete-conflicting-outputs   # after freezed models
dart format . && flutter analyze && flutter test
```

## Repo rules

- **RTL: menus never change sides; content follows the language.** Persian switches the app
  to RTL. Menus, navbar, drawers, page headers and the main settings rows (with their switches
  and icons) stay exactly where they are in English: wrap such layout in
  `Directionality(textDirection: TextDirection.ltr, …)` as the existing widgets do
  (`header_section.dart`, `settings_screen.dart`, switch thumbs); only the text inside follows
  the locale. Content mirrors: the toast (icon right, actions left), the Insights shield and
  checks, the Assistant's switch rows and the Diagnostics & Experiments dialog's rows (label
  right, switch left, via `LabeledSwitch(followLocale: true)`). When a design card asks for RTL in content, follow it.
  Check every UI change in `fa` and `en`.
- Every user-facing string goes through `AppLocalizations`, added to all four `.arb` files.
- Blind people use the app with VoiceOver and TalkBack: every control you add has a name for them,
  and nothing works by a gesture alone. How: *Screen readers* in `docs/ARCHITECTURE.md`.
- Public repo: no secrets, internal hosts, server lists or DXcore internals in code or commits.
- Don't edit `.github/dxcore.lock` or the `pubspec.yaml` version by hand; workflows own them.
- Keep D-pad (TV) navigation working; never send IPs, configs or traffic data to analytics.

## Team rules (all UnboundTech repos)

**Code quality**
- Clean code and SOLID: one responsibility per function/class/module, depend on abstractions,
  extend instead of editing callers, small interfaces. Clear names over comments. No dead code,
  commented-out blocks or copy-paste: extract shared logic.
- **200 lines max per file.** Every source file you create or change stays within 200 lines.
  If a file you touch is already longer, do not make it longer: split it by responsibility as
  part of your change. Exempt: generated code, lockfiles, translation catalogs, migrations,
  data/fixtures and snapshots. The repo's own lint and size checks must still pass.
- Follow the existing layout, patterns and formatter. Add or update tests for behavior you change.

**Non-destructive changes**
- Additive by default. Do not delete or rename public APIs, endpoints, DB tables/columns, config
  or FlowLine fields, translation keys or files that other repos or older app versions use:
  add the new path, move callers, then deprecate.
- Never drop or rewrite user data; migrations must be backward-compatible.
- No force-push, history rewrites, `reset --hard` on shared branches, or `--no-verify`.
- Stay in the task's scope. Ask the owner before anything irreversible (data deletion, key
  rotation, store releases, paid plans).
- Never commit secrets (`.env`, keys, tokens, keystores); add placeholders to `.env.example`.

**Persian content: always informal (خودمونی)**
- All Persian you write (UI strings, notifications, bot messages, support replies, marketing)
  is informal: «تو» not «شما», spoken verb forms, short and friendly.
  Example: «برای وصل شدن، دکمه رو بزن» not «برای اتصال، دکمه را بزنید».
- When you change an existing formal string, make it informal. Don't bulk-rewrite untouched
  strings unless asked. Never leave a key missing in `fa`.

**Plan and central documentation**: keep `docs/PLAN.md` and `UnboundTechCo/docs` (private) up to date
- A task isn't done while one of the two is out of date. Check both before you finish, also when
  you changed only code.
- **Problems belong in `docs/PLAN.md`.** You found one and don't fix it now: add it (what is wrong,
  where, the fix, done when). You fixed one: delete its entry in the same commit.
- This repo is public and that one is private: copy nothing from there into this one. A security
  problem never goes into the plan here: write it into `reference/known-issues.md` there.
- When you add, change, move or delete a document here (`README.md`, `AGENTS.md`, `docs/`, runbooks),
  pass it on to `UnboundTechCo/docs` in the same task, after your push to `dev`: clone it, run
  `python3 tools/sync.py --only defyxVPN` and `python3 tools/check.py`, commit, push to its `main`
  (its only branch; nothing is deployed from it). The sync also renews its list of all known issues.
- A new document needs a line in its `sources.yml` first. When you change what this repo does,
  talks to or runs on, correct `repos/defyxVPN.md` there, and `architecture/` if others need to know.
  Steps: its `guides/keeping-this-up-to-date.md`.
- Edit the document here, never its copy in `library/`.
- If you can't reach that repo, finish your task and name the documents to pass on in your report.

**Git flow** (this repo: `dev`, never `main` or `release`)
1. Branch from an up-to-date `dev`: `feat/…`, `fix/…`, `chore/…`, `docs/…`.
   One branch per task at most: if the task already has a branch, continue on it, and put small
   related changes on the same branch. No extra branches for parts, retries or follow-ups.
2. Before merging run build, lint and tests (see Commands). All must pass.
3. When green, merge into `dev`, push, then clean up: delete the branch locally and on origin,
   remove worktrees, temp files and debug code.
4. Never push or merge into `main` or `release`: pushing `release` builds and publishes
   releases. Maintainers promote `dev` themselves.
5. If a check fails or cannot run, do not merge: push the branch, open a PR into `dev`, report.
6. Feature branches you create are yours to finish: when the work is done, merge them into
   `dev`, delete them locally and on origin, and clean up the environment (worktrees, temp
   files, processes you started, debug code). Never leave a branch of yours behind.
7. Never keep work only on this machine. Commit as you go and push everything before you stop,
   without waiting to be asked. Unfinished or failing work goes to the task's one branch on
   origin, never to `dev`, with a note on what is missing. Leave nothing in stashes, worktrees
   or temp clones: done means `git status` is clean, every commit is on origin, and the
   plan and the central docs are up to date. Secrets are the exception: they never go into git.

## Product and mission

UnboundTech UG (Berlin) builds **Defyx**: secure internet access for everyone, everywhere,
especially on unstable and censored networks. Most users read Persian. Their safety and privacy
come before any feature.

- **Defyx VPN** (`defyxVPN`): Flutter app for iOS, Android, Android TV, macOS, Windows and
  Linux. One-tap connect; the app tries connection methods automatically. Free + Defyx Premium.
- **DXcore** (`DXcore-private`; public facade `DXcore`; `dnstt-mobile`): the closed
  circumvention core (WARP, Psiphon, Xray, Outline, DNS tunnel) built to resist traffic
  analysis, protocol fingerprinting and active probing.
- **FlowLine** (`defyxAPI`, `dx-api-proxy`, `refiner`): remote config that tells the app which
  methods and endpoints to try, and in what order.
- **Defyx Market** (`market-backend`, `market-web`, `market-bot`, `market-miniapp`,
  `donor-web`): suppliers sell VPN configs to buyers via Telegram bot, Mini App and web; wallet,
  payments, premium plans, German tax/VAT, and the privacy-preserving growth/analytics engine.
- **Support and ops**: `defyx-support-assistant` (self-hosted AI support drafts),
  `defyx-monitoring`, `radar` (internet-disruption dashboard), `website-next` (unboundtech.de,
  replacing the legacy static `website`).

Principles: user safety first; privacy by default (collect the minimum, no PII or IPs in logs
or analytics); everything must work on bad networks; free tiers first (no paid service or plan
upgrade without the owner's approval).
