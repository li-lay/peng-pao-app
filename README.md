# Peng Pao — Pomodoro Timer (Flutter)

Course assignment (Flutter course): a mobile Pomodoro timer. **peng-pao** (ប៉េងប៉ោះ) = tomato in Khmer.

**Status:** discovery closed (rounds 0 and 1, all defaults accepted), project scaffolded. Implementation plan in `docs/superpowers/plans/2026-12-27-peng-pao-v1.md` — awaiting approval; no feature code yet.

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
| 0006 | Web mirrors the mobile layout (not responsive desktop); framing detail open (R1.10) |
| 0007 | Latest stable everywhere: Flutter 3.50.4 / Dart 3.14.4 |
| 0008 | Repo `li-lay/peng-pao-app` (private), feature branch + PR, LILAY merges; LILAY builds locally |

## Layout

- `lib/`, `test/`, `web/`, `android/` — the Flutter app
- `notes/00-grill.md` — all questions with defaults; round 0 answers marked
- `notes/01-round1.md` — follow-ups from the round 0 answers (open ones still unchecked)
- `docs/adr/` — one file per decision

## Run

```bash
flutter pub get
flutter run -d chrome      # web, mobile-shaped
flutter run -d <android-device>
flutter analyze && flutter test
```
