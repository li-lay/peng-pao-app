# Round 0 — grill

Answer format: `A1: <answer>`, `B2: default` (default is always a legal reply).
IDs marked **[fork]** are decided in chat first — they decide the rest.

## A. Assignment shape (drives everything)

- [x] **A1 [fork]** What does the rubric grade? -> **ANSWER: d + a** — report/demo and visible features. Architecture and tests are not graded. (ADR 0001)
- [ ] **A2** Hard deadline for submission and demo? *default: none recorded — say the date.*
- [ ] **A3** Must-have features named by the lecturer (list them verbatim). *default: Classic pomodoro cycle 25/5/15 + task list + history log.*
- [ ] **A4** Individual or group, and is originality/AI-use addressed in the policy? *default: individual; AI assistant used, disclosed if asked.*
- [ ] **A5** Demo conditions: emulator/own phone, offline, no internet at demo time? *default: own Android phone + laptop browser, assume internet available.*
- [ ] **A6** Stretch features worth points (statistics, charts, exports, accounts)? *default: statistics screen only.*

## B. Timer engine (the heart — decide before schema)

- [x] **B1 [fork]** When the app is backgrounded or killed mid-session, what happens? -> **ANSWER: c** — persisted wall-clock deadline, recomputed on resume, notification at the deadline. LILAY also wants a *constant ticking timer visible in the notification* -> fork R1.4. (ADR 0002)
- [ ] **B2** Session phases and durations: work 25 / short 5 / long 15 after every 4 work? configurable? *default: 25/5/15, long after 4, all three configurable in settings.*
- [ ] **B3** Skip / pause / reset semantics: does a skipped work session count toward the long-break cycle? *default: skipped = not completed, does not count; paused work time still credits at completion.*
- [ ] **B4** How is "completed" defined for history (full duration only, or >= 50%?) *default: full duration, or manual "finish early" which is recorded as completed-early.*
- [ ] **B5** Clock source for remaining time: monotonic `Stopwatch` + persisted deadline, or wall-clock `DateTime.now()` only? what if the user changes the device clock? *default: wall-clock deadline persisted, `DateTime.now()` diff, re-anchored on resume; clock tamper accepted as out of scope.*
- [ ] **B6** Does a running session survive an app-process kill (cold start restores an in-progress timer) or only a background pause? *default: restore in-progress session on cold start.*
- [ ] **B7** Max session length / overflow guard (user sets 999 min?) *default: clamp 1..180 min.*

## C. Platforms & delivery

