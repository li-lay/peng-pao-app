# ADR 0004 — State management: Riverpod

**Status:** Accepted (2026-12-27)

## Context
E1: state management. The timer is a stream-like value derived from a deadline;
the rest of the app is derived state (phase, cycle count, history, settings).

## Decision
Option **(a)**: `flutter_riverpod` 3.5.x. Codegen of providers is **not** assumed
— hand-written `Notifier`/`AsyncNotifier` providers unless R1.11 flips it.
The timer engine stays a pure Dart class with no Flutter imports (E3 default).

## Consequences
- Riverpod 3.x API differs from the 2.x tutorials on the web — check the 3.x
  migration notes, not blog posts.
- Providers over pure engine + repository interfaces keeps widget tests light.
