# ADR 0009 — v1 scope and UX (ring 1 + round 0 defaults accepted)

**Status:** Accepted (2026-12-27)

## Context
LILAY answered `default on all` for every question still open in `notes/00-grill.md`
and `notes/01-round1.md`. This ADR records the behavioural defaults the plan is
built on, so the plan can cite one place.

## Decision
**Timer behaviour**
- Cycle: work 25 / short break 5 / long break 15; long break after every 4 work
  sessions; all four numbers configurable.
- Durations clamp to 1..180 minutes; sessions-before-long-break clamps to 2..8.
- A skipped work session does not count toward the long-break cycle. A manually
  finished session (`finishEarly`) counts like a completed one.
- Next phase always starts **idle** — no auto-start.
- Cold start restores a running/paused session from a snapshot; if its deadline
  already passed, the session is recorded as completed at the deadline time and the
  app shows a dismissable "while you were away" summary (R1.9 = b).

**Data**
- `shared_preferences`: settings (`AppSettings`) + active-session snapshot.
- `drift` schema v1: `tasks`, `sessions` (startedAt, endedAt, phase,
  plannedSeconds, actualSeconds, outcome, taskId nullable FK with
  `onDelete: setNull`).
- History kept forever; "Clear history" behind a confirm dialog. Local only.

**Notifications**
- Android: ongoing chronometer notification while running (shown in foreground and
  background), cleared on pause/reset/complete; separate high-importance
  notification scheduled at the deadline; rationale dialog on first session start,
  silent degradation if denied.
- Web: no running notification, no scheduling (browsers cannot); in-tab
  notification + chime at phase end, permission requested from the user gesture
  that starts the session.
- Chime: one bundled asset, played in-app at phase end (Android + web).

**UI**
- English only, no localisation. Custom dark-first theme with light/system
  options. Circular progress arc on the timer screen. Bottom navigation with four
  destinations: Timer, Tasks, Stats, Settings.
- Tasks: CRUD list, one task can be marked "focusing on"; sessions recorded with
  that task id.
- Stats: today + last-7-days completed counts and focus minutes, a bar chart of
  the last 7 days (`fl_chart`), recent-session list, clear history.
- Web: the whole app sits inside a phone shell (430 logical px wide, rounded
  bezel, shadow) on a dark page (R1.10 = b).

**Repo / process**
- Conventional Commits; three branches: `feat/core`, `feat/ui`, `docs/report`;
  LILAY merges each PR.
- Tests: timer-engine unit tests only (+ the repository/settings tests that come
  with the persistence task), no coverage bar, no CI.

## Consequences
- No auto-start, no localisation, no sync, no iOS, no widgets/golden/integration
  tests — out of scope for v1.
- Every feature above is traceable to a plan task in
  `docs/superpowers/plans/2026-12-27-peng-pao-v1.md`.
