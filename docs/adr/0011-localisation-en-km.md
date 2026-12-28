# ADR 0011 — Localisation: English + Khmer, official gen-l10n, bundled Khmer font

**Status:** Accepted (2026-12-27)

## Context
LILAY asked for the app to be multi-language en/km, with **only two languages** — no
"System" option. The engine (`lib/core/timer/`) is pure Dart and currently carries
English labels via `PomodoroPhaseLabel.label`; notifications are composed in
`TimerController` without a `BuildContext`. On web CanvasKit does not use system
fonts, so Khmer glyphs render as tofu unless a Khmer font ships with the app.

## Decision
- Official `flutter_localizations` + `gen-l10n` (ARB files in `lib/l10n/app_en.arb`
  and `lib/l10n/app_km.arb`, generated into `lib/l10n/generated/`).
- A new `AppLanguage` enum `{en, km}` stored in `AppSettings.language`
  (default `km`), persisted by `SettingsRepository`, switched from Settings.
  Fresh installs and stored settings with a missing or unrecognised language
  start in Khmer; an explicit stored `en` stays English.
  `MaterialApp.locale` is set explicitly from it; `supportedLocales` is exactly
  `[Locale('en'), Locale('km')]` — no system locale following.
- `lib/l10n/delegates.dart` defines three fallback delegates (Material,
  Cupertino, Widgets) wired into `PengPaoApp` **after**
  `GlobalMaterialLocalizations.delegates`. Each reports `isSupported` true and
  loads the SDK's global translation for the exact locale when its
  `isSupported` says yes there, otherwise English (`const Locale('en')`), with
  `shouldReload` false. This keeps the app free of the "locale km is not
  supported by all of its localization delegates" warning and guarantees Khmer
  UI strings even if the installed Flutter lacks the global km material /
  cupertino translation.
- The `PomodoroPhaseLabel` / `SessionOutcomeLabel` extensions are **removed** from
  the pure-Dart engine. Labels come from ARB keys through helpers in
  `lib/l10n/l10n.dart`: `BuildContext.l10n` for widgets and
  `AppLocalizations l10nFor(AppLanguage)` (via `lookupAppLocalizations`) for the
  controller's notification text.
- `assets/fonts/NotoSansKhmer.ttf` (variable font, Noto Sans Khmer, OFL) is bundled
  and applied as `fontFamilyFallback` in both themes so Khmer renders on web and
  Android.
- Every user-facing string in `lib/features/**` moves to ARB keys; the Khmer ARB
  holds real Khmer translations (not transliterations).

## Consequences
- `flutter gen-l10n` must be run after ARB edits (generated files committed).
- Tests that referenced `.label` switch to the l10n helper with a fixed locale.
- The timer engine stays Flutter-free.
- Adding a third language later = one ARB file + one enum value.
