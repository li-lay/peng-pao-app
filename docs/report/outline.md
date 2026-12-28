# Peng Pao v1.1 — Report Outline

**Status:** skeleton — headings, content notes and the sources that feed each section. Fill in prose at report-writing time; nothing here is final wording.

**Sources:** `docs/adr/0001..0015`, `notes/00-grill.md`, `notes/01-round1.md`, `docs/superpowers/plans/2026-12-27-peng-pao-v1.md`, `docs/superpowers/plans/2026-12-27-peng-pao-v11.md`, `docs/demo.md`.

| § | Section | Fed by |
|---|---|---|
| 1 | Introduction | ADR 0006, 0007, 0008, 0014 |
| 2 | Requirements | ADR 0001, 0009, 0011, 0012, 0013, 0014, 0015 |
| 3 | Design | ADR 0002, 0003, 0004, 0009, 0010, 0011, 0012, 0013, 0014 |
| 4 | Decisions summary | ADR 0001–0015 |
| 5 | Testing | ADR 0001, 0002, 0003, 0004, 0011, 0012, 0013, 0014 |
| 6 | Demo | ADR 0001 (R1.2), 0005, 0011, 0012, 0013, 0014, 0015 |
| 7 | Limitations | ADR 0002, 0005, 0006, 0009, 0010, 0011, 0012 |
| 8 | Future work | ADR 0001, 0009, 0010, 0011 |

---

## 1. Introduction

- What: **peng-pao** (ប៉េងប៉ោះ, Khmer for "tomato") — a Pomodoro timer built with Flutter for Android and web (ADR 0008, 0006). The web build mirrors the mobile layout inside a phone shell (430 logical px column, ADR 0006).
- Flutter 3.50.4 / Dart 3.14.4; package `peng_pao_app`, applicationId `dev.lilay.peng_pao_app` (ADR 0007, 0008).
- v1 delivered the classic timer, tasks, stats and themes (ADR 0009). **v1.1** adds English/Khmer localisation (ADR 0011), optional auto-start of the next phase (ADR 0012), a redesigned wheel-picker Settings screen (ADR 0013), and branding — generated tomato-ring icon, Khmer wordmark ប៉េងប៉ោះ, Khmer launcher label and web title (ADR 0014). The v1 screenshot checklist was dropped (ADR 0015).
- How to run (from `README.md`):
  - `flutter pub get`
  - `flutter run -d chrome` — web, mobile-shaped
  - `flutter run -d <android-device>` — Android; needs Android SDK platform 37 (ADR 0010)
  - `flutter build web --release` — release build in `build/web/`
  - `flutter analyze && flutter test`
- Builds are local: LILAY runs on his Fedora box and Android phone; no hosting, no CI (ADR 0008, 0006).

## 2. Requirements

- Grading is on **visible features + report/demo** (ADR 0001); tests are an engine safety net, not a coverage gate.
- Must-haves from the lecturer (A3 in `notes/00-grill.md`, default accepted): **classic Pomodoro cycle 25/5/15 + task list + history log** (ADR 0009).
  - Cycle: work 25 / short break 5 / long break 15, long break after every 4 work sessions; all four numbers configurable; durations clamp 1..180 min, cycle length clamps 2..8 (ADR 0009).
  - Tasks: CRUD list, one task selectable as the current focus task; sessions record that task id (ADR 0009).
  - History: every finished phase recorded; stats screen shows today + last 7 days completed counts, focus minutes, a 7-day bar chart and recent sessions (ADR 0009).
- Stretch taken: statistics screen only (A6 default, ADR 0009).
- v1.1 additions requested by LILAY:
  - **Localisation**: English + Khmer, Khmer default, exactly those two languages (no "System" option), every user-facing string localised, persistent language setting (ADR 0011).
  - **Auto-start next phase**: optional setting, off by default, both directions, triggering only on natural phase completion (ADR 0012).
  - **Settings UX**: clock-style wheel pickers for durations and sessions, language and theme segments, auto-start switch, Reset to defaults (ADR 0013).
  - **Branding**: generated app icon, Khmer wordmark ប៉េងប៉ោះ, Khmer Android launcher label, Khmer web title/manifest (ADR 0014).
  - **Docs**: no screenshot checklist or video take (ADR 0015).
