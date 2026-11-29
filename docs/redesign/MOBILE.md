# Mobile (Android, iOS): pipelines and what the apps can reach

## Pipelines

**Since 2026-11-29 Android builds on GCP Cloud Build**, and the GitHub workflows are
disabled (manual `workflow_dispatch` only, kept in case they are needed again; each file's
header says how to turn it back on).

| Pipeline | Runs on | Builds | Artifact |
|---|---|---|---|
| Cloud Build trigger `mt-app-android` (project `multitecweb`, template `cloudbuild_files/flutter-android.yaml` in `multitec-terrafrom`) | push to `main` that touches `lib/`, `android/`, `assets/`, `test/`, `pubspec.*`, `analysis_options.yaml` or `l10n.yaml` | `flutter analyze` + `flutter test` (gates), then `flutter build apk` + `appbundle`, `--release --flavor production -t lib/main_production.dart`, versionCode = minutes since 1970 | `gs://mt-multitecweb-flutter-artifacts/multitec-app/main/<sha>/` (kept 30 days) and `.../main/latest/`: `multitec-app-production-<versionCode>-<signing>-signed.{apk,aab}` + `BUILD-INFO.txt` |
| `.github/workflows/android.yml` | **disabled**, manual only | same APK + AAB, no gates | GitHub artifacts `multitec-android-production-{apk,aab}-<signing>-signed` |
| `.github/workflows/ios.yml` | **disabled**, manual only | `flutter build ios --release --no-codesign --flavor production -t lib/main_production.dart` | `multitec-ios-production-unsigned-app` (zipped `Runner.app`) |

Download the newest APK: `gcloud storage ls gs://mt-multitecweb-flutter-artifacts/multitec-app/main/latest/`
then `gcloud storage cp` it. Run a build by hand:
`gcloud builds triggers run mt-app-android --branch=main --region=europe-west1 --project=multitecweb`.

**iOS has no automatic build**: Cloud Build has no macOS workers. The recommended way back is
to re-enable `ios.yml` (GitHub's macOS runner); the options are in `cloudbuild_files/FLUTTER.md`
of `multitec-terrafrom`.

All pin Flutter **3.44.0**, the version in `ghcr.io/cirruslabs/flutter:stable` that the web
`Dockerfile` uses (checked 2026-11-29). When the web image moves, bump `_FLUTTER_IMAGE` (Cloud
Build template, or a `substitutions:` line in `settings/multitecweb.yaml`) and
`FLUTTER_VERSION` in the two workflows.

What it took to build with Flutter 3.44 (2026-11-29): Android Gradle Plugin 8.3.0 → 8.11.1
and Kotlin 1.8.22 → 2.1.20 (Flutter's floor is AGP 8.6); the Gradle 8.14.3 wrapper jar is now
committed (the one Flutter writes on a runner is broken); iOS deployment target 15.0 in the
Xcode project, as the Podfile and Firebase already required.

Both are **build-only**. Nothing goes to Google Play or the App Store until store accounts exist.

### Android signing

`<signing>` in the artifact name tells you what you downloaded:

- `release`: the four secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
  `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PRIVATE_KEY_PASSWORD` exist. Store-ready.
- `debug`: they do not (today). The release build is signed with the runner's debug key. It
  installs on a phone for testing; Google Play rejects it, and each run has a different debug
  key, so an update over an older CI build needs an uninstall first.

`android/app/build.gradle` picks the key in this order: `ANDROID_KEYSTORE_PATH` env vars (CI),
`android/key.properties` (a developer machine), else the debug key.

On **Cloud Build** (the live pipeline) the keystore goes to Secret Manager instead: two
secrets (the raw `.jks`, and the `key.properties` text), `secretAccessor` for
`mt-app-android-build-sa`, and `_KEYSTORE_SECRET` / `_KEYSTORE_PROPERTIES_SECRET` in the
`app-android` block of `settings/multitecweb.yaml`. Steps in `cloudbuild_files/FLUTTER.md`
of `multitec-terrafrom`. The build exports the same `ANDROID_KEYSTORE_*` variables, so
`build.gradle` needs no change.

For the disabled GitHub workflow (the keystore itself is never committed):

```bash
base64 -w0 upload-keystore.jks | gh secret set ANDROID_KEYSTORE_BASE64 -R Multitec-UA/multitec-app
gh secret set ANDROID_KEYSTORE_PASSWORD -R Multitec-UA/multitec-app
gh secret set ANDROID_KEYSTORE_ALIAS -R Multitec-UA/multitec-app
gh secret set ANDROID_KEYSTORE_PRIVATE_KEY_PASSWORD -R Multitec-UA/multitec-app
```

### iOS

`--no-codesign` proves the app compiles. The zipped `.app` is **not installable**. Signing,
an `.ipa` and TestFlight need an Apple Developer account, its certificate and a provisioning
profile as secrets.

## Sign-in and data on mobile: what works today

Mobile does **not** use IAP. `lib/main_production.dart` starts Firebase (`bootstrap.dart`) and
the member signs in with Google through Firebase Auth, as before the redesign.

The member API (`server/`, `https://app.multitecua.com/api/v1`) **cannot serve the mobile apps
yet**:

- The whole site, `/api` included, sits behind Google IAP for browsers. A phone app has no IAP
  cookie, so IAP answers with a redirect to the Google login page, not JSON.
- The server trusts exactly one identity: the email in the IAP-signed
  `X-Goog-IAP-JWT-Assertion` header (`server/app/identity.py`). It ignores any other token,
  on purpose.
- The pipelines build without `MT_API_BASE_URL`, so the production mobile build shows the
  **demo data** in the subscription screens. It is a build check, not a release for members.

### Plan (not built yet)

Recommended: **the server accepts a Firebase ID token**.

1. Add a second route to the same service for mobile, e.g. `api.multitecua.com`, as a Cloud
   Run domain mapping or a load balancer backend **without IAP**. Only `/api/v1/*` is served
   there, never the web files. Terraform only (`multitec-terrafrom`, `settings/multitecweb.yaml`).
2. The app sends `Authorization: Bearer <Firebase ID token>` (the existing
   `auth_interceptor.dart` is the place). Build mobile with
   `--dart-define=MT_API_BASE_URL=https://api.multitecua.com/api`.
3. In `server/app/identity.py`, a `FirebaseVerifier` beside `IapVerifier`: check signature
   against Google's securetoken keys, `aud` = the Firebase project id, `iss`,
   expiry, and `email_verified == true`. The identity is still only the verified email, never
   an email from the client. IAP requests keep using the IAP header; a request is never
   accepted with neither.
4. Tests for both verifiers, including a token from another Firebase project and an
   unverified email.

Alternative: **IAP programmatic access** (an OAuth client allow-listed in IAP; the app gets a
Google ID token for that client and sends it as `Authorization: Bearer`). It keeps one front
door, but it needs a Google-only sign-in flow per platform and an extra OAuth client per app,
and IAP then rejects members who sign in with anything other than Google. More moving parts
for the same result, so it is second choice.

Until one of these is built, the web at `app.multitecua.com` is the members' app; the mobile
pipelines only keep Android and iOS compiling.