- [x] **C1 [fork]** Web target shape -> **ANSWER: not responsive; the web must look exactly like the mobile app** (phone-sized layout on web). Framing detail is R1.9. (ADR 0006)
- [ ] **C2** Android only, min SDK? *default: minSdk 21 (Flutter's current floor), target latest, portrait only.*
- [ ] **C3** How do you view the web build from this cloud box? (a) GitHub Actions builds `web/` and publishes to a branch, you pull artifacts, (b) CI deploys to Cloudflare Pages / Netlify from the private repo, (c) you build web locally on Fedora.
  *default: (c) for iteration + (a) as the CI artifact; no third-party host unless you say so.*
- [ ] **C4** Is the repo allowed to hold the assignment deliverable (report, slides) or code only? *default: code + docs only, no binaries or reports.*

## D. Persistence & data

- [x] **D1 [fork]** Storage layer -> **ANSWER: a** — `shared_preferences` for settings + `drift` (via `drift_flutter`) for history. (ADR 0003)
- [ ] **D2** Does history need to sync across devices or to a server? *default: no, local only.*
- [ ] **D3** Session record fields: start, end, phase, planned duration, actual duration, completed flag, label/task id. Anything else? *default: those seven.*
- [ ] **D4** Task list: full CRUD with tasks attached to sessions, or a single free-text "current task" label per session? *default: task list CRUD, sessions optionally linked to a task.*
- [ ] **D5** Retention / history size limit (trim old rows, "clear history" button)? *default: keep all, "clear history" with confirm.*
- [ ] **D6** Migration story: schema version from day one or accept data loss during course dev? *default: versioned schema from day one — it is the graded-age part of "persistence".*

## E. Architecture & state

- [x] **E1 [fork]** State management -> **ANSWER: a** — Riverpod (3.5.x). Provider codegen TBD in R1.11. (ADR 0004)
- [ ] **E2** Layer split: `feature/` folders with controller+repository per feature, or `lib/{models,services,widgets,screens}` classic?
  *default: feature-first folders, `lib/core` for timer engine + storage.*
- [ ] **E3** Is the timer engine a pure Dart class (no Flutter imports) so it unit-tests headless? *default: yes, strictly.*
- [ ] **E4** Codegen (`freezed`, `riverpod_generator`, `drift_dev`) or hand-written immutable classes? *default: codegen only for drift; hand-write the rest so build_runner stays small.*
- [ ] **E5** Lints: `flutter_lints` default or strict (`very_good_analysis` / custom)? *default: `very_good_analysis`-level strictness, it is a course on writing good code.*

## F. Notifications, sound, background

- [x] **F1 [fork]** End-of-session signal on Android -> **ANSWER: a** — `flutter_local_notifications` at the deadline. Ticking-notification mechanism is R1.4. (ADR 0005)
- [ ] **F2** Session-end sound: bundled asset (short chime) vs system notification sound only? And vibration? *default: bundled short chime + system notification sound, vibrate on Android.*
- [ ] **F3** Web notifications: browser `Notification` API permission flow, or silent end-of-timer on web? *default: ask permission on first session start, degrade silently if denied.*
- [ ] **F4** Web tab throttle: browsers throttle timers in background tabs — accept the deadline-recompute approach from B1 or use a Web Audio / worker trick? *default: deadline recompute, no workers.*
- [ ] **F5** Do Not Disturb / focus mode integration? *default: out of scope.*
- [ ] **F6** Wake lock while a session runs? *default: no — B1 makes it unnecessary.*

## G. UI / UX

- [ ] **G1** Interface language: English only, Khmer only, or both with a toggle? *default: English UI; no localization plumbing unless it is graded.*
- [ ] **G2** Design direction: Material 3 default theme, custom colour scheme, or a "designed" look (big ring/arc progress, minimal dark)? *default: custom dark-first design with a circular progress arc — this is the part a demo is judged on.*
- [ ] **G3** Light/dark/system theme modes? *default: all three, system default.*
- [ ] **G4** Navigation: single screen with mode switcher + tabs for Tasks/Stats/Settings, or bottom nav bar? *default: bottom nav — Timer / Tasks / Stats / Settings.*
- [ ] **G5** Accessibility: text scaling, semantics labels, contrast? *default: semantics labels on timer controls, respects text scale up to 1.5.*
- [ ] **G6** App name + package/bundle id? *default: "Pomodoro" / `dev.lilay.pomodoro` (say if the course mandates an id).*

## H. Testing & quality gates

- [ ] **H1** Test scope: (a) unit tests for engine + storage, widget tests for the timer screen, (b) unit only, (c) unit + widget + integration_test driven on your phone.
  *default: (a) plus one integration_test happy path.*
- [ ] **H2** Coverage bar? *default: engine >= 90%, overall >= 70%, enforced in CI.*
- [ ] **H3** CI: GitHub Actions running `flutter analyze` + `flutter test` on PR? Private repo, free minutes — fine. *default: yes, on every PR.*
- [ ] **H4** Golden tests for the timer screen? *default: no, font/rendering flakiness is not worth it in a course repo.*
- [ ] **H5** Can this cloud box install Flutter SDK (~1.2 GB, no Android toolchain, web target only) so I can run `analyze`/`test`/`build web` here instead of you being the only feedback loop? *default: yes — install SDK; Android build stays yours.*

## I. Repo & workflow

- [ ] **I1 [fork]** Repo: `li-lay/pomodoro-timer`, private, created by me via `gh repo create --private`; branch model (a) `main` + feature branches + PR, (b) trunk-only.
  *default: (a) feature branch per task, PR, you review and merge.*
- [ ] **I2** Who merges — you on GitHub, or me after you say go? *default: you merge, always.*
- [ ] **I3** Commit convention: Conventional Commits? *default: yes.*
- [ ] **I4** Should `docs/adr/` and `notes/` live in the repo (graders read them) or stay out of it? *default: in the repo — a documented decision log is free rubric points.*
- [ ] **I5** License / `.gitignore` / README with screenshots for the submission? *default: `.gitignore` from `flutter create`, README with screenshots, no LICENSE.*

## J. Ops / platform config

- [ ] **J1** GitHub Actions secrets needed for web deploy (if C3 = b)? *default: none yet.*
- [ ] **J2** Does the web build need to work when opened as a static file (`file://`) or only served? *default: served only — Flutter web needs a server for wasm/canvaskit.*
- [ ] **J3** Anything the course forbids (specific packages, codegen, network calls)? *default: assume nothing forbidden, confirm with rubric.*

## Open flanking questions (not blocking round 1)

- **K1** Do you want me to also draft the written report outline (if graded)?
- **K2** Flutter/Dart SDK version to pin in `pubspec.yaml` (latest stable, or your Fedora install's)?
