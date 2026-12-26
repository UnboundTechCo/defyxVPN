# Crash reporting in Firebase

Windows and Linux send opted-in, sanitized app, DXcore, and tunnel reports
directly to Cloud Firestore. Android, Android TV, iOS, and macOS use Firebase
Crashlytics. Desktop report IDs are stable across retries and documents live in
`desktopCrashReports`.

`defyx-21c31` has been set up since 2026-12-26: the database is in
`europe-west3` (Frankfurt), these rules are published and anonymous sign-in is
on. The steps below are for a new project.

## Set up the Spark project

1. In `defyx-21c31`, create the free-eligible `(default)` Cloud Firestore
   Standard database if needed. Spark provides free storage and operation
   quotas. Uploads can pause when a quota is reached.
2. Publish the rules from `firestore.rules`. If the database already serves
   other collections, merge these rules into the existing rules. Review any
   overlapping `allow` clauses before enabling anonymous sign-in.
3. In Firebase Authentication, enable the Anonymous sign-in provider. The
   desktop client uses a separate anonymous Firebase session for diagnostics.
   It keeps the session credential in local secure storage when available
   and clears it when diagnostics sharing is turned off.
4. Confirm the Windows and Linux release builds have `FIREBASE_PROJECT_ID`
   and the matching Firebase web API key in `FIREBASE_DESKTOP_API_KEY`. If
   the key is API-restricted, allow Identity Toolkit and Secure Token Service.
5. In a release desktop build, enable **Share Diagnostics**, generate a test
   report, and check `desktopCrashReports` in the Firebase console. Desktop
   apps can only create reports. Inspect and remove reports via the console
   with a project account authorized to manage Firestore data.

For a database whose complete rules are in this directory, publish only the
rules from an authenticated Firebase CLI session:

```sh
cd firebase
npx -y firebase-tools@latest deploy --project defyx-21c31 --only firestore:rules
```

## Test locally

From this directory, run the Auth and Firestore emulators with a demo project:

```sh
npx -y firebase-tools@latest emulators:exec --project demo-defyx-crashes \
  --only auth,firestore 'node --test test-firestore.mjs'
```
