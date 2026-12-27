# ADR 0006 — Web build mirrors the mobile layout, not a responsive desktop UI

**Status:** Accepted (2026-12-27)

## Context
C1: web exists so the app can be viewed from a browser. LILAY: the web should
look "just like how it would on mobile" — no desktop-adapted layout.

## Decision
Render the same mobile layout on web, constrained to a phone-sized column
(max width ~430 logical px) centred in the viewport. Whether it gets a phone
frame/bezel decoration is R1.9 (default recommendation: yes, a plain device
shell on a dark page — it demos and screenshots well).

## Consequences
- Single layout code path; no breakpoint system needed.
- No PWA/service worker work planned (C1 option c dropped).
- **Revised 2026-12-27 (R1.11):** LILAY builds and runs locally on Fedora and his
  Android phone. No hosting, no deploy pipeline, no CI publishing. The cloud box
  only runs `flutter analyze` / `flutter test` / `flutter build web` as a check.
- **Revised 2026-12-27 (R1.10 = default b):** the web build renders the whole app
  inside a phone shell — 430 logical px wide, rounded bezel, shadow — centred on a
  dark page. No breakpoints, no PWA.
- `flutter build web --release` must succeed on the cloud box; the browser smoke
  test is LILAY's.
