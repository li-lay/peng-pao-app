# ADR 0013 — Settings UX: clock-app wheel picker, language segments, auto-start switch

**Status:** Accepted (2026-12-27)

## Context
LILAY rejected the −/+ stepper rows ("use something more friendly and convenient")
and proposed the **native clock-app timer selector**.

## Decision
- Durations (work, short break, long break) are chosen with a **clock-style wheel
  picker** — `CupertinoTimerPicker` (`package:cupertino_ui/cupertino_ui.dart`,
  already a transitive dependency) in `CupertinoTimerPickerMode.hm`, opened from the
  row in a modal bottom sheet with Cancel / Done. Total clamped to 1..180 minutes.
- Sessions before long break uses the same wheel look (a single
  `ListWheelScrollView` over 2..8).
- The settings screen becomes: Language (SegmentedButton: English | ខ្មែរ),
  Auto-start next phase (SwitchListTile), Durations (three tappable rows showing
  the current value), Reset to defaults.
- The timer screen's cycle chip and everything else keep reading the same
  `PhaseConfig`; a running phase is never altered by an edit (existing
  pending-config behaviour).

## Consequences
- `cupertino_ui` becomes a direct dependency (already resolved transitively).
- The wheel is the only new widget; no new state management.
- Reset to defaults keeps `notificationsPrompted` and language handling per the
  existing reset rule (config + theme only).
