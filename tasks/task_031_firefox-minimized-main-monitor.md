# task_031: Firefox starts minimized on the main monitor

**Status:** done
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** none

## Current state
- Firefox is started by Plasma's session restore ("Session: saved at previous logout", `~/.config/ksmserverrc`), not by an autostart entry in the repo. It is pinned in the taskbar (`modules/home/plasma-layout.nix`).
- Its window class is `firefox`. The rule `Firefox` is a "Remember position" rule in `modules/home/window-rules.nix` (`apps`), so it reopens where it was closed: on the portrait monitor DP-2 (0,0, 1080x1920).
- Monitors (kscreen-doctor): main monitor DP-3 at 1080,339, 2560x1440. Portrait DP-2 at 0,0, 1080x1920.
- `my.fixedWindows` (`modules/home/window-rules.nix`) sets position and size per app with "Apply initially", per host in `hosts/nebula/default.nix`. It has no minimize option.
- Trayscale has its own minimize rule (`start-minimized-trayscale`) in `window-rules.nix`.

## Task
- Firefox opens minimized on the main monitor (DP-3, 1080,339) when Plasma restores it at login.
- Decision from the user: every Firefox window gets that rule, including new windows (Ctrl+N) and a start from the taskbar pin. Trade-off accepted and stated to the user.
- In scope: `modules/home/window-rules.nix` (option `minimized`, optional size), `hosts/nebula/default.nix` (Firefox entry).
- Out of scope: other apps, the solar host (keeps "Remember" for Firefox), monitor layout.

## Options
1. **A:** KWin rule for every Firefox window (Apply initially: position on DP-3, minimized). Pro: simple, same pattern as Trayscale. Con: a new Firefox window from the pin or Ctrl+N is also minimized.
2. **B:** Only the login-restored window (login script or KWin script). Pro: normal workflow for new windows. Con: more work, not verified to work cleanly.
- **Decision:** A, chosen by the user (asked, 2026-12-21).
- Nebula only: on nebula a fixed spot replaces the "Remember" rule for the same app, so the two rules do not fight. Other hosts keep "Remember".
- Size: the Firefox entry has no size, so KWin keeps the size it remembers.

## Progress
- 2026-12-21 [claude] Ticket created, work started. Files: `tasks/task_031_firefox-minimized-main-monitor.md`
- 2026-12-21 [claude] Option A chosen by the user (every Firefox window minimized on DP-3). `my.fixedWindows` gets `minimized` (bool, default false) and optional `width`/`height` (null = no size rule). Apps with a fixed spot on a host get no "Remember" rule there. Nebula: `Firefox` = x 1080, y 339, minimized. Files: `modules/home/window-rules.nix`, `hosts/nebula/default.nix`, `tasks/task_031_firefox-minimized-main-monitor.md`, `TODO.md`. `just check` passes, `just switch` done. `[fixed-firefox]` written in `~/.config/kwinrulesrc` (minimized=true, position=1080,339), KWin reconfigured. Firefox was not restarted (it would close the open windows). Not checked: a real Firefox window open under the rule.

## Open follow-ups
- [ ] Log out and in. Check that Firefox opens on DP-3 minimized (taskbar shows it, window is not on the portrait monitor).
- [ ] Check that a new Firefox window (Ctrl+N) also goes minimized, and that the workflow is still acceptable.
- [ ] If the monitors are rearranged in System Settings, update the Firefox spot in `hosts/nebula/default.nix`.
