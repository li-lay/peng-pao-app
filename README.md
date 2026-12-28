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

## Docs

- [Report outline](docs/report/outline.md)
- [Demo script](docs/demo.md)
- [Verification](docs/verification.md)
- [Architecture decisions](docs/adr/)
