# ADR 0007 — Pin to latest stable of Flutter and every dependency

**Status:** Accepted (2026-12-27)

## Context
LILAY: "make sure you use the latest stable of everything."

## Decision
Versions verified against the release feed and pub.dev on 2026-12-27:
- Flutter **3.50.4** (stable, released 2026-12-21) / Dart **3.14.4**
- flutter_riverpod 3.5.0, drift 2.36.0, drift_flutter 0.3.1, drift_dev 2.36.0
- flutter_local_notifications 23.2.0, shared_preferences 2.5.6
- flutter_lints 6.0.0, build_runner 2.17.2, path_provider 2.1.7, intl 0.20.3
- Not used: `sqlite3_flutter_libs` (0.6.0+eol, superseded by drift_flutter)

## Consequences
- Several of these are major-version jumps from the tutorials (Riverpod 3,
  notifications 23, drift 2.36) — API must be read from docs, not memory.
- Versions are re-checked at scaffold time; anything newer stable is taken.
- Flutter SDK is not yet on this box (H5 / R1.14).
