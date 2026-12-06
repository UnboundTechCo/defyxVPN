# Desktop crash reporting

The `desktopCrash` HTTPS function accepts diagnostic reports from the Windows
and Linux apps. It writes sanitized reports to the Firebase project's
`defyx-desktop-crash` log in Cloud Logging. Android, Android TV, iOS, and macOS
report through their existing Firebase Crashlytics integrations.

The desktop app builds its endpoint from the same `FIREBASE_PROJECT_ID` as the
other platforms. It sends a saved report only while Share Diagnostics is
enabled, and retries if the function is unavailable, rate-limited, or unable
to write to Cloud Logging.

## Deploy the function

Use the Google Cloud project linked to the production Firebase app and a
Firebase CLI login with permission to deploy HTTP functions. The project needs
the Blaze plan. Set `DEFYX_FIREBASE_PROJECT` to the release builds' Firebase
project ID.

One-time setup for the function's service account:

```sh
gcloud iam service-accounts create defyx-crash-writer \
  --project "$DEFYX_FIREBASE_PROJECT"
gcloud projects add-iam-policy-binding "$DEFYX_FIREBASE_PROJECT" \
  --member "serviceAccount:defyx-crash-writer@${DEFYX_FIREBASE_PROJECT}.iam.gserviceaccount.com" \
  --role roles/logging.logWriter
```

From this directory, install, test, and deploy just the crash codebase:

```sh
npm --prefix functions ci
npm --prefix functions test
firebase deploy --project "$DEFYX_FIREBASE_PROJECT" --only functions:desktop-crash
```

The function is public and applies a per-instance write limit. It accepts a
bounded list of source locations and build metadata. Use Logs Explorer with
`log_id("defyx-desktop-crash")` to verify a desktop test crash.