- Non-functional constraints: no auto-start by default (opt-in only); languages en + km only, no system-locale following; local-only data; Android + web only; Android builds stay with LILAY (ADR 0008, 0009, 0011, 0012).

## 3. Design

### 3.1 Timer engine state machine

Pure-Dart engine in `lib/core/timer/pomodoro_engine.dart` (no Flutter, material_ui, drift, shared_preferences or localisation imports; clock injected as `DateTime Function() now`) — ADR 0004, 0002, 0011.

States: `TimerStatus.idle | running | paused`; phases: `PomodoroPhase.work | shortBreak | longBreak`; outcomes: `SessionOutcome.completed | completedEarly | skipped`. The engine carries enums only — the v1 `.label` getters were removed; labels come from ARB via `lib/l10n/l10n.dart` (ADR 0011).

```
                start()                pause()            resume()
  [ idle ] ----------------> [ running ] ------> [ paused ] -------> [ running ]
     ^                            |                                       |
     |                            | tick(now)?  no: repaint only          |
     |                            v deadline reached / skip() / finishEarly()
     |                 PhaseCompletion recorded (endedAt = deadlineAt
     |                 when the deadline passed, else now) + chime +
     |                 end notification; advancePhase() picks next phase
     +---------------------------- [ next phase idle (engine); controller
                                    may start() it when auto-start is on ]
```

- `start()` stamps `startedAt = now`, `deadlineAt = now + phaseLength`.
- Remaining = `deadlineAt - now`, clamped to `0..phaseLength`; a backwards clock jump can never overflow remaining (ADR 0002 and Review Focus 1).
- `pause()` freezes remaining and clears the deadline; `resume()` re-anchors `deadlineAt = now + remaining`.
- `reset()` returns to idle at full length, keeps the phase and the completed-work counter.
- `skip()` records `skipped` (zero actual time when idle) and moves on; a skipped work phase does not count toward the long-break cycle.
- `finishEarly()` records `completedEarly` and counts like a completed work session; a no-op when idle.
- `advancePhase()`: work → short break (increment counter) or long break (reset counter to 0) when `completedWorkSessions + 1 >= sessionsBeforeLongBreak`; break → work (counter kept).
- Restore (`PomodoroEngine.restored`): idle snapshot rebuilds its phase length from current config; a future deadline resumes running; a past deadline completes at the stored deadline time (ADR 0002, 0009).
- Auto-start lives in `TimerController`, not the engine: after a natural completion the controller calls `start()` on the next phase when enabled (ADR 0012, §3.6).

### 3.2 Architecture (ASCII)

```
┌───────────────────────────────────────────────────────────────┐
│ UI — lib/features/*/*_screen.dart                             │
│  TimerScreen (wordmark)  TasksScreen  StatsScreen             │
│  SettingsScreen + widgets/duration_picker_sheet.dart          │
│  HomeShell: NavigationBar — Timer / Tasks / Stats / Settings  │
└───────────────┬───────────────────────────────────────────────┘
                │ watch / call — Riverpod 3 providers (hand-written)
┌───────────────▼───────────────────────────────────────────────┐
│ Controllers — lib/features/*/*_controller.dart                │
│  TimerController  TasksController  StatsController            │
│  SettingsController (theme, config, language, auto-start)     │
├───────────────────────────────────────────────────────────────┤
│ Core — pure Dart: PomodoroEngine, advancePhase, PhaseConfig,  │
│ TimerState (JSON), PhaseCompletion, duration_format           │
├──────────────────────────────┬────────────────────────────────┤
│ Persistence                  │ Platform services              │
│  AppDatabase (drift v1)      │  NotificationService           │
│   tasks, sessions            │   (permission, scheduled end   │
│  ActiveSessionStore          │    alert, ongoing chronometer) │
│  SettingsRepository          │  ChimePlayer                   │
│  (shared_preferences;        │                                │
│   language, autoStart)       │                                │
├──────────────────────────────┴────────────────────────────────┤
│ l10n — lib/l10n/app_en.arb, app_km.arb → generated/           │
│  l10nFor(AppLanguage), context.l10n, phase/outcome/duration   │
│  AppTheme fontFamilyFallback: NotoSansKhmer (web + Android)   │
└───────────────────────────────────────────────────────────────┘
        main.dart: prefs + notifications bootstrap, ProviderScope
        overrides → app.dart: MaterialApp (locale from settings),
        AppTheme, PhoneFrame
```

