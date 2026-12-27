# Peng Pao v1 — Demo Script and Screenshot Checklist

For the course demo (report + demo are graded, ADR 0001). Two runs are worth rehearsing: **Android** (shows the notifications) and **web** (shows the layout, screenshots).

## Setup

- **Android:** `flutter run -d <android-device>` on LILAY's phone. Needs Android SDK platform 37; the build is verified on his machine, not the cloud box (ADR 0010).
- **Web:** `flutter run -d chrome`, or `flutter build web --release` and serve `build/web/` locally (ADR 0006). Mobile-shaped column inside a phone shell.
- **Short demo durations:** to avoid waiting 25 minutes, open **Settings → Durations → Work** and step it down to `1 min` (durations clamp 1..180 min). After the demo, tap **Reset to defaults**. For the screenshots use the default 25/5/15 so the timer reads `25:00`.
- Accept the notification permission on the first Start (**Enable notifications → Allow**). Denied permission still runs the timer, without alerts.

## Demo script

1. **Launch** — the app opens on the **Timer** tab. Bottom navigation reads **Timer / Tasks / Stats / Settings**. The timer chip shows **Focus · 1 of 4**, the clock reads `25:00`, the primary button reads **Start** (semantics label "Start focus timer").
2. **Add a task and select it** — go to **Tasks**. An empty list shows **No tasks yet**. Tap **Add task**, type a title in the **Task title** field, tap **Add**. A new task starts unselected; tap the task row to select it as the focus task (it highlights with a focus icon and its title appears under the clock on **Timer**); tap it again to deselect.
3. **Start focus** — back on **Timer**, tap **Start**. On the first start Android shows the **Enable notifications** rationale dialog with **Allow / Not now**; choose **Allow**. The button changes to **Pause**; the status chip stays **Focus · 1 of 4**; the arc starts filling.
4. **Background the app** — press Home (or switch to another app) with the session running. On Android the **ongoing notification** stays in the shade and counts down natively every second (chronometer countdown, ADR 0005). Return to the app: the remaining time matches the notification because both derive from the same persisted deadline, not from ticks (ADR 0002).
5. **Let the phase finish** — at the deadline Android posts the separate end notification and the app plays the chime. On web there is no running notification or scheduling: with the tab focused/open, an in-tab notification + chime fire at phase end (if permission was granted from the Start gesture).
6. **See the next phase** — the timer lands on **Short break** (`05:00`) and waits **idle**; the button reads **Start**, not auto-started (ADR 0009). The chip now reads **Short break**. After four completed work sessions the next break is **Long break** (`15:00`) and the work chip cycles back to **Focus · 1 of 4**.
7. **See the session recorded** — the finished focus session is linked to the selected task. Delete that task on **Tasks** (**Delete task**): the session row stays in history with the link cleared (no crash, no lost history).
8. **Stats update** — open **Stats**. **Today** and **Last 7 days** cards show the session count and focus time (e.g. `1 session · 25m`), the 7-day bar chart shows today's bar, and **Recent sessions** lists the entry (`Focus · 25m · Completed`, or `Completed early` / `Skipped`). An empty history shows **No sessions yet**.
9. **Theme switch** — open **Settings → Theme** and switch **Dark → Light → System**. The whole app (including the phone shell page on web) follows. Optional: change **Work / Short break / Long break / Sessions before long break** with the − / + controls, then **Reset to defaults** to return to 25/5/15 and 4.
10. **Clear history (optional)** — **Stats → Clear history** opens the confirm dialog **Clear history? / This deletes all recorded sessions.** with **Cancel** and **Clear**. **Clear** empties sessions and keeps tasks.
11. **Cold-start / away case (optional, Android)** — start a focus session, kill the app, wait past the deadline, relaunch. Exactly one session is recorded with `endedAt == deadlineAt` and outcome **Completed**, the next phase is **Short break** idle, and a dismissable banner reads "**Focus (25m) finished at HH:MM while you were away.**" with a **Dismiss** action. Relaunching again records nothing new.

## Screenshot checklist

Save to `docs/screenshots/` with these exact filenames; `README.md` links them. The five `web-*` shots are captured on the web build at the default 25/5/15; the two `android-*` shots are captured on LILAY's phone.

| File | Screen / state | How to capture | Who / status |
|---|---|---|---|
| `web-timer-idle.png` | Timer tab, **Focus · 1 of 4**, `25:00`, **Start**, arc empty | Fresh web build, nothing started | web capture (Task 13) |
| `web-timer-running.png` | Timer tab mid-focus, **Pause** button, arc partially filled, a selected task visible | Start a session, capture after ~1–2 min (not at `25:00`) | web capture (Task 13) |
| `web-tasks.png` | Tasks tab with 2–3 tasks, one **selected** (focus icon) and one ticked done | Add tasks on **Tasks** | web capture (Task 13) |
| `web-stats.png` | Stats tab with at least one recorded session: **Today** / **Last 7 days** cards, bar chart, **Recent sessions** | Finish or **Finish early** one focus session first | web capture (Task 13) |
| `web-settings.png` | Settings tab showing **Theme**, **Durations** rows and **Reset to defaults** | Settings tab, defaults | web capture (Task 13) |
| `android-notification-running.png` | Android notification shade while a focus session runs: ongoing chronometer notification counting down | Start on the phone, pull down the shade | LILAY on device |
| `android-notification-done.png` | Android shade after the phase ended: end-of-phase notification (plus the chime is heard, not shown) | Let a 1-minute work phase finish, pull down the shade | LILAY on device |

Screenshot notes:
- The five `web-*.png` files are placeholders in `README.md` until they are committed; the two `android-*.png` files cannot be captured without a device and stay on this checklist for LILAY.
- Keep the page background visible around the phone shell for the web shots so the mobile-shaped framing is obvious (ADR 0006).
