# Round 1 — questions created by the round 0 answers

Closed in round 0: A1, B1, D1, E1, F1, C1 (6 IDs). Round 1 asks the ~15 they forced.
Answer format: `R1.4: a`, `R1.1: default`.

## A. Graded scope flipped (A1 = report/demo + features, tests NOT graded)

- [x] **R1.1** Do tests survive at all? -> **ANSWER: a** — engine unit tests only, no coverage bar, no CI gate.
  *default: (a) — the deadline/timer math is the one place a bug costs the demo.*
- [x] **R1.2** Report + demo are graded -> what do I produce? -> **ANSWER: d** — report skeleton filled from the ADRs + demo script and screenshot checklist.
  *default: (d).*
- [x] **R1.3** Is there a course report template / required chapter list? Paste it, or say "free form". *default: free form: intro, requirements, design, decisions (ADRs), demo, limitations.* -> **default**

## B. The ticking notification (B1=c + F1=a + "constant timer")

A scheduled notification fires once at the deadline — it does not tick by itself.
Three mechanisms exist, pick one:

- [x] **R1.4 [fork]** Ticking-notification mechanism -> **ANSWER: a**, confirmed by LILAY's own clarification ("once the timer starts there is a notification showing the running time, and when a cycle finishes another notification tells the user — like other pomodoro apps"): ongoing notification with `usesChronometer` + `chronometerCountDown` showing the remaining time for the whole session, plus a separate notification at phase end. No foreground service. (ADR 0005)
- [x] **R1.5** Is the ongoing notification shown while the app is foregrounded too, or only once backgrounded? *default: whole session, both states (notification stays visible; cleared on pause/reset).* -> **default**
- [x] **R1.6** Web has no scheduled-notification equivalent: a browser `Notification` only fires while the tab is open; a closed tab means no alert at all. Accept (a) in-tab notification + sound at session end, asking permission on first session, (b) no web alerts at all? *default: (a).* -> **default**
- [x] **R1.7** Permission flow on Android 13+: request `POST_NOTIFICATIONS` (and exact-alarm if scheduling precisely) (a) with a rationale dialog at first session start, (b) silently on app launch, (c) deny = silent degradation, app still works in-app. *default: (a) + (c).* -> **default**
- [x] **R1.8** iOS is out of scope (Android + web only) — confirm? *default: out of scope.* -> **default**
- [x] **R1.9** If a deadline passed while the app was dead and it is relaunched hours later: (a) auto-record the session as completed at the deadline time and roll into the next phase, (b) mark it completed and show a "you were away" summary, (c) mark it abandoned, no auto-advance. *default: (b).* -> **default**

## C. Web = mobile-shaped (C1)

- [x] **R1.10 [fork]** How literal? (a) centred max-width ~430px column on the page background, no decoration, (b) phone shell — rounded bezel, shadow, dark page behind (looks like a device mock; good for screenshots), (c) literal full-viewport stretch. -> **default**
  *default: (b).*
- [x] **R1.11 [fork]** How do you see the web build? -> **ANSWER: LILAY builds and runs locally on his Fedora / Android phone.** No web hosting, no deploy target, no CI publishing. The cloud box only needs the SDK to run `analyze`/`test`/`build web` as a check. (ADR 0006)

## D. Stack details forced by Riverpod 3.5 / drift 2.36

- [x] **R1.12** Riverpod providers: (a) hand-written `Notifier`/`AsyncNotifier` classes, no codegen, (b) `riverpod_generator` 4.x + `build_runner` for annotated providers. -> **default**
  *default: (a) — codegen only where drift needs it.*
- [x] **R1.13** drift on web wasm + worker assets committed under `web/` -> **ANSWER: yes**.
- [x] **R1.14** Task list scope: (a) full CRUD + sessions linked to a task, (b) one free-text "focusing on" label per session, (c) none in v1. -> **default**
  *default: (a) — it is the "features visible" half of A1.*
- [x] **R1.15** Stats screen: (a) today/this-week completed counts + total focus minutes, (b) plus a simple bar chart (`fl_chart` 1.3.2), (c) no stats screen in v1. -> **default**
  *default: (b) — cheap, and it is what a demo shows off.*

## E. Environment / repo (gate)

- [x] **R1.16 [fork]** Install Flutter 3.50.4 / Dart 3.14.4 SDK here -> **ANSWER: go** (installing to `/home/hermes/tools/flutter`, web + test targets only).
- [x] **R1.17 [fork]** Repo -> **ANSWER: `li-lay/peng-pao-app`, private** (peng-pao = tomato in Khmer). Work dir renamed `~/work/peng-pao-app`. Branch model: `main` + feature branch + PR, LILAY merges.
- [x] **R1.18 [fork]** Go-ahead to `flutter create --platforms=android,web`, `git init`, create private repo, push `main` -> **ANSWER: go**.