### 3.3 Data model

`shared_preferences` (ADR 0003, 0009, 0011, 0012):
- `AppSettings` JSON — `config` (`PhaseConfig`: `workMinutes`, `shortBreakMinutes`, `longBreakMinutes`, `sessionsBeforeLongBreak`), `themeMode` (system/light/dark), `notificationsPrompted`, `language` (`en`/`km`, default `km`), `autoStartNextPhase` (bool, default `false`). Corrupt JSON falls back to defaults; an unknown/missing `language` falls back to `km` (an explicit stored `en` stays English), a corrupt/missing `autoStartNextPhase` falls back to `false` while other fields are kept.
- Active-session snapshot — `TimerState` JSON (`phase`, `status`, `remaining`, `phaseLength`, `startedAt`, `deadlineAt`, `completedWorkSessions`). Corrupt or inconsistent snapshots load as `null` (idle).

`drift` schema v1, database `peng_pao` (ADR 0003, 0009):
- `tasks`: `id` PK autoincrement, `title` text 1..120, `isDone` bool default false, `createdAt` datetime.
- `sessions`: `id` PK autoincrement, `startedAt`, `endedAt`, `phase` intEnum, `plannedSeconds`, `actualSeconds`, `outcome` intEnum, `taskId` nullable FK → `tasks.id` with `onDelete: setNull`. `PRAGMA foreign_keys = ON` in `beforeOpen`.
- Web opens it via `sqlite3.wasm` + `drift_worker.dart.js`; history is kept forever, cleared only via "Clear history" behind a confirm dialog.

### 3.4 Localisation (en/km) — ADR 0011

- Official `flutter_localizations` + `gen-l10n`; `l10n.yaml` points `arb-dir: lib/l10n`, template `app_en.arb`, output `lib/l10n/generated/` (generated files committed). Adding a language later = one ARB file + one enum value.
- `lib/l10n/app_en.arb` and `lib/l10n/app_km.arb` hold every user-facing string (tabs, timer controls, tasks, stats, settings, wheel-sheet Cancel/Done, rationale dialog, notifications, accessibility/semantics labels, tooltips) with real Khmer translations. ICU plural for `sessionsCount` (`1 session` / `N sessions`) and select for `notificationNextPhase`.
- `AppLanguage { en, km }` lives in `AppSettings.language` (default `km`), persisted by `SettingsRepository`, switched from Settings. `MaterialApp.locale = Locale(settings.language.name)` with `supportedLocales` exactly en + km — explicit, no system-locale following. Fresh installs and stored settings without a recognised language start in Khmer; an explicit stored `en` stays English, and `resetToDefaults` keeps the current language.
- `PengPaoApp` wires `localizationsDelegates` as `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates, ...kmFallbackLocalizationsDelegates]`. `lib/l10n/delegates.dart` appends three fallback wrappers for Material, Cupertino and Widgets localisations **after** the SDK globals so real translations win where the installed Flutter has them. Each wrapper reports `isSupported` true for every locale and loads the SDK's global delegate for the exact locale when that delegate supports it, otherwise English (`const Locale('en')`), with `shouldReload` false. This removes the "locale km is not supported by all of its localization delegates" warning and guarantees the Khmer UI even if the installed Flutter lacks the global km translation.
- `lib/l10n/l10n.dart` provides `context.l10n` for widgets, `l10nFor(AppLanguage)` for controller-composed notification text, and extensions `phaseLabel` / `outcomeLabel` / `focusDuration`. The engine's `PomodoroPhaseLabel` / `SessionOutcomeLabel` getters were removed; the engine stays Flutter-free (ADR 0004, 0011).
- Switching language rebuilds the whole UI immediately (including the current tab, cycle chip and dialogs) with no restart; notifications use the same `AppLanguage` when composed.
- `assets/fonts/NotoSansKhmer.ttf` (variable Noto Sans Khmer, OFL) is bundled and set as `fontFamilyFallback: ['NotoSansKhmer']` in both the light and dark themes. On web CanvasKit does not use system fonts, so this is what makes Khmer render (verified present in `build/web`).
- Brand text (ប៉េងប៉ោះ / Peng Pao) is constant across locales (`brandWordmark` / `brandSubtitle`).

