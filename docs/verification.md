# Verification — Peng Pao v1.2

What was checked, where, and what is still open. The split follows ADR 0008: the cloud box runs static checks, tests and the web build; LILAY builds and verifies on his Fedora machine and Android phone.

Run date: 2026-12-28 (Asia/Phnom_Penh). Base commit: `59a80db` (merge of `fix/km-default-delegates`); head `a1afa98` on `feat/about-and-release`, plus the review-fix commit `docs+chore: fix review findings on release identity and about dialog` (corrects the ADR 0016 summary, gates the APK-naming hook to release, tidies this file) — the earlier v1.1 verification ran on `a372a95`. Follow-up branch `feat/about-me-and-source` (base `4559406`) applies LILAY's About corrections: logo + version moved to the bottom of Settings, `About` renamed `About me`, `Source code` row added to the now-public repo, Reset to defaults in `colorScheme.error`; test count updated to 85.

### Release identity pass (v1.2, branch `feat/about-and-release`)

- **Cloud-box results:** `flutter analyze` → **No issues found!**; `flutter test` → **85 tests, all passed** on `feat/about-me-and-source` (82 on the base); `flutter build web --release` → `✓ Built build/web` (includes `assets/assets/branding/icon.png`).
- **About identity (Task 2 + LILAY's corrections):** Settings ends with an **About me** row opening `AboutAppDialog` (heading `About me`, developer `LILAY`, GitHub/Telegram/Website link tiles via an injectable opener, **Close** — no logo or version), a **Source code** row opening `https://github.com/li-lay/peng-pao-app` via the same opener, red **Reset to defaults** (`colorScheme.error`), then a centred 88 px rounded logo (`assets/branding/icon.png`) with `Peng Pao - <version>` from `package_info_plus` behind `appVersionProvider` underneath. en/km ARB keys (including `settingsSourceCode`) and 9 widget tests across `about_dialog_test.dart` (6) and `settings_screen_test.dart` (covering the About me dialog, Source code URI, error colour, logo/version, Khmer labels and 320 px at text scale 1.5).
- **Not run here:** no Android SDK on the cloud box, so the Gradle APK-naming hook in `android/app/build.gradle.kts` (`peng-pao-<version>-<abi>.apk` copies next to `app-<abi>-release.apk`) and `flutter build apk --release --split-per-abi` are **unverified until LILAY builds locally**.

### Changes re-verified in this pass

- **Khmer is the default language** — `AppSettings` defaults `language` to `AppLanguage.km` in the constructor, in `AppSettings.defaults`, and for stored settings with a missing or unrecognised language; an explicit stored `en` stays English and `resetToDefaults` keeps the current language. `LocalNotificationService` also defaults to `AppLanguage.km`.
- **km-proof localizations delegates** — `lib/l10n/delegates.dart` adds fallback wrappers for Material, Cupertino and Widgets localisations, appended after `GlobalMaterialLocalizations.delegates` in `PengPaoApp`. Each reports `isSupported` true for every locale and loads the SDK global translation for the exact locale when supported there, otherwise English (`const Locale('en')`), with `shouldReload` false. This prevents the "locale km is not supported by all of its localization delegates" warning and guarantees the app's Khmer strings even if the installed Flutter lacks the global km material/cupertino tables.
- **Tests** — Khmer-default boot (assert Khmer strings, tap English, assert English), settings-repository fresh/corrupt/missing-language fallbacks to `km`, English notification test requests `language: en` explicitly, and new `test/l10n/delegates_test.dart` (2 tests) covering `isSupported` and non-null loads for `km`, `en` and an unsupported locale. 82 tests now pass.

## Environment

- Flutter 3.50.4 (channel stable, revision `fd84ba6db8`) / Dart 3.14.4, Linux x86_64 cloud box.
- No Android SDK, no emulator, no physical device on the box.
- Unattended agent session: the browser tool is blocked (see [Browser smoke test](#browser-smoke-test--not-run-here)).

## Cloud box — automated checks (all passed)

| Command | Result |
|---|---|
| `flutter pub get` | exit 0 — `Got dependencies!` (4 packages report newer versions outside constraints; no action) |
| `flutter analyze` | exit 0 — **No issues found!** (ran in 12.5s) |
| `flutter test` | exit 0 — **85 tests, all passed** (12 test files) |
| `flutter build web --release` | exit 0 — `✓ Built build/web` (250.4s, 44 MB) |

### `flutter pub get`

```text
Resolving dependencies...
Downloading packages...
  cli_util 0.4.2 (0.6.2 available)
  jni_util 1.0.0 (1.0.1 available)
  material_color_utilities 0.13.0 (0.13.1 available)
  test_api 0.7.14 (0.7.16 available)
Got dependencies!
4 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```

### `flutter analyze`

```text
Analyzing peng-pao-fix-km...
No issues found! (ran in 12.5s)
```

### `flutter test`

```text
00:36 +85: All tests passed!
```

85 tests across:

- `test/app_locale_test.dart` (1)
- `test/core/db/session_repository_test.dart` (5)
- `test/core/db/task_repository_test.dart` (2)
- `test/core/settings/settings_repository_test.dart` (9)
- `test/core/timer/active_session_store_test.dart` (5)
- `test/core/timer/pomodoro_engine_test.dart` (20)
- `test/features/settings/about_dialog_test.dart` (6)
- `test/features/settings/settings_screen_test.dart` (12)
- `test/features/timer/timer_controller_test.dart` (16)
- `test/features/timer/timer_screen_test.dart` (3)
- `test/l10n/delegates_test.dart` (2)
- `test/l10n/l10n_test.dart` (4)

These cover the timer engine (deadline math, pause/resume/reset, long-break cadence, clock jumping backwards, corrupt snapshot restore), the controller's overdue-completion paths (no duplicate alert), l10n notification text, per-phase notification ids across an auto-start chain (work end 1002, break end 1003), auto-start after natural completions in both directions (off = idle, skip and finishEarly never auto-start, user actions during completion awaits not clobbered), persistence and the settings/db repositories (including `language` and `autoStartNextPhase` round-trips, `km` as the default and fallback for missing/corrupt language, and corrupt-value fallbacks), the l10n helpers in en/km, the km-proof fallback delegates (`isSupported` true for km/en, non-null loads for km/en and an unsupported locale), a runtime language switch on the real app (Khmer default at boot → English via Settings, tab labels and the bilingual tab title), and widget tests for the Settings screen (language/theme segments, auto-start switch, wheel picker sheets with Cancel/Done and bounds, 320px at 1.5 text scale in en and km, About me row opening the dialog, Source code row URI, red Reset to defaults, logo and version block), the About me dialog (heading and developer without logo or version, three link tiles, each link's exact URI through the overridden opener, Close dismissal, Khmer labels, 320px at 1.5 text scale) and the Timer wordmark. They do not cover the Tasks/Stats screens, notification delivery, real browser launching or the Android manifests — that is what the manual checks below are for.

### `flutter build web --release`

```text
Compiling lib/main.dart for the Web...
Wasm dry run succeeded. Consider building and testing your application with the `--wasm` flag.
Font asset "CupertinoIcons.ttf" was tree-shaken, reducing it from 257628 to 844 bytes (99.7% reduction).
Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3184 bytes (99.8% reduction).
Compiling lib/main.dart for the Web...                            250.4s
✓ Built build/web
```

Output: `build/web/` (index.html, `flutter_bootstrap.js`, `main.dart.js`, `canvaskit/`, `drift_worker.dart.js`, `sqlite3.wasm`, assets). The `--wasm` dry-run note is informational. The bundle includes `assets/assets/fonts/NotoSansKhmer.ttf` (359 788 bytes) and `index.html` carries `<title>ប៉េងប៉ោះ · Peng Pao</title>`; `manifest.json` `name`/`short_name` are `ប៉េងប៉ោះ`.

## Browser smoke test — not run here

`build/web` was served with `python3 -m http.server -d build/web 8088` and `curl http://127.0.0.1:8088/` returned `200` with the Flutter `index.html` — the server side is fine. Opening that URL in a browser was attempted from the agent session, and the browser tool refused:

```text
BLOCKED: browser_exec runs arbitrary local Python ... This turn was started by a
background delegation's result, not by a user present to approve it.
```

So the manual web pass described in `docs/demo.md` (phone frame on a dark page, start → arc animates and counts down, pause/resume/reset, 1-minute phase → chime + in-tab notification + stats row, mid-session reload → away summary, refresh persistence, Language switch to ខ្មែរ with Khmer glyphs rendered from the bundled font, wheel picker sheets) is **still open**. Nothing was faked. The server was stopped after the attempt. The controller runs this pass in a user turn.

## What only LILAY can verify

### On Fedora (build and install)

- [ ] **Android SDK platform 37 is installed** (`compileSdk = 37`, `minSdk = 24`, core library desugaring — ADR 0010). `flutter doctor -v` shows the platform; if not, `sdkmanager "platforms;android-37"` and accept licences. This is the most likely first-run failure on a fresh machine.
- [ ] `flutter pub get` then `flutter build apk --debug` (or `flutter run -d <android-device>`) succeeds; the APK installs as **Peng Pao** (`dev.lilay.peng_pao_app`) with the generated tomato-ring icon, portrait only.
- [ ] `flutter run -d chrome` (or serve `build/web`) works on his machine — covers the browser smoke test.
- [ ] Optional: `python3 scripts/generate_icon.py` (needs Pillow) and `dart run flutter_launcher_icons` reproduce `assets/branding/*.png`, the Android mipmaps/adaptive icon, and `web/icons/*` / `favicon.png`; the generated files are committed so this is only needed when the icon changes.

### On the Android phone (behaviour)

- [ ] **Permissions**: on first **Start**, the in-app **Enable notifications** rationale dialog appears with **Not now / Allow**; choosing Allow triggers the system `POST_NOTIFICATIONS` prompt. The app also declares `SCHEDULE_EXACT_ALARM` — confirm the exact-alarm prompt/flow appears and that allowing it does not crash; denying both still lets a session run without alerts.
- [ ] **Chronometer notification**: start a focus session and press Home — the ongoing notification title reads `<Phase> running` (e.g. `Focus running`), body `Ends at HH:MM`, and counts down natively every second (chronometer countdown, ADR 0005); returning to the app shows the same remaining time.
- [ ] **One alert per phase end**: let a 1-minute work phase finish with the app open, and again with the app in the background — exactly one end notification (and one chime) per phase end, no duplicates, and with **Auto-start next phase** off the next phase sits **idle**.
- [ ] **Auto-start next phase**: turn the switch on in **Settings**. A natural work completion starts the short break running immediately; a natural break completion starts the next work phase running (both directions, long break included); exactly one session is recorded and no duplicate end alert/chime fires per phase. **Skip** and **Finish early** stay idle and never auto-start. Turn the switch off and confirm the v1 behaviour returns.
- [ ] **Killed mid-session, relaunched later**: start a focus phase, swipe the app away, wait past the deadline, relaunch — exactly one session recorded with `endedAt == deadlineAt` and outcome **Completed**, the banner reads "**Focus (25m) finished at HH:MM while you were away.**", the next phase is **Short break** idle (unless auto-start is on), and relaunching a second time records nothing new. (Also check the end notification still arrives after the app was swiped away.)
- [ ] **Long-break cadence survives restart**: complete enough work sessions to reach the long break (or set **Sessions before long break** to 2 via the wheel in Settings), kill and relaunch in the middle of a cycle — the work-session counter is preserved, the next work phase shows the right "of N" chip, and the long break arrives on schedule; it is not reset by a restart.
- [ ] **Tasks/stats on device**: add a task, select it, finish a session, delete the task — the session row stays with its link cleared; **Stats** shows the summary and the recent entry; **Clear history** asks `Clear history? / This deletes all recorded sessions.` and empties sessions while keeping tasks.
- [ ] **Localisation + Khmer font**: the app starts in **Khmer** by default (tabs, chips, dialogs, Cancel/Done, stats plural text, notification titles/bodies) with Khmer rendering cleanly (bundled Noto Sans Khmer, no tofu) and no "locale km is not supported by all of its localization delegates" warning in the logs. In **Settings** switch **Language** to **English** — the whole UI switches immediately with no restart; switch back to **ខ្មែរ** and confirm it switches back and persists across relaunch. With the device locale set to Khmer, the launcher label reads **ប៉េងប៉ោះ** (`values-km/strings.xml`).
- [ ] **Settings wheel picker**: tap each duration row — the sheet title matches the row, the hour/minute wheel opens at the current value, **Cancel** leaves the value untouched, **Done** saves within 1..180 min; the sessions sheet lists **2 sessions**..**8 sessions** and saves within 2..8. Editing during a running phase does not alter the running phase. **Reset to defaults** resets durations and theme only and keeps language, auto-start and notification-prompt state.
- [ ] **Branding**: home-screen icon shows the tomato-ring mark (adaptive icon on API 26+), portrait only.

### On the web build

- [ ] Works over `http://localhost` or HTTPS (browser notification APIs need a secure/localhost origin — a LAN IP over plain HTTP will not grant notifications).
- [ ] **Rationale dialog** appears on first Start, **Allow** grants browser notification permission from that gesture, **Not now** still starts the timer; denying permission runs the timer silently with no thrown errors.
- [ ] **Chime** plays at phase end (and only if the tab is open/focused, since web has no scheduled notification); an in-tab notification fires if permission was granted.
- [ ] **Refresh persistence**: start a session, reload the page — the running session is restored from the persisted deadline with the correct remaining time; reload after the deadline passes shows the away summary and records the session once.
- [ ] **Clear history** works and survives a reload (drift on web via `drift_worker.dart.js`).
- [ ] **Khmer on web**: the app starts in Khmer by default — CanvasKit does not use system fonts, so confirm every screen, the Settings wheel sheet (Cancel/Done) and the stats strings render Khmer glyphs from the bundled `NotoSansKhmer.ttf` with no tofu and no locale-km delegate warning in the browser console; switch to **English** and back to **ខ្មែរ** in Settings (no restart); the tab title reads `ប៉េងប៉ោះ · Peng Pao` in both languages.
- [ ] **Auto-start on web**: with **Auto-start next phase** on, a natural phase end chains into the next running phase with its own chime/notification; **Skip** / **Finish early** stay idle.
- [ ] **Settings wheel sheets on web**: duration rows open the two-wheel hm picker, **Sessions before long break** opens the 2..8 wheel, Cancel/Done behave as on Android, layout holds at phone width.
- [ ] Phone frame on a dark page, four tabs (Timer / Tasks / Stats / Settings), arc animation and the System/Light/Dark theme segments all behave as in `docs/demo.md`.

## Known risks

- **`sqlite3` native asset in tests** — the db tests rely on the native-asset `sqlite3` library the cloud box resolved; a machine that fails to resolve it will fail the db tests before any app code runs. `flutter pub get` output is the first thing to check if a fresh checkout fails `flutter test`.
- **Web notification permission** — the browser only lets the app ask for notification permission inside the Start tap; if it is denied or dismissed, alerts stay off for that origin until reset in browser settings. The timer itself still runs.
- **Khmer on web depends on the bundled font** — CanvasKit does not fall back to system fonts; Khmer glyphs render because `NotoSansKhmer` is listed in `fontFamilyFallback` in both themes and `assets/fonts/NotoSansKhmer.ttf` is bundled (confirmed present in `build/web`). Removing the fallback or the asset would bring back tofu.
- **On-device notification behaviour cannot be exercised on the box** — the chronometer countdown, exact-alarm scheduling, post-swipe end notification and auto-start chaining on Android are unverified until LILAY's phone run.

## Follow-ups

- Controller: run the browser smoke test (including the Khmer-default launch and the Khmer ↔ English switch) in a user turn.
- LILAY: tick the checklist above on his Fedora machine and phone.
