# Peng Pao — Pomodoro Timer

A Flutter Pomodoro timer for Android and web. **peng-pao** (ប៉េងប៉ោះ) is Khmer for tomato.

## Features

- 25/5/15 minute cycle: work, short break, long break every 4 sessions
- Deadline-based timer that keeps time across backgrounding and app kills
- Ongoing chronometer notification during a session, plus a phase-end alert
- Tasks and per-session history
- Stats with a 7-day sessions chart
- English / Khmer, Khmer default
- Optional auto-start for the next phase (both directions, off by default)
- Wheel-picker settings, plus minimal black/white light and dark themes
- About me dialog in Settings with the developer's links, a Source code link to the public repo, and the app logo and version at the bottom of Settings

## Requirements

- Flutter >= 3.47.0, Dart >= 3.14.0
- Android SDK platform 37 for the Android build (`minSdk = 24`)

## Run

```bash
flutter pub get
flutter run -d chrome         # web, mobile-shaped
flutter run -d <android-device>
flutter build web --release
flutter analyze && flutter test
```

## Author

LILAY — [lilay.dev](https://lilay.dev) · [github.com/li-lay](https://github.com/li-lay) · [github.com/li-lay/peng-pao-app](https://github.com/li-lay/peng-pao-app) · Telegram [@ImLiLay](https://t.me/ImLiLay)

## Release build

Release APKs are built with `flutter build apk --release --split-per-abi`; alongside Flutter's own `app-<abi>-release.apk` files in `build/app/outputs/flutter-apk/`, Gradle also writes properly named copies: `peng-pao-1.2.0-arm64-v8a.apk`, `peng-pao-1.2.0-armeabi-v7a.apk` and `peng-pao-1.2.0-x86_64.apk` (an unsplit `flutter build apk --release` writes `peng-pao-1.2.0.apk`).

## Docs

- [Report outline](docs/report/outline.md)
- [Demo script](docs/demo.md)
- [Verification](docs/verification.md)
- [Architecture decisions](docs/adr/)