### 3.5 Settings screen (wheel picker UX) — ADR 0013

`lib/features/settings/settings_screen.dart` (ConsumerWidget, no AppBar, ListView, 320px-safe), top to bottom:

1. **Language** — `SegmentedButton<AppLanguage>`: `English | ខ្មែរ` (`showSelectedIcon: false`); updates `settings.language` and persists.
2. **Theme** — `SegmentedButton<ThemeMode>`: `System | Light | Dark` (ADR 0009).
3. **Auto-start next phase** — `SwitchListTile` bound to `settings.autoStartNextPhase` (default off).
4. **Durations** — three tappable rows (`Work`, `Short break`, `Long break`) showing the current value (`25 min` etc. via `minutesValue`) and a chevron. Tapping opens a modal bottom sheet from `widgets/duration_picker_sheet.dart` titled with the row name, containing `CupertinoTimerPicker` (`package:cupertino_ui`, `CupertinoTimerPickerMode.hm`) and Cancel / Done buttons. Done saves `PhaseConfig.copyWith(...)` (clamped 1..180 min); Cancel leaves the value untouched.
5. **Sessions before long break** — same sheet layout with a single `ListWheelScrollView` over `2 sessions` .. `8 sessions` (clamped 2..8), Cancel / Done.
6. **About me** — `ListTile` (info icon, chevron) opening the About me dialog (developer links only, §3.8).
7. **Source code** — `ListTile` (code icon, open-in-new icon) calling `linkOpenerProvider` with `https://github.com/li-lay/peng-pao-app`.
8. **Reset to defaults** — `TextButton` with its text colour set to `Theme.of(context).colorScheme.error` (red) → `resetToDefaults()`: resets `config` and `themeMode` only, keeping `notificationsPrompted`, `language` and `autoStartNextPhase`.
9. **Logo + version** — centred rounded app logo (`assets/branding/icon.png`, 88 px, 20 px corners, localised `semanticsLabel`) with `Peng Pao - <version>` directly beneath it from `appVersionProvider`.

Existing pending-config behaviour is unchanged: editing durations while a phase is running does not alter the running phase; the new config applies when idle. The `cupertino_ui` package became a direct dependency (already transitive).

### 3.6 Auto-start next phase — ADR 0012

- `AppSettings.autoStartNextPhase` (bool, default `false`), persisted with the rest of settings, toggled by the switch in Settings.
- `TimerController._runCompletion` receives a `natural` flag: `true` for a deadline-driven tick or overdue recovery, `false` for manual `skip()` / `finishEarly()`. After a **natural** completion finishes its record/alert/bump work, if `autoStartNextPhase` is on, the controller is still idle in that completion's next phase and the generation guard shows no newer user action intervened, it calls `start()`.
- Both directions: work → break and break → work, long break included. `skip` / `finishEarly` never auto-start. Off = v1 behaviour byte for byte.
- Starting the next phase schedules its own exact alarm and chronometer notification on Android and its chime/in-tab notification on web, exactly like a manual start. The generation guard prevents a user tap during completion awaits from being clobbered.

### 3.7 Branding — ADR 0014

