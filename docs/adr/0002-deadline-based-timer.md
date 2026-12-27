# ADR 0002 — Timer counts from a persisted wall-clock deadline

**Status:** Accepted (2026-12-27)

## Context
B1: what happens to a running session when the app is backgrounded or killed.
A counter in memory stops when Android throttles the process; the Pomodoro would
be silently wrong the moment the user switches to their notes.

## Decision
Option **(c)**: the session stores `startedAt` + `deadlineAt` (wall clock) on
disk. Remaining time is always `deadlineAt - now`, re-derived on every resume and
on cold start. A notification is scheduled at the deadline (ADR 0005) plus an
in-session end alert. Clock tampering is accepted as out of scope (B5).

## Consequences
- Timer engine is a pure-Dart state machine over `(deadlineAt, now)` — trivially
  unit-testable, no `Timer.periodic` as the source of truth (it only repaints).
- Cold start restores an in-progress session (B6 pending confirmation).
- Web tab throttling is a non-issue: background tabs recompute from the deadline.
- A missed deadline (app dead at the moment, relaunched later) must define
  behaviour — round 1.
