# Peng Pao v1 — Report Outline

**Status:** skeleton — headings, content notes and the sources that feed each section. Fill in prose at report-writing time; nothing here is final wording.

**Sources:** `docs/adr/0001..0010`, `notes/00-grill.md`, `notes/01-round1.md`, `docs/superpowers/plans/2026-12-27-peng-pao-v1.md`, `docs/demo.md`.

| § | Section | Fed by |
|---|---|---|
| 1 | Introduction | ADR 0006, 0007, 0008 |
| 2 | Requirements | ADR 0001, 0009 |
| 3 | Design | ADR 0002, 0003, 0004, 0009, 0010 |
| 4 | Decisions summary | ADR 0001–0010 |
| 5 | Testing | ADR 0001, 0002, 0003, 0004 |
| 6 | Demo | ADR 0001 (R1.2), 0005 |
| 7 | Limitations | ADR 0002, 0005, 0006, 0009, 0010 |
| 8 | Future work | ADR 0001, 0009, 0010 |

---

## 1. Introduction

- What: **peng-pao** (ប៉េងប៉ោះ, Khmer for "tomato") — a Pomodoro timer built with Flutter for Android and web (ADR 0008, 0006). The web build mirrors the mobile layout inside a phone shell (430 logical px column, ADR 0006).
- Flutter 3.50.4 / Dart 3.14.4; package `peng_pao_app`, applicationId `dev.lilay.peng_pao_app` (ADR 0007, 0008).
- How to run (from `README.md`):
  - `flutter pub get`
  - `flutter run -d chrome` — web, mobile-shaped
  - `flutter run -d <android-device>` — Android; needs Android SDK platform 37 (ADR 0010)
  - `flutter build web --release` — release build in `build/web/`
  - `flutter analyze && flutter test`
- Builds are local: LILAY runs on his Fedora box and Android phone; no hosting, no CI (ADR 0008, 0006).

## 2. Requirements

- Grading is on **visible features + report/demo** (ADR 0001); tests are an engine safety net, not a coverage gate.
- Must-haves from the lecturer (A3 in `notes/00-grill.md`, default accepted): **classic Pomodoro cycle 25/5/15 + task list + history log** (ADR 0009).
  - Cycle: work 25 / short break 5 / long break 15, long break after every 4 work sessions; all four numbers configurable; durations clamp 1..180 min, cycle length clamps 2..8 (ADR 0009).
  - Tasks: CRUD list, one task selectable as the current focus task; sessions record that task id (ADR 0009).
  - History: every finished phase recorded; stats screen shows today + last 7 days completed counts, focus minutes, a 7-day bar chart and recent sessions (ADR 0009).
- Stretch taken: statistics screen only (A6 default, ADR 0009).
- Non-functional constraints: no auto-start; English only; local-only data; Android + web only (ADR 0009).

## 3. Design

### 3.1 Timer engine state machine

Pure-Dart engine in `lib/core/timer/pomodoro_engine.dart` (no Flutter, material_ui, drift or shared_preferences imports; clock injected as `DateTime Function() now`) — ADR 0004, 0002.

States: `TimerStatus.idle | running | paused`; phases: `PomodoroPhase.work | shortBreak | longBreak`; outcomes: `SessionOutcome.completed | completedEarly | skipped`.

```
                start()                pause()            resume()
  [ idle ] ----------------> [ running ] ------> [ paused ] -------> [ running ]
     ^                            |                                       |
     |                            | tick(now)?  no: repaint only          |
     |                            v deadline reached / skip() / finishEarly()
     |                 PhaseCompletion recorded (endedAt = deadlineAt
     |                 when the deadline passed, else now) + chime +
     |                 end notification; advancePhase() picks next phase
     +---------------------------- [ next phase, ALWAYS idle ]
```

- `start()` stamps `startedAt = now`, `deadlineAt = now + phaseLength`.
- Remaining = `deadlineAt - now`, clamped to `0..phaseLength`; a backwards clock jump can never overflow remaining (ADR 0002 and Review Focus 1).
- `pause()` freezes remaining and clears the deadline; `resume()` re-anchors `deadlineAt = now + remaining`.
- `reset()` returns to idle at full length, keeps the phase and the completed-work counter.
- `skip()` records `skipped` (zero actual time when idle) and moves on; a skipped work phase does not count toward the long-break cycle.
- `finishEarly()` records `completedEarly` and counts like a completed work session; a no-op when idle.
- `advancePhase()`: work → short break (increment counter) or long break (reset counter to 0) when `completedWorkSessions + 1 >= sessionsBeforeLongBreak`; break → work (counter kept).
- Restore (`PomodoroEngine.restored`): idle snapshot rebuilds its phase length from current config; a future deadline resumes running; a past deadline completes at the stored deadline time (ADR 0002, 0009).

### 3.2 Architecture (ASCII)