- `scripts/generate_icon.py` (Pillow, 4× supersampling, LANCZOS downsample) draws the brand mark: tomato-red `#E2452F` disc on the pure black background `#000000`, white timer ring with a 60° gap at the top, small green leaf. Writes `assets/branding/icon.png` (1024², full-bleed legacy) and `assets/branding/icon_foreground.png` (1024² transparent adaptive foreground, mark at ~60% of canvas inside the safe zone).
- `flutter_launcher_icons` 0.14.4 (dev dependency) configured in `flutter_launcher_icons.yaml`: Android mipmaps + adaptive icon (background `#000000`, foreground `icon_foreground.png`, `minSdk 24`), web icons and favicon. Generated artifacts are committed; the script is the source.
- Android launcher label: `values/strings.xml` → `Peng Pao`, `values-km/strings.xml` → `ប៉េងប៉ោះ`; manifest uses `android:label="@string/app_name"`.
- Web: `<title>` and `apple-mobile-web-app-title` → `ប៉េងប៉ោះ · Peng Pao`; `manifest.json` `name`/`short_name` → `ប៉េងប៉ោះ`; `#000000` theme colours kept (pure black background).
- In-app wordmark: `TimerScreen` header shows `ប៉េងប៉ោះ` (titleLarge, bold) with a small `Peng Pao` line under it, from the l10n keys, wrapped in a `FittedBox` so it holds at 320px and 1.5 text scale.

### 3.8 About me and source — release identity (ADR 0016)

- Settings ends, top to bottom, with an **About me** row (`settingsAbout`, info icon) that opens `AboutAppDialog` from `lib/features/settings/widgets/about_dialog.dart` (`showAboutAppDialog`), a **Source code** row (`settingsSourceCode`, code icon) calling `linkOpenerProvider` with `https://github.com/li-lay/peng-pao-app`, the **Reset to defaults** action with `colorScheme.error` text colour, and finally a centred rounded app logo (`assets/branding/icon.png`, 88 px, 20 px corners, localised `aboutLogoLabel` semantics) with `Peng Pao - <version>` composed as `'${l10n.brandSubtitle} - $version'` directly beneath it.
- The About me dialog is scrollable and holds at 320 px and text scale 1.5. Content top to bottom: localised heading `About me`, developer name `LILAY`, and three tappable link tiles — GitHub `li-lay` → `https://github.com/li-lay`, Telegram `@ImLiLay` → `https://t.me/ImLiLay`, Website `lilay.dev` → `https://lilay.dev` — then a **Close** action. It has no logo and no version line (both live in Settings).
- Strings live in the ARB files (`aboutTitle`, `aboutDeveloper`, `aboutGithubLabel`/`aboutGithubHandle`, `aboutTelegramLabel`/`aboutTelegramHandle`, `aboutWebsiteLabel`/`aboutWebsiteHandle`, `aboutLogoLabel`, `aboutClose`, `settingsAbout`, `settingsSourceCode`).
- Injection: `lib/features/settings/about_providers.dart` exposes `appVersionProvider` (`FutureProvider<String>` over `PackageInfo.fromPlatform()`) and `linkOpenerProvider` (`Provider<ExternalLinkOpener>` defaulting to `launchUrl(uri, mode: LaunchMode.externalApplication)`), so widget tests override both and never touch platform channels. Dependencies: `url_launcher` 6.3.3, `package_info_plus` 10.2.2; `assets/branding/icon.png` is declared in `pubspec.yaml` assets.
- The repo `li-lay/peng-pao-app` is public since 2026-12-28 (ADR 0008), so the Source code row links to a publicly viewable repository.

## 4. Decisions summary (ADR 0001–0016)

