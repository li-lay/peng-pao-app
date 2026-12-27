# ADR 0012 — Auto-start: both directions, off by default

**Status:** Accepted (2026-12-27)

## Context
LILAY asked for "automatically start break (off by default)" and then chose option
(b): **both directions** — a finished break also auto-starts the next work phase.

## Decision
- `AppSettings.autoStartNextPhase` (bool, default `false`), persisted with the rest
  of the settings, toggled from Settings.
- When it is on, a **natural** completion (the deadline was reached) immediately
  starts the next phase (idle → running) after the session is recorded and the
  completion side effects ran. Both directions: work → break and break → work,
  long break included.
- Manual completions (`skip`, `finishEarly`) never auto-start — the user is
  driving those.
- The engine is unchanged: auto-start is a controller concern (call `start()` after
  `_handleCompletion` when the flag is on and the completion was natural).
- On Android the next phase schedules its own exact alarm and chronometer
  notification exactly like a manual start; on web the chime + in-tab
  notification fire per phase as today.

## Consequences
- Auto-start chains must respect the existing generation guard so a user tap
  during the awaits is not clobbered.
- Controller tests cover: on + natural → next phase running; off → idle;
  skip/finishEarly → never auto-starts.
