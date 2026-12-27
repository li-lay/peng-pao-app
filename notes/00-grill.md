# Round 0 — grill

Answer format: `A1: <answer>`, `B2: default` (default is always a legal reply).
IDs marked **[fork]** are decided in chat first — they decide the rest.

> **Round 0 closed 2026-12-27.** Fork answers: A1 = d+a, B1 = c, D1 = a, E1 = a, F1 = a,
> C1 = web must look exactly like the mobile app. LILAY then answered **`default on all`**:
> every remaining unchecked item is accepted at its italic default, with three overrides
> and two supersessions:
> - G6: app name is **Peng Pao**, package `dev.lilay.peng_pao_app` (ADR 0008), not "Pomodoro".
> - C2: minSdk is **24** (Flutter 3.50's own floor), not 21; compileSdk 37 (ADR 0010).
> - C3: resolved by R1.11 — LILAY builds and runs locally, nothing is hosted.
> - H1/H2/H3/H4/H5 superseded by R1.1 (engine unit tests only, no coverage bar, no CI) and
>   R1.16 (SDK installed on the cloud box only to run analyze/test/build web).
> - E5: strict lints kept (`very_good_analysis`), minus `public_member_api_docs` and the
>   80-column rule.

## A. Assignment shape (drives everything)

- [x] **A1 [fork]** What does the rubric grade? -> **ANSWER: d + a** — report/demo and visible features. Architecture and tests are not graded. (ADR 0001)
- [x] **A2** Hard deadline for submission and demo? *default: none recorded — say the date.* -> **default**
- [x] **A3** Must-have features named by the lecturer (list them verbatim). *default: Classic pomodoro cycle 25/5/15 + task list + history log.* -> **default**
- [x] **A4** Individual or group, and is originality/AI-use addressed in the policy? *default: individual; AI assistant used, disclosed if asked.* -> **default**
- [x] **A5** Demo conditions: emulator/own phone, offline, no internet at demo time? *default: own Android phone + laptop browser, assume internet available.* -> **default**
- [x] **A6** Stretch features worth points (statistics, charts, exports, accounts)? *default: statistics screen only.* -> **default**

## B. Timer engine (the heart — decide before schema)

- [x] **B1 [fork]** When the app is backgrounded or killed mid-session, what happens? -> **ANSWER: c** — persisted wall-clock deadline, recomputed on resume, notification at the deadline. LILAY also wants a *constant ticking timer visible in the notification* -> fork R1.4. (ADR 0002)
- [x] **B2** Session phases and durations: work 25 / short 5 / long 15 after every 4 work? configurable? *default: 25/5/15, long after 4, all three configurable in settings.* -> **default**
- [x] **B3** Skip / pause / reset semantics: does a skipped work session count toward the long-break cycle? *default: skipped = not completed, does not count; paused work time still credits at completion.* -> **default**
- [x] **B4** How is "completed" defined for history (full duration only, or >= 50%?) *default: full duration, or manual "finish early" which is recorded as completed-early.* -> **default**
- [x] **B5** Clock source for remaining time: monotonic `Stopwatch` + persisted deadline, or wall-clock `DateTime.now()` only? what if the user changes the device clock? *default: wall-clock deadline persisted, `DateTime.now()` diff, re-anchored on resume; clock tamper accepted as out of scope.* -> **default**
- [x] **B6** Does a running session survive an app-process kill (cold start restores an in-progress timer) or only a background pause? *default: restore in-progress session on cold start.* -> **default**
- [x] **B7** Max session length / overflow guard (user sets 999 min?) *default: clamp 1..180 min.* -> **default**

## C. Platforms & delivery

- [x] **C1 [fork]** Web target shape -> **ANSWER: not responsive; the web must look exactly like the mobile app** (phone-sized layout on web). Framing detail is R1.9. (ADR 0006)
- [x] **C2** Android only, min SDK? *default: minSdk 21 (Flutter's current floor), target latest, portrait only.* -> **default**
- [x] **C3** How do you view the web build from this cloud box? (a) GitHub Actions builds `web/` and publishes to a branch, you pull artifacts, (b) CI deploys to Cloudflare Pages / Netlify from the private repo, (c) you build web locally on Fedora. -> **default**
  *default: (c) for iteration + (a) as the CI artifact; no third-party host unless you say so.*
- [x] **C4** Is the repo allowed to hold the assignment deliverable (report, slides) or code only? *default: code + docs only, no binaries or reports.* -> **default**

## D. Persistence & data

- [x] **D1 [fork]** Storage layer -> **ANSWER: a** — `shared_preferences` for settings + `drift` (via `drift_flutter`) for history. (ADR 0003)
- [x] **D2** Does history need to sync across devices or to a server? *default: no, local only.* -> **default**
- [x] **D3** Session record fields: start, end, phase, planned duration, actual duration, completed flag, label/task id. Anything else? *default: those seven.* -> **default**
- [x] **D4** Task list: full CRUD with tasks attached to sessions, or a single free-text "current task" label per session? *default: task list CRUD, sessions optionally linked to a task.* -> **default**
- [x] **D5** Retention / history size limit (trim old rows, "clear history" button)? *default: keep all, "clear history" with confirm.* -> **default**
- [x] **D6** Migration story: schema version from day one or accept data loss during course dev? *default: versioned schema from day one — it is the graded-age part of "persistence".* -> **default**

## E. Architecture & state

- [x] **E1 [fork]** State management -> **ANSWER: a** — Riverpod (3.5.x). Provider codegen TBD in R1.11. (ADR 0004)
- [x] **E2** Layer split: `feature/` folders with controller+repository per feature, or `lib/{models,services,widgets,screens}` classic? -> **default**
  *default: feature-first folders, `lib/core` for timer engine + storage.*
- [x] **E3** Is the timer engine a pure Dart class (no Flutter imports) so it unit-tests headless? *default: yes, strictly.* -> **default**
- [x] **E4** Codegen (`freezed`, `riverpod_generator`, `drift_dev`) or hand-written immutable classes? *default: codegen only for drift; hand-write the rest so build_runner stays small.* -> **default**
- [x] **E5** Lints: `flutter_lints` default or strict (`very_good_analysis` / custom)? *default: `very_good_analysis`-level strictness, it is a course on writing good code.* -> **default**

## F. Notifications, sound, background

- [x] **F1 [fork]** End-of-session signal on Android -> **ANSWER: a** — `flutter_local_notifications` at the deadline. Ticking-notification mechanism is R1.4. (ADR 0005)
- [x] **F2** Session-end sound: bundled asset (short chime) vs system notification sound only? And vibration? *default: bundled short chime + system notification sound, vibrate on Android.* -> **default**
- [x] **F3** Web notifications: browser `Notification` API permission flow, or silent end-of-timer on web? *default: ask permission on first session start, degrade silently if denied.* -> **default**
- [x] **F4** Web tab throttle: browsers throttle timers in background tabs — accept the deadline-recompute approach from B1 or use a Web Audio / worker trick? *default: deadline recompute, no workers.* -> **default**
- [x] **F5** Do Not Disturb / focus mode integration? *default: out of scope.* -> **default**
- [x] **F6** Wake lock while a session runs? *default: no — B1 makes it unnecessary.* -> **default**

## G. UI / UX

- [x] **G1** Interface language: English only, Khmer only, or both with a toggle? *default: English UI; no localization plumbing unless it is graded.* -> **default**
- [x] **G2** Design direction: Material 3 default theme, custom colour scheme, or a "designed" look (big ring/arc progress, minimal dark)? *default: custom dark-first design with a circular progress arc — this is the part a demo is judged on.* -> **default**
- [x] **G3** Light/dark/system theme modes? *default: all three, system default.* -> **default**
- [x] **G4** Navigation: single screen with mode switcher + tabs for Tasks/Stats/Settings, or bottom nav bar? *default: bottom nav — Timer / Tasks / Stats / Settings.* -> **default**
- [x] **G5** Accessibility: text scaling, semantics labels, contrast? *default: semantics labels on timer controls, respects text scale up to 1.5.* -> **default**
- [x] **G6** App name + package/bundle id? *default: "Pomodoro" / `dev.lilay.pomodoro` (say if the course mandates an id).* -> **default**

## H. Testing & quality gates

- [x] **H1** Test scope: (a) unit tests for engine + storage, widget tests for the timer screen, (b) unit only, (c) unit + widget + integration_test driven on your phone. -> **default**
  *default: (a) plus one integration_test happy path.*
- [x] **H2** Coverage bar? *default: engine >= 90%, overall >= 70%, enforced in CI.* -> **default**
- [x] **H3** CI: GitHub Actions running `flutter analyze` + `flutter test` on PR? Private repo, free minutes — fine. *default: yes, on every PR.* -> **default**
- [x] **H4** Golden tests for the timer screen? *default: no, font/rendering flakiness is not worth it in a course repo.* -> **default**
- [x] **H5** Can this cloud box install Flutter SDK (~1.2 GB, no Android toolchain, web target only) so I can run `analyze`/`test`/`build web` here instead of you being the only feedback loop? *default: yes — install SDK; Android build stays yours.* -> **default**

## I. Repo & workflow

- [x] **I1 [fork]** Repo: `li-lay/pomodoro-timer`, private, created by me via `gh repo create --private`; branch model (a) `main` + feature branches + PR, (b) trunk-only. -> **default**
  *default: (a) feature branch per task, PR, you review and merge.*
- [x] **I2** Who merges — you on GitHub, or me after you say go? *default: you merge, always.* -> **default**
- [x] **I3** Commit convention: Conventional Commits? *default: yes.* -> **default**
- [x] **I4** Should `docs/adr/` and `notes/` live in the repo (graders read them) or stay out of it? *default: in the repo — a documented decision log is free rubric points.* -> **default**
- [x] **I5** License / `.gitignore` / README with screenshots for the submission? *default: `.gitignore` from `flutter create`, README with screenshots, no LICENSE.* -> **default**

## J. Ops / platform config

- [x] **J1** GitHub Actions secrets needed for web deploy (if C3 = b)? *default: none yet.* -> **default**
- [x] **J2** Does the web build need to work when opened as a static file (`file://`) or only served? *default: served only — Flutter web needs a server for wasm/canvaskit.* -> **default**
- [x] **J3** Anything the course forbids (specific packages, codegen, network calls)? *default: assume nothing forbidden, confirm with rubric.* -> **default**

## Open flanking questions (not blocking round 1)

- **K1** Do you want me to also draft the written report outline (if graded)?
- **K2** Flutter/Dart SDK version to pin in `pubspec.yaml` (latest stable, or your Fedora install's)?