| # | Decision | ADR |
|---|---|---|
| 0001 | Scope is graded on visible features + report/demo; tests = engine unit tests only, no coverage gate or CI | `0001-graded-scope-features-and-report.md` |
| 0002 | Timer counts from a persisted wall-clock deadline, re-derived on resume/cold start; clock tampering out of scope | `0002-deadline-based-timer.md` |
| 0003 | Storage: `shared_preferences` for settings + snapshot, `drift` (+ `drift_flutter`) for tasks/sessions, local only | `0003-persistence-prefs-and-drift.md` |
| 0004 | State: `flutter_riverpod` 3.x with hand-written providers; timer engine pure Dart, no Flutter imports | `0004-state-riverpod.md` |
| 0005 | Notifications: `flutter_local_notifications` 23.x — ongoing chronometer notification while running + separate scheduled end alert; web degrades silently | `0005-notifications-local.md` |
| 0006 | Web mirrors the mobile layout (phone-shaped column, phone shell), not a responsive desktop UI; local builds only | `0006-web-mobile-shaped.md` |
| 0007 | Latest stable everywhere: Flutter 3.50.4 / Dart 3.14.4 and pinned deps | `0007-latest-stable-pins.md` |
| 0008 | Repo `li-lay/peng-pao-app` (public since 2026-12-28), `peng_pao_app` / `dev.lilay`, feature branch + PR, LILAY merges and builds | `0008-repo-naming-and-build-ownership.md` |
| 0009 | v1 scope and UX: cycle 25/5/15, long break every 4, clamps 1..180 / 2..8, no auto-start, cold-start restore + "while you were away" summary, four tabs, stats, themes | `0009-v1-scope-and-ux.md` |
| 0010 | Android build constraints from notifications 23: `compileSdk = 37`, `minSdk = 24`, desugaring, multidex, permissions/receivers, portrait only, `material_ui` imports | `0010-android-build-constraints.md` |
| 0011 | Localisation: English + Khmer, Khmer default, official `gen-l10n` ARB, `AppLanguage` setting (en/km only), km-proof fallback localization delegates, bundled Noto Sans Khmer fallback; engine labels removed | `0011-localisation-en-km.md` |
| 0012 | Auto-start next phase: both directions, off by default, natural completions only; controller concern, engine unchanged | `0012-auto-start-next-phase.md` |
| 0013 | Settings UX: `CupertinoTimerPicker` wheel sheets for durations (1..180 min) and sessions (2..8), language/theme segments, auto-start switch, Reset to defaults | `0013-settings-ux-wheel-picker.md` |
| 0014 | Branding: `scripts/generate_icon.py` + `flutter_launcher_icons`, Khmer wordmark, Khmer launcher label (`values-km`), Khmer web title/manifest | `0014-branding-icon-and-wordmark.md` |
| 0015 | Drop the screenshot checklist and video take from the docs (no image assets or capture instructions in the docs) | `0015-drop-screenshots-from-docs.md` |
| 0016 | Release identity: version `1.2.0+2`; a Gradle hook on Flutter's `copyFlutterApksRelease` task publishes `peng-pao-<version>[-<abi>].apk` copies next to Flutter's `app-*.apk` (release only, no signing change); README/web author metadata; Settings About me dialog (developer links), Source code row, red Reset to defaults, logo + `Peng Pao - <version>` block | `0016-release-identity-and-about.md` |

## 5. Testing

85 tests, all passing (`flutter test`), across 12 test files. No golden or integration tests (ADR 0001).

### 5.1 Timer engine — `test/core/timer/pomodoro_engine_test.dart` (20)

| Test | What it pins |
|---|---|
| `starts idle on work with the full phase length` | initial state: work, idle, 25:00 |
| `start sets startedAt and a deadline one phase length ahead` | deadline = now + phase length |
| `tick before the deadline only updates remaining` | countdown derives from deadline; no completion early |
| `tick at the deadline completes the work phase and moves to a short break` | phase transition + completion at deadline |
| `a deadline missed while the app was dead is recorded at the deadline time` | `endedAt == deadlineAt` after a cold miss |
| `four completed work phases earn a long break and reset the counter` | long-break cadence and counter reset |
| `pause freezes the remaining time and resume re-anchors the deadline` | pause/resume deadline math |
| `reset returns to idle at full length and keeps the phase` | reset keeps phase, clears progress |
| `skipping work does not count toward the long break` | skipped work ≠ completed work |
| `skipping an idle phase records zero actual time` | idle skip has `actualSeconds == 0` |
| `finishEarly counts as a completed work session` | early finish increments the cycle |
| `finishEarly on an idle phase is a no-op` | no phantom completion |
| `skipping a break returns to work and keeps the counter` | break skip preserves work count |
| `tick while idle or paused changes nothing` | ticks are no-ops outside running |
| `a restored idle snapshot rebuilds its phase length from the config` | idle restore honours edited durations |
| `a restored snapshot with a future deadline resumes running` | cold-start resume |
| `a restored snapshot past its deadline completes at the stored deadline` | overdue restore records once at the deadline |
| `clock jumping backwards never overflows remaining` | remaining clamped to phase length |
| `PhaseConfig clamps minutes and cycle length, and round-trips JSON` | bounds 1..180 / 2..8 and JSON |
| `TimerState round-trips JSON` | snapshot serialisation |