```
┌───────────────────────────────────────────────────────────────┐
│ UI — lib/features/*/*_screen.dart                             │
│  TimerScreen   TasksScreen   StatsScreen   SettingsScreen     │
│  HomeShell: NavigationBar — Timer / Tasks / Stats / Settings  │
└───────────────┬───────────────────────────────────────────────┘
                │ watch / call — Riverpod 3 providers (hand-written)
┌───────────────▼───────────────────────────────────────────────┐
│ Controllers — lib/features/*/*_controller.dart                │
│  TimerController  TasksController  StatsController            │
│  SettingsController                                           │
├───────────────────────────────────────────────────────────────┤
│ Core — pure Dart: PomodoroEngine, advancePhase, PhaseConfig,  │
│ TimerState (JSON), PhaseCompletion, duration_format           │
├──────────────────────────────┬────────────────────────────────┤
│ Persistence                  │ Platform services              │
│  AppDatabase (drift v1)      │  NotificationService           │
│   tasks, sessions            │   (permission, scheduled end   │
│  ActiveSessionStore          │    alert, ongoing chronometer) │
│  SettingsRepository          │  ChimePlayer                   │
│  (shared_preferences)        │                                │
└──────────────────────────────┴────────────────────────────────┘
        main.dart: prefs + notifications bootstrap, ProviderScope
        overrides → app.dart: MaterialApp, AppTheme, PhoneFrame
```

### 3.3 Data model

`shared_preferences` (ADR 0003, 0009):
- `AppSettings` JSON — `config` (`PhaseConfig`: `workMinutes`, `shortBreakMinutes`, `longBreakMinutes`, `sessionsBeforeLongBreak`), `themeMode` (system/light/dark), `notificationsPrompted`. Corrupt JSON falls back to defaults.
- Active-session snapshot — `TimerState` JSON (`phase`, `status`, `remaining`, `phaseLength`, `startedAt`, `deadlineAt`, `completedWorkSessions`). Corrupt or inconsistent snapshots load as `null` (idle).

`drift` schema v1, database `peng_pao` (ADR 0003, 0009):
- `tasks`: `id` PK autoincrement, `title` text 1..120, `isDone` bool default false, `createdAt` datetime.
- `sessions`: `id` PK autoincrement, `startedAt`, `endedAt`, `phase` intEnum, `plannedSeconds`, `actualSeconds`, `outcome` intEnum, `taskId` nullable FK → `tasks.id` with `onDelete: setNull`. `PRAGMA foreign_keys = ON` in `beforeOpen`.
- Web opens it via `sqlite3.wasm` + `drift_worker.dart.js`; history is kept forever, cleared only via "Clear history" behind a confirm dialog.

## 4. Decisions summary (ADR 0001–0010)

| # | Decision | ADR |
|---|---|---|
| 0001 | Scope is graded on visible features + report/demo; tests = engine unit tests only, no coverage gate or CI | `0001-graded-scope-features-and-report.md` |
| 0002 | Timer counts from a persisted wall-clock deadline, re-derived on resume/cold start; clock tampering out of scope | `0002-deadline-based-timer.md` |
| 0003 | Storage: `shared_preferences` for settings + snapshot, `drift` (+ `drift_flutter`) for tasks/sessions, local only | `0003-persistence-prefs-and-drift.md` |
| 0004 | State: `flutter_riverpod` 3.x with hand-written providers; timer engine pure Dart, no Flutter imports | `0004-state-riverpod.md` |
| 0005 | Notifications: `flutter_local_notifications` 23.x — ongoing chronometer notification while running + separate scheduled end alert; web degrades silently | `0005-notifications-local.md` |
| 0006 | Web mirrors the mobile layout (phone-shaped column, phone shell), not a responsive desktop UI; local builds only | `0006-web-mobile-shaped.md` |
| 0007 | Latest stable everywhere: Flutter 3.50.4 / Dart 3.14.4 and pinned deps | `0007-latest-stable-pins.md` |
| 0008 | Repo `li-lay/peng-pao-app` (private), `peng_pao_app` / `dev.lilay`, feature branch + PR, LILAY merges and builds | `0008-repo-naming-and-build-ownership.md` |
| 0009 | v1 scope and UX: cycle 25/5/15, long break every 4, clamps 1..180 / 2..8, no auto-start, cold-start restore + "while you were away" summary, four tabs, stats, themes | `0009-v1-scope-and-ux.md` |
| 0010 | Android build constraints from notifications 23: `compileSdk = 37`, `minSdk = 24`, desugaring, multidex, permissions/receivers, portrait only, `material_ui` imports | `0010-android-build-constraints.md` |

## 5. Testing

41 unit tests, all passing (`flutter test`). No widget, golden or integration tests (ADR 0001).

### 5.1 Timer engine — `test/core/timer/pomodoro_engine_test.dart` (20)

