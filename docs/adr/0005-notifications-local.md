# ADR 0005 — End-of-session notification via flutter_local_notifications

**Status:** Accepted (2026-12-27)

## Context
F1: how the user is told a session ended while the app is backgrounded.
LILAY also asked for a **constant (ticking) timer visible in the notification**
— that is not what a scheduled notification does on its own.

## Decision
Option **(a)**: `flutter_local_notifications` 23.x. End-of-session alert is a
scheduled notification at `deadlineAt`. The "constant timer" notification
mechanism is a pending fork (R1.4): default recommendation is an **ongoing
notification with `usesChronometer` + `chronometerCountDown`** — Android renders
the countdown natively every second with no foreground service and no Dart
wakeups.

## Consequences
- Android 13+ `POST_NOTIFICATIONS` permission flow, plus exact-alarm permission
  if exact scheduling is used (R1.7).
- No foreground service is added unless R1.4 chooses (b).
- **Revised 2026-12-27 (R1.4 = a):** the ongoing notification uses `usesChronometer`
  + `chronometerCountDown` — one notification shows the remaining time ticking for
  the whole session, cleared on pause/reset/completion. Phase end fires a separate
  notification (title + "Break time" / "Back to work"), with sound + vibration.
- **Web has no equivalent**: browsers cannot schedule a notification for a closed
  tab. Web alert is at-most in-tab (R1.6, F3).
- **Revised 2026-12-27 (defaults accepted):** permission is requested from the
  rationale dialog shown on first session start, denial degrades silently (the app
  never blocks on it). On web the running notification is a no-op; only
  `showPhaseEnd` runs there, from the user gesture that started the session.
  A bundled chime plays in-app at phase end on both platforms.