### 5.2 Active-session store — `test/core/timer/active_session_store_test.dart` (5)

- `saves and loads a running session`
- `saving an idle state round-trips phase, counter and phase length`
- `corrupt snapshot loads as null`
- `running snapshot without a deadline loads as null`
- `paused snapshot with zero remaining loads as null`

### 5.3 Persistence — `test/core/db/` and `test/core/settings/` (16)

`session_repository_test.dart` (5):
- `stats counts completed work sessions for today and the last 7 days`
- `clearAll empties sessions and keeps tasks`
- `record drops a task id that no longer exists`
- `record keeps an existing task id`
- `watchRecent returns newest first and respects the limit`

`task_repository_test.dart` (2):
- `create, rename, setDone and watchAll order`
- `deleting a task clears the session link but keeps the session`

`settings_repository_test.dart` (9):
- `load returns defaults when nothing is stored`
- `save then load round-trips every field`
- `language defaults to km and round-trips en`
- `corrupt language value falls back to km`
- `legacy payload without a language key loads km and keeps other fields`
- `autoStartNextPhase defaults to false and round-trips true`
- `legacy payload without autoStartNextPhase loads false`
- `corrupt autoStartNextPhase value falls back to false`
- `corrupt stored JSON falls back to defaults`

### 5.4 Timer controller — `test/features/timer/timer_controller_test.dart` (16)

- `overdue pause completes naturally without a duplicate alert or chime`
- `overdue skip completes naturally instead of skipping`
- `overdue finishEarly completes naturally instead of finishing early`
- `early skip cancels the pending alert before showing and chimes`
- `a failed session insert still runs completion cleanup`
- `notification titles and bodies follow the selected language`
- `running notification title and body are localised in English`
- `auto-start on: natural work completion starts the short break and records once`
- `auto-start off: natural work completion stays idle in the short break`
- `auto-start on: skip stays idle and never auto-starts`
- `auto-start on: finishEarly stays idle and never auto-starts`
- `auto-start chain schedules work-end and break-end alerts under distinct ids`
- `auto-start on: natural break completion starts the next work phase`
- `auto-start on: ticker-driven natural completion starts the next phase`
- `auto-start on: user action during a natural completion awaits is not clobbered`
- `starting a new phase during completion awaits is not clobbered`

### 5.5 Localisation helpers and delegates — `test/l10n/l10n_test.dart` (4), `test/l10n/delegates_test.dart` (2)

- `focusDuration renders minutes, mixed hours and exact hours`
- `phaseLabel and outcomeLabel render in both locales`
- `sessionsCount handles singular and plural`
- `notificationNextPhase selects on the phase name`
- `fallback delegates support km and load non-null values for km and en`
- `fallback delegates load an English fallback for an unsupported locale`

### 5.6 Widget tests (21)

`test/features/settings/settings_screen_test.dart` (12):
- `resetToDefaults keeps notifications, language and auto-start`
- `language segments and auto-start switch update settings`
- `theme segments update themeMode`
- `duration picker cancels without changing the value`
- `duration picker Done saves the wheel value`
- `sessions picker Done saves the wheel value only`
- `settings layout fits 320px at 1.5 text scale`
- `About me row opens the About me dialog`
- `Source code row opens the repository link`
- `Reset to defaults text uses the theme error colour`
- `logo and version render at the bottom of settings`
- `Khmer settings fit 320px at 1.5 text scale with duration sheet`

