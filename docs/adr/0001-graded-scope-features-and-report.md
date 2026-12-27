# ADR 0001 — Scope is graded on visible features + report/demo

**Status:** Accepted (2026-12-27)

## Context
A1 asked what the course rubric grades. LILAY: **d (report/demo) and a (visible
features)** — architecture and tests are not graded.

## Decision
Build for a clean, impressive demo and a written report. Tests are a safety net
for the timer engine only, not a graded gate (see round 1, R1.1). The repo keeps
`docs/adr/` and `notes/` because the report is built from them.

## Consequences
- Feature completeness and demo polish outrank refactoring depth.
- Coverage thresholds / CI gates that the default proposed are dropped unless
  re-chosen in R1.1.
- **Revised 2026-12-27:** R1.1 = a — engine unit tests only (deadline math, phase
  transitions, long-break cycle), no coverage bar, no CI gate. R1.2 = d — report
  skeleton built from the ADRs plus a demo script and screenshot checklist.
