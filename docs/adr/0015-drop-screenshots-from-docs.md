# ADR 0015 — Drop the screenshot checklist and video take from the docs

**Status:** Accepted (2026-12-27)

## Context
The v1 docs carried a 7-file screenshot checklist (README Screenshots section,
`docs/demo.md` table, `docs/screenshots/`). LILAY: "no need, discard the
screenshots and video take."

## Decision
- Remove the `## Screenshots` section from `README.md`, the screenshot table and
  capture instructions from `docs/demo.md`, and the empty `docs/screenshots/`
  directory.
- `docs/demo.md` keeps the numbered demo script only.
- `docs/verification.md` drops the screenshot references and keeps the on-device
  checklist.

## Consequences
- README has no broken image links.
- The demo is described in words; no image assets to maintain.