| Test | What it pins |
|---|---|
| `starts idle on work with the full phase length` | initial state: work, idle, 25:00 |
| `start sets startedAt and a deadline one phase length ahead` | deadline = now + phase length |
| `tick before the deadline only updates remaining` | countdown derives from deadline; no completion early |
| `tick at the deadline completes the work phase and moves to a short break` | phase transition + completion at deadline |
| `a deadline missed while the app was dead is recorded at the deadline time` | `endedAt == deadlineAt` after a cold miss |
| `four completed work phases earn a long break and reset the counter` | long-break cadence and counter reset |
| `pause freezes the remaining time and resume re-anchors the deadline` | pause/resume deadline math |
| `reset returns to idle at full length and keeps the phase` | reset keeps phase, clears progress |
| `skipping work does not count toward the long break` | skipped work ≠ completed work |
| `skipping an idle phase records zero actual time` | idle skip has `actualSeconds == 0` |
| `finishEarly counts as a completed work session` | early finish increments the cycle |
| `finishEarly on an idle phase is a no-op` | no phantom completion |
| `skipping a break returns to work and keeps the counter` | break skip preserves work count |
| `tick while idle or paused changes nothing` | ticks are no-ops outside running |
| `a restored idle snapshot rebuilds its phase length from the config` | idle restore honours edited durations |
| `a restored snapshot with a future deadline resumes running` | cold-start resume |
| `a restored snapshot past its deadline completes at the stored deadline` | overdue restore records once at the deadline |
| `clock jumping backwards never overflows remaining` | remaining clamped to phase length |
| `PhaseConfig clamps minutes and cycle length, and round-trips JSON` | bounds 1..180 / 2..8 and JSON |
| `TimerState round-trips JSON` | snapshot serialisation |

### 5.2 Active-session store — `test/core/timer/active_session_store_test.dart` (5)

- `saves and loads a running session`
- `saving an idle state round-trips phase, counter and phase length`
- `corrupt snapshot loads as null`
- `running snapshot without a deadline loads as null`
- `paused snapshot with zero remaining loads as null`

### 5.3 Persistence — `test/core/db/` and `test/core/settings/` (10)

`session_repository_test.dart`:
- `stats counts completed work sessions for today and the last 7 days`
- `clearAll empties sessions and keeps tasks`
- `record drops a task id that no longer exists`
- `record keeps an existing task id`
- `watchRecent returns newest first and respects the limit`

`task_repository_test.dart`:
- `create, rename, setDone and watchAll order`
- `deleting a task clears the session link but keeps the session`

`settings_repository_test.dart`:
- `load returns defaults when nothing is stored`
- `save then load round-trips every field`
- `corrupt stored JSON falls back to defaults`

### 5.4 Timer controller — `test/features/timer/timer_controller_test.dart` (6)

- `overdue pause completes naturally without a duplicate alert or chime`
- `overdue skip completes naturally instead of skipping`
- `overdue finishEarly completes naturally instead of finishing early`
- `early skip cancels the pending alert before showing and chimes`
- `a failed session insert still runs completion cleanup`
- `starting a new phase during completion awaits is not clobbered`

### 5.5 What is not tested

No widget/golden tests for the four screens, no integration test on a device, no notification-delivery test (Android plugin behaviour is verified by hand on LILAY's phone — `docs/demo.md`).

## 6. Demo

- Script and screenshot checklist: `docs/demo.md`.
- Sequence: start focus → background the app → see the ticking (chronometer) notification on Android → phase ends with notification + chime → select a task → stats update → theme switch.
- Screenshots live in `docs/screenshots/` (`web-timer-idle.png`, `web-timer-running.png`, `web-tasks.png`, `web-stats.png`, `web-settings.png`, `android-notification-running.png`, `android-notification-done.png`) and are linked from `README.md`.

## 7. Limitations

- **Web cannot notify a closed tab** — no running notification and no scheduling in browsers; only an in-tab notification + chime while the tab is open, with permission asked from the user gesture that starts the session (ADR 0005, 0009). A backgrounded web tab recomputes from the deadline when focused, so the clock stays right.
- **No auto-start** — the next phase always begins idle; the user presses Start for each phase (ADR 0009).
- **Clock tampering is out of scope** — changing the device clock shifts the remaining time (ADR 0002, B5).
- **Android-only notifications** — ongoing chronometer and scheduled end alert are Android only; no iOS or desktop target at all; Android builds are verified only on LILAY's machine and need SDK platform 37 (ADR 0008, 0010).
- **Silent degradation** — denying notification permission leaves the timer and UI working, without alerts.
- **No localisation** (English only), **no sync/accounts**, **no export**, **history kept forever** except manual "Clear history" (ADR 0009).
- **Tests are engine-focused** — no widget/golden/integration tests, no coverage gate, no CI (ADR 0001).
- **Local only** — no hosting or deploy pipeline (ADR 0006, 0008).

## 8. Future work

- Optional auto-start / auto-advance toggle; notification actions (start break, snooze); configurable chime.
- Tighter cold-start "while you were away" history (multiple missed phases) and interrupted-session outcomes.
- iOS and Linux desktop targets; Khmer/English localisation.
- Richer stats (per-task totals, streaks, CSV export); task ordering/due dates.
- Widget/golden tests for the four screens, a device integration test for notifications, and CI running `flutter analyze` / `flutter test` / `flutter build web`.
- Periodic dependency refresh away from the pinned majors (Riverpod 3, notifications 23, drift 2.36 — ADR 0007).