`test/features/settings/about_dialog_test.dart` (6):
- `shows the About me heading and developer, no logo or version`
- `shows the three developer link tiles`
- `each link opens the exact URI through the provider`
- `Close dismisses the dialog`
- `renders Khmer labels`
- `fits 320px at 1.5 text scale in English and Khmer`

`test/features/timer/timer_screen_test.dart` (3):
- `wordmark renders in en at 320px and text scale 1.5`
- `wordmark renders in km at 320px and text scale 1.5`
- `wordmark uses titleLarge and bold weight`

### 5.7 What is not tested

No widget/golden tests for the Tasks and Stats screens, no integration test on a device, no notification-delivery test (Android plugin behaviour is verified by hand on LILAY's phone — `docs/demo.md`). Khmer glyph rendering on web CanvasKit is verified by checking the bundled font in `build/web` and by manual browser check, not by a golden test.

## 6. Demo

- Script only: `docs/demo.md`. The screenshot checklist and image assets were dropped (ADR 0015).
- Sequence: launch (Khmer default, Khmer wordmark) → add and select a task → start focus → background the app → see the ticking chronometer notification on Android → phase ends with notification + chime → next phase idle by default (or auto-started if the switch is on) → task deletion keeps history → stats update → Settings tour (Language segments English/ខ្មែរ with Khmer default, Theme System/Light/Dark, Auto-start switch, wheel-picker duration/session sheets, About me dialog with developer links, Source code row to the public GitHub repo, red Reset to defaults, logo and version at the bottom) → clear history → cold-start/away banner.

## 7. Limitations

- **Web cannot notify a closed tab** — no running notification and no scheduling in browsers; only an in-tab notification + chime while the tab is open, with permission asked from the user gesture that starts the session (ADR 0005, 0009). A backgrounded web tab recomputes from the deadline when focused, so the clock stays right.
- **Auto-start is opt-in and natural-only** — off by default; when on it only chains natural completions (deadline reached), never `skip`/`finishEarly`; the setting applies to both directions including long breaks (ADR 0012).
- **Localisation is en + km only** — no system-locale following and no other languages; adding one means an ARB file + enum value (ADR 0011). Khmer is the default language; `lib/l10n/delegates.dart` fallback delegates keep `km` warning-free and fall back to English SDK strings when the installed Flutter lacks the global km translation. Khmer rendering depends on the bundled `NotoSansKhmer` fallback (CanvasKit does not use system fonts); new UI strings must go through ARB and `flutter gen-l10n`.
- **Clock tampering is out of scope** — changing the device clock shifts the remaining time (ADR 0002, B5).
- **Android-only notifications** — ongoing chronometer and scheduled end alert are Android only; no iOS or desktop target at all; Android builds are verified only on LILAY's machine and need SDK platform 37 (ADR 0008, 0010).
- **Silent degradation** — denying notification permission leaves the timer and UI working, without alerts.
- **No sync/accounts**, **no export**, **history kept forever** except manual "Clear history" (ADR 0009).
- **Tests are engine-focused with widget tests for Settings/wordmark** — no Tasks/Stats widget tests, no golden/integration tests, no coverage gate, no CI (ADR 0001).
- **Local only** — no hosting or deploy pipeline (ADR 0006, 0008).

## 8. Future work

- Notification actions (start break, snooze); configurable chime; per-phase auto-start preferences (e.g. auto-start breaks only); richer auto-start controls.
- Additional languages (one ARB file + enum value each), optional system-locale following, and Khmer number/date formatting review.
- Tighter cold-start "while you were away" history (multiple missed phases) and interrupted-session outcomes.
- iOS and Linux desktop targets.
- Richer stats (per-task totals, streaks, CSV export); task ordering/due dates.
- Widget/golden tests for the Tasks and Stats screens, a device integration test for notifications, and CI running `flutter analyze` / `flutter test` / `flutter build web`.
- Periodic dependency refresh away from the pinned majors (Riverpod 3, notifications 23, drift 2.36 — ADR 0007).
