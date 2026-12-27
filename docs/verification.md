# Verification — Peng Pao v1

What was checked, where, and what is still open. The split follows ADR 0008: the cloud box runs static checks, tests and the web build; LILAY builds and verifies on his Fedora machine and Android phone.

Run date: 2026-12-27 (Asia/Phnom_Penh). Base commit: `64696ce`.

## Environment

- Flutter 3.50.4 (channel stable, revision `fd84ba6db8`) / Dart 3.14.4, Linux x86_64 cloud box.
- No Android SDK, no emulator, no physical device on the box.
- Unattended agent session: the browser tool is blocked (see [Browser smoke test](#browser-smoke-test--not-run-here)).

## Cloud box — automated checks (all passed)

| Command | Result |
|---|---|
| `flutter pub get` | exit 0 — `Got dependencies!` (2 packages report newer versions outside constraints; no action) |
| `flutter analyze` | exit 0 — **No issues found!** (ran in 5.7s) |
| `flutter test` | exit 0 — **41 tests, all passed** (6 test files) |
| `flutter build web --release` | exit 0 — `✓ Built build/web` (231.5s, 43 MB) |

### `flutter pub get`

```text
Resolving dependencies...
Downloading packages...
  material_color_utilities 0.13.0 (0.13.1 available)
  test_api 0.7.14 (0.7.16 available)
Got dependencies!
2 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```

### `flutter analyze`

```text
Analyzing peng-pao-docs-report...
No issues found! (ran in 5.7s)
```

### `flutter test`

```text
00:29 +41: All tests passed!
```

41 tests across:

- `test/core/db/session_repository_test.dart`
- `test/core/db/task_repository_test.dart`
- `test/core/settings/settings_repository_test.dart`
- `test/core/timer/active_session_store_test.dart`
- `test/core/timer/pomodoro_engine_test.dart`
- `test/features/timer/timer_controller_test.dart`

These cover the timer engine (deadline math, pause/resume/reset, long-break cadence, clock jumping backwards, corrupt snapshot restore), the controller's overdue-completion paths (no duplicate alert), persistence and the settings/db repositories. They do not cover widgets, notifications or the Android manifests — that is what the manual checks below are for.

### `flutter build web --release`

```text
Compiling lib/main.dart for the Web...
Wasm dry run succeeded. Consider building and testing your application with the `--wasm` flag.
Font asset "CupertinoIcons.ttf" was tree-shaken, reducing it from 257628 to 844 bytes (99.7% reduction).
Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3168 bytes (99.8% reduction).
Compiling lib/main.dart for the Web...                            231.5s
✓ Built build/web
```

Output: `build/web/` (index.html, `flutter_bootstrap.js`, `main.dart.js`, `canvaskit/`, `drift_worker.dart.js`, assets). The `--wasm` dry-run note is informational.

## Browser smoke test — not run here

`build/web` was served with `python3 -m http.server -d build/web 8088` and `curl http://127.0.0.1:8088/` returned `200` with the Flutter `index.html` — the server side is fine. Opening that URL in a browser was attempted from the agent session, and the browser tool refused:

```text
BLOCKED: browser_exec runs arbitrary local Python ... This turn was started by a
background delegation's result, not by a user present to approve it.
```

So the smoke-test script in `docs/demo.md` (phone frame on a dark page, start → arc animates and counts down, pause/resume/reset, 1-minute phase → chime + in-tab notification + stats row, mid-session reload → away summary, refresh persistence) and the five `web-*.png` screenshots are **still open**. Nothing was faked: `docs/screenshots/` contains only `.gitkeep`; `README.md` links the five `web-*.png` files ahead of their being captured. The server was stopped after the attempt. Per the Task 13 ruling the controller runs this pass in a user turn and commits the screenshots separately.

## What only LILAY can verify

### On Fedora (build and install)

- [ ] **Android SDK platform 37 is installed** (`compileSdk = 37`, `minSdk = 24`, core library desugaring — ADR 0010). `flutter doctor -v` shows the platform; if not, `sdkmanager "platforms;android-37"` and accept licences. This is the most likely first-run failure on a fresh machine.
- [ ] `flutter pub get` then `flutter build apk --debug` (or `flutter run -d <android-device>`) succeeds; the APK installs as **Peng Pao** (`dev.lilay.peng_pao_app`), portrait only.
- [ ] `flutter run -d chrome` (or serve `build/web`) works on his machine — covers the browser smoke test and the five `web-*.png` shots if the controller pass has not happened.

### On the Android phone (behaviour)

- [ ] **Permissions**: on first **Start**, the in-app **Enable notifications** rationale dialog appears with **Allow / Not now**; choosing Allow triggers the system `POST_NOTIFICATIONS` prompt. The app also declares `SCHEDULE_EXACT_ALARM` — confirm the exact-alarm prompt/flow appears and that allowing it does not crash; denying both still lets a session run without alerts.
- [ ] **Chronometer notification**: start a focus session and press Home — the ongoing notification title reads `<Phase> running` (e.g. `Focus running`) and counts down natively every second (chronometer countdown, ADR 0005); returning to the app shows the same remaining time.
- [ ] **One alert per phase end**: let a 1-minute work phase finish with the app open, and again with the app in the background — exactly one end notification (and one chime) per phase end, no duplicates, and the next phase sits **idle** (no auto-start).
- [ ] **Killed mid-session, relaunched later**: start a focus phase, swipe the app away, wait past the deadline, relaunch — exactly one session recorded with `endedAt == deadlineAt` and outcome **Completed**, the banner reads "**Focus (25m) finished at HH:MM while you were away.**", the next phase is **Short break** idle, and relaunching a second time records nothing new. (Also check the end notification still arrives after the app was swiped away.)
- [ ] **Long-break cadence survives restart**: complete enough work sessions to reach the long break (or set **Sessions before long break** to 2 in Settings), kill and relaunch in the middle of a cycle — the work-session counter is preserved, the next work phase shows the right "of N" chip, and the long break arrives on schedule; it is not reset by a restart.
- [ ] **Tasks/stats on device**: add a task, select it, finish a session, delete the task — the session row stays with its link cleared; **Stats** shows the summary and the recent entry; **Clear history** asks `Clear history? / This deletes all recorded sessions.` and empties sessions while keeping tasks.
- [ ] Capture the two Android screenshots for `docs/demo.md`: `android-notification-running.png` (shade during a running focus session) and `android-notification-done.png` (shade after the phase end).

### On the web build

- [ ] Works over `http://localhost` or HTTPS (browser notification APIs need a secure/localhost origin — a LAN IP over plain HTTP will not grant notifications).
- [ ] **Rationale dialog** appears on first Start, **Allow** grants browser notification permission from that gesture, **Not now** still starts the timer; denying permission runs the timer silently with no thrown errors.
- [ ] **Chime** plays at phase end (and only if the tab is open/focused, since web has no scheduled notification); an in-tab notification fires if permission was granted.
- [ ] **Refresh persistence**: start a session, reload the page — the running session is restored from the persisted deadline with the correct remaining time; reload after the deadline passes shows the away summary and records the session once.
- [ ] **Clear history** works and survives a reload (drift on web via `drift_worker.dart.js`).
- [ ] Phone frame on a dark page, four tabs (Timer / Tasks / Stats / Settings), arc animation and theme switch all behave as in `docs/demo.md`.

## Known risks

- **`sqlite3` native asset in tests** — the db tests rely on the native-asset `sqlite3` library the cloud box resolved; a machine that fails to resolve it will fail the db tests before any app code runs. `flutter pub get` output is the first thing to check if a fresh checkout fails `flutter test`.
- **Web notification permission** — the browser only lets the app ask for notification permission inside the Start tap; if it is denied or dismissed, alerts stay off for that origin until reset in browser settings. The timer itself still runs.
- **On-device notification behaviour cannot be exercised on the box** — the chronometer countdown, exact-alarm scheduling and post-swipe end notification are unverified until LILAY's phone run.

## Follow-ups

- Controller: run the browser smoke test and save the five `web-*.png` screenshots (filenames fixed in `docs/demo.md`).
- LILAY: capture the two `android-*.png` screenshots and tick the checklist above on his Fedora machine and phone.
