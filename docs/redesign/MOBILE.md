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

All build with the Flutter version in `.fvmrc`, **3.50.3** since 2026-12-21: the two workflows
read it, and the web `Dockerfile` downloads that release, because `ghcr.io/cirruslabs/flutter`
stopped at 3.44.0. The Cloud Build `_FLUTTER_IMAGE` (template, or a `substitutions:` line in
`settings/multitecweb.yaml`) still points at a cirruslabs image and has to move with it.

What it took to build with Flutter 3.44 (2026-11-29): Android Gradle Plugin 8.3.0 → 8.11.1
and Kotlin 1.8.22 → 2.1.20 (Flutter's floor is AGP 8.6); the Gradle 8.14.3 wrapper jar is now
committed (the one Flutter writes on a runner is broken); iOS deployment target 15.0 in the
Xcode project, as the Podfile and Firebase already required.

What it took to build with Flutter 3.50 (2026-12-21): Gradle 9.5.0, Android Gradle Plugin 9.3.1,
Kotlin 2.4.20 and google-services 4.6.0 (Flutter's floor is Gradle 9.3.1 and AGP 9.1.1); built-in
Kotlin instead of the `kotlin-android` plugin, Java 17, `proguard-android-optimize.txt` (AGP 9
drops `proguard-android.txt`), minSdk from Flutter (24), and shared_preferences_android 2.5.5,
the first that no longer applies the Kotlin Gradle Plugin.

Both are **build-only**. Nothing goes to Google Play or the App Store until store accounts exist.

### Android signing

`<signing>` in the artifact name tells you what you downloaded:

- `release`: the four secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
  `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PRIVATE_KEY_PASSWORD` exist. Store-ready.
- `debug`: they do not. The release build is signed with the runner's debug key. It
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

**Live since 2026-11-29 (M-8).** Secrets `multitec-app-upload-keystore` and
`multitec-app-upload-key-properties` in `multitecweb`; every Cloud Build APK/AAB is
`release-signed` with the upload key: RSA 4096, alias `upload`, valid to 2056-11-29,
`CN=Multitec App, O=Asociacion Multitec`. Certificate SHA-1
`bdf17c396f8f13576a1c51c94c9880a805d36e46`, SHA-256
`3e998cc587b99b84c7b17ab2da868a7cf4746d2bc1d34d95eeabef57228cd39d` (both on the Firebase
Android app). A second copy lives on quantumpc (`~/.config/qpc-android/`, mode 0600). When
the app goes to Play with Play App Signing, add Play's app-signing certificate to the
Firebase app too: store installs are signed with that one, not with this upload key.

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

## Sign-in and data on mobile (M-6, 2026-11-29)

Mobile does **not** use IAP. The phone apps talk to their own host, from the same image as
the web (ADR 0118 in quantumpc-management-agent):

| | Web | Android / iOS |
|---|---|---|
| Host | `https://app.multitecua.com` (`mt-app`, IAP) | `https://api.multitecua.com` (`mt-api`, public) |
| Identity | IAP-signed `X-Goog-IAP-JWT-Assertion` | `Authorization: Bearer <Firebase ID token>` |
| Firebase | none | project `multitecweb`, app `com.multitec.app` |
| Server mode | `MT_AUTH_MODE=iap` | `MT_AUTH_MODE=firebase` |

- The `app` Cloud Build rolls each image out to both services (`cloudbuild.companion_service`
  in `multitec-terrafrom`), so both hosts always run one commit.
- The api host accepts only a Firebase ID token of `multitecweb` from **Google sign-in**, with
  `email_verified` and an `@multitecua.com` email, enforced by the server
  (`server/app/identity.py`, `FirebaseVerifier`; checks listed in `server/README.md`). An IAP
  header there is refused; it serves no web files; calls are limited per uid.
- The app (`lib/core/constants/environment.dart`): on Android/iOS, unless `MT_DEMO=true`, it
  always uses the member API, default `https://api.multitecua.com/api`
  (`--dart-define=MT_API_BASE_URL=...` only to point elsewhere). No demo repository is
  registered in a phone build. Every call gets a fresh ID token; a 401 is retried once with a
  forced refresh (`auth_interceptor.dart`).
- Firebase config: `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`,
  `lib/firebase_options.dart`, from the apps Terraform registered (`firebase.android_apps`,
  `firebase.apple_apps` in `settings/multitecweb.yaml`). The old `multitec-app-prod` project is
  not used: nobody in the association can read it.

### What a member still needs before signing in on a phone

1. ~~Google provider on in `multitecweb`~~ **done by Sergio before 2026-11-30** (one click, no API exists for it): Firebase
   console → project `multitecweb` → Authentication → Sign-in method → Add provider → Google →
   Enable, support email `direccion@multitecua.com`, Save. It uses the web OAuth client Firebase
   created when the Android app was registered. The OAuth consent screen of the project is
   internal (`multitecua.com` accounts only), which is what we want.
2. ~~A stable signing key and its fingerprints~~ **done 2026-11-29** (backlog M-8): the
   Cloud Build APK is signed with the upload key, and its SHA-1/256 are on the
   `com.multitec.app` Firebase app (see Android signing above).

3. **Its own Android API key** (done 2026-11-30, S-8). Firebase had linked the Android
   app to the project's old `multitec-app-maps-api-debug` key (Static Maps only, an old
   debug certificate), so Google answered 403 "Requests from this Android client
   application com.multitec.app are blocked" and sign-in failed. Terraform now gives the
   app the key `firebase-android-com-multitec-app` and links it to the Firebase app
   (`own_api_key: true` in `settings/multitecweb.yaml`). It allows only Identity Toolkit,
   Secure Token, Installations and App Check, and has **no Android app restriction on
   purpose**: Google sign-in opens Firebase's web handler
   (`multitecweb.firebaseapp.com/__/auth/handler`) in the browser with this key, and with
   a package + SHA-1 limit every call from that page got 403 `API_KEY_ANDROID_APP_BLOCKED`
   (tried 2026-11-30, multitec-terrafrom d5b80ab). `android/app/google-services.json` and
   `lib/firebase_options.dart` carry the key; `test/core/firebase_android_config_test.dart`
   keeps the two in step. A new signing certificate (Play App Signing) still goes into the
   app's `sha1_hashes` for its Android OAuth client.

With all three done, the release APK (v2.0.0-beta.1, S-8) takes "Continuar con Google" to
Google's sign-in page. A complete sign-in with a real member account on a phone was not
checked by an agent (password and 2FA). App Check is not on yet (its blocker,
the stable key of point 2, is gone since M-8).
