# Peng Pao — Pomodoro Timer (Flutter)

Course assignment (Flutter course): a mobile Pomodoro timer. **peng-pao** (ប៉េងប៉ោះ) = tomato in Khmer.

**Status:** v1.1 implemented, awaiting on-device verification.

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
| 0011 | Localisation: English + Khmer via official `gen-l10n` ARB files, `AppLanguage` setting (en/km only, no System), bundled Noto Sans Khmer fallback |
| 0012 | Auto-start next phase: both directions (work → break and break → work), off by default, natural completions only |
| 0013 | Settings UX: clock-style `CupertinoTimerPicker` wheel sheets for durations (1..180 min) and sessions (2..8), language and theme segments, auto-start switch |
| 0014 | Branding: generated tomato-ring icon (`scripts/generate_icon.py` + `flutter_launcher_icons`), Khmer wordmark ប៉េងប៉ោះ, Khmer launcher label and web title |
| 0015 | Drop the screenshot checklist and video take from the docs |

## Layout

- `lib/`, `test/`, `web/`, `android/` — the Flutter app
- `lib/l10n/` — English and Khmer ARB catalogues (`app_en.arb`, `app_km.arb`) and generated localisations
- `assets/fonts/` — bundled Noto Sans Khmer font (OFL)
- `assets/branding/` — generated app icon sources (`icon.png`, `icon_foreground.png`)
- `scripts/` — `generate_icon.py`, the PIL source for the brand icon
- `flutter_launcher_icons.yaml` — Android/web launcher icon generation config
- `notes/00-grill.md` — all questions with defaults; round 0 answers marked
- `notes/01-round1.md` — follow-ups from the round 0 answers (open ones still unchecked)
- `docs/adr/` — one file per decision
- `docs/report/outline.md` — report skeleton citing the ADRs and tests
- `docs/demo.md` — demo script

## Run

```bash
flutter pub get
flutter run -d chrome         # web, mobile-shaped
flutter run -d <android-device>
flutter build web --release   # release build in build/web/
flutter analyze && flutter test
```

**Android build note:** needs Android SDK platform 37 (`compileSdk = 37` per ADR 0010, `minSdk = 24`). Android builds are done on LILAY's machine; there is no Android SDK on the cloud box.
