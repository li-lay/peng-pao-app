# ADR 0008 — Repo, naming, and who builds what

**Status:** Accepted (2026-12-27)

## Context
The project had a working name (pomodoro-timer). LILAY chose a Khmer pun instead:
**peng-pao** (ប៉េងប៉ោះ) = tomato.

## Decision
- GitHub repo **`li-lay/peng-pao-app`**, public since 2026-12-28 (at LILAY's request). Local work dir `~/work/peng-pao-app`.
- Dart package name `peng_pao_app`; org `dev.lilay` (applicationId
  `dev.lilay.peng_pao_app`) unless LILAY overrides it.
- Branch model: `main` + one feature branch per task + PR; **only LILAY merges**.
- LILAY builds and runs on his own Fedora and Android phone. The cloud box has
  Flutter 3.50.4 installed only to run `analyze` / `test` / `build web`.
  No CI, no deploy, no hosting.

## Consequences
- Nothing in the repo depends on the cloud box's toolchain.
- Every push goes to a feature branch; `main` stays runnable so LILAY can pull and
  demo it at any time.
- `docs/adr/` and `notes/` ship inside the repo (they feed the graded report).
