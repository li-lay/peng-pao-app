# ADR 0003 — Storage: shared_preferences for settings, drift for history

**Status:** Accepted (2026-12-27)

## Context
D1: storage layer. Settings are a handful of scalars; session history is a
growing, queried table (stats screen, task links) that must work on Android and
web.

## Decision
Option **(a)**: `shared_preferences` for settings/flags, `drift` (v2.36.x) for
the session/task tables, opened via `drift_flutter` for platform setup. Versioned
schema from day one (D6 default). Local only, no sync (D2 default).

## Consequences
- Web needs the sqlite3 wasm + drift worker assets in `web/` (round 1, R1.13).
- `sqlite3_flutter_libs` is EOL (`0.6.0+eol`) — do not depend on it; drift_flutter
  carries the native library.
- Queries are testable against an in-memory `NativeDatabase.memory()`.
