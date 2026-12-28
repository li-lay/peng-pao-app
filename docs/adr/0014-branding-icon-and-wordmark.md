# ADR 0014 — Branding: generated tomato-ring icon, Khmer wordmark, Khmer launcher label

**Status:** Accepted (2026-12-27)

## Context
LILAY asked for an app icon (I draw it) and the Khmer title/wordmark ប៉េងប៉ោះ
("Peng Pao" = tomato).

## Decision
- A small script `scripts/generate_icon.py` (PIL, already on the box) draws the
  brand mark — tomato-red disc (#E2452F) on the pure black background (#000000)
  with a white timer ring and a small leaf — into `assets/branding/icon.png`
  (1024², full-bleed legacy) and `assets/branding/icon_foreground.png` (adaptive
  foreground with safe padding).
- `flutter_launcher_icons` (dev dependency, 0.14.4) generates Android mipmaps +
  adaptive icon (background #000000) and the web icons/favicon from those files.
  `flutter_launcher_icons.yaml` holds the config; generated files are committed.
- Android launcher label moves to a string resource: `values/strings.xml`
  (`Peng Pao`) + `values-km/strings.xml` (`ប៉េងប៉ោះ`), manifest uses
  `@string/app_name`.
- Web: `<title>` and manifest name become `ប៉េងប៉ោះ · Peng Pao` / `ប៉េងប៉ោះ`.
  The static `web/index.html` title covers the tab before the first frame;
  after that `MaterialApp.onGenerateTitle` sets the same string from the brand
  key `appTitleFull` = `ប៉េងប៉ោះ · Peng Pao`, which is identical in both locales.
- In-app wordmark: the timer screen header shows `ប៉េងប៉ោះ` (large) with a small
  `Peng Pao` line under it.

## Consequences
- Icon files are generated artifacts but committed (the script is the source).
- The Khmer wordmark and the tab-title brand string `ប៉េងប៉ោះ · Peng Pao` are
  brand text, not translated strings — they are the same in both locales.
