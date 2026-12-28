# ADR 0016 — Release identity: version, APK naming and About dialog

**Status:** Accepted (2026-12-28)

## Context
LILAY asked for the app to feel official when released: release APKs with
proper product names instead of `app-<abi>-release.apk`, an identifiable
developer behind it, and an About dialog in Settings. The cloud box has no
Android SDK, so any Gradle change cannot be verified here; the Android build
is LILAY's.

## Decision
- **Version:** `pubspec.yaml` carries `1.2.0+2` (features added since
  `1.0.0+1`); Android `versionName`/`versionCode` follow from it.
- **APK naming via Gradle:** Flutter's `CopyFlutterApksTask` hard-codes
  `app-<abi>-release.apk` under `build/app/outputs/flutter-apk/` and
  flutter_tools expects those files, so they are not renamed or moved.
  Instead `android/app/build.gradle.kts` hooks every `copyFlutterApks*` task
  (`tasks.configureEach { ... doLast { ... } }`) and copies each produced
  `app-*.apk` next to itself as `peng-pao-<version>[-<abi>].apk`, deriving the
  ABI from the Flutter file name and stripping the build-mode suffix. Thus
  `flutter build apk --release --split-per-abi` writes
  `peng-pao-1.2.0-arm64-v8a.apk`, `peng-pao-1.2.0-armeabi-v7a.apk`,
  `peng-pao-1.2.0-x86_64.apk`, and the unsplit build writes
  `peng-pao-1.2.0.apk`. No AGP output-renaming internals are touched.
- **Identity metadata:** `applicationId` stays `dev.lilay.peng_pao_app`;
  `web/index.html` gains `<meta name="author" content="LILAY">` and
  `<link rel="author" href="https://lilay.dev">`; README gains an `## Author`
  section linking lilay.dev, github.com/li-lay and Telegram @ImLiLay, and a
  short `## Release build` line for `flutter build apk --release --split-per-abi`.
- **About dialog (lands in Task 2 on this branch):** a Settings tile at the
  bottom opens a dialog with a centered rounded `assets/branding/icon.png`
  logo, `Peng Pao - <version>` beneath it (version via `package_info_plus`,
  behind an injectable provider), developer LILAY, and three tappable links —
  GitHub https://github.com/li-lay, Telegram https://t.me/ImLiLay, Website
  https://lilay.dev — via `url_launcher` behind an injectable provider so
  tests never touch the platform. All strings go through l10n (en + km).

## Consequences
- Release APKs are obtained with `flutter build apk --release --split-per-abi`
  and carry product names alongside Flutter's internal `app-*.apk` files.
- The Gradle copy hook is **unverified on the cloud box** (no Android SDK);
  LILAY exercises it locally with `flutter build apk --release --split-per-abi`.
- Release signing is left as the existing debug-key fallback; no signing
  configuration or key management is introduced here.
- The About dialog depends on `package_info_plus` and `url_launcher`, added in
  Task 2.
