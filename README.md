# Peng Pao — Pomodoro Timer (Flutter)

Course assignment (Flutter course): a mobile Pomodoro timer. **peng-pao** (ប៉េងប៉ោះ) = tomato in Khmer.

**Status:** v1 implemented, awaiting on-device verification.

## Targets

- **Android** — primary target, runs on a real phone.
- **Web** — same mobile layout, phone-sized viewport. Built and run locally by LILAY (no hosting, no CI).

## Decisions (see `docs/adr/`)

| # | Decision |
|---|---|
| 0001 | Graded on visible features + report/demo; tests = timer-engine unit tests only, no coverage gate |
| 0002 | Timer counts from a persisted wall-clock deadline, recomputed on resume/cold start |
| 0003 | `shared_preferences` for settings, `drift` (+ `drift_flutter`) for history, local only |
| 0004 | `flutter_riverpod` 3.x, pure-Dart timer engine with no Flutter imports |
| 0005 | `flutter_local_notifications` 23.x: ongoing chronometer notification during a session + a separate notification at phase end |
| 0006 | Web mirrors the mobile layout (not responsive desktop), inside a phone shell; local builds only |
| 0007 | Latest stable everywhere: Flutter 3.50.4 / Dart 3.14.4 |
| 0008 | Repo `li-lay/peng-pao-app` (private), feature branch + PR, LILAY merges; LILAY builds locally |
| 0009 | v1 scope and UX: cycle 25/5/15, long break every 4, no auto-start, cold-start restore, four tabs, stats, themes |
| 0010 | Android build constraints from notifications 23: `compileSdk = 37`, `minSdk = 24`, desugaring, portrait only |

## Layout

- `lib/`, `test/`, `web/`, `android/` — the Flutter app
- `notes/00-grill.md` — all questions with defaults; round 0 answers marked
- `notes/01-round1.md` — follow-ups from the round 0 answers (open ones still unchecked)
- `docs/adr/` — one file per decision
- `docs/report/outline.md` — report skeleton citing the ADRs and tests
- `docs/demo.md` — demo script and screenshot checklist
- `docs/screenshots/` — screenshots linked below

## Run

```bash
flutter pub get
flutter run -d chrome         # web, mobile-shaped
flutter run -d <android-device>
flutter build web --release   # release build in build/web/
flutter analyze && flutter test
```

**Android build note:** needs Android SDK platform 37 (`compileSdk = 37` per ADR 0010, `minSdk = 24`). Android builds are done on LILAY's machine; there is no Android SDK on the cloud box.

## Screenshots

Captured per the checklist in `docs/demo.md`; files live in `docs/screenshots/`. The two Android shots are captured on device.

| Timer — idle | Timer — running |
|---|---|
| ![Timer, idle](docs/screenshots/web-timer-idle.png) | ![Timer, running](docs/screenshots/web-timer-running.png) |

| Tasks | Stats | Settings |
|---|---|---|
| ![Tasks](docs/screenshots/web-tasks.png) | ![Stats](docs/screenshots/web-stats.png) | ![Settings](docs/screenshots/web-settings.png) |

| Android — running notification | Android — phase-end notification |
|---|---|
| ![Running notification](docs/screenshots/android-notification-running.png) | ![Phase-end notification](docs/screenshots/android-notification-done.png) |
