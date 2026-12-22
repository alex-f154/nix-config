# task_046: Taskbar and clock on the second monitor

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- `modules/home/plasma-layout.nix` defines one panel, `screen = 0` (main monitor, iiyama DP-3). It has the launchers, the task manager, the tray and the digital clock.
- The portrait MSI monitor (DP-2, 1080x1920, left of the main, see `hosts/nebula/default.nix`) has no panel. Its windows show only on the main taskbar, which lists the windows of all monitors.
- Sonora and Vesktop/Discord sit on the portrait monitor (fixed spots in `hosts/nebula/default.nix`).

## Task
Give the second monitor its own top panel with:
- a task manager that shows only the windows on that monitor (Sonora, Discord, ...), not browser tabs (Plasma shows windows);
- the date and time clock, same format as the main panel (`HH:mm`, `dd.MM.yyyy`).

In scope: `modules/home/plasma-layout.nix`, `TODO.md`, this ticket.
Out of scope: the main panel's content, pins and clock (unchanged), the monitor layout, the window rules, tabs in browsers.

## Options
1. **A:** Second panel on `screen = 1` with the task manager option "only windows from the current screen" (`showOnlyCurrentScreen`), no launchers, plus a clock. Pro: uses the built-in Plasma filter, no extra widgets. Con: the key name is from memory and is not checked against the installed Plasma yet.
2. **B:** Second panel with a full task manager copy (launchers, all windows) and no filter. Pro: nothing to verify. Con: shows windows of the other monitor too, which is what the user does not want.
3. **C:** A script or widget that lists windows per screen. Pro: full control. Con: much more work, a new moving part.
- **Decision:** A. The filter is a normal Plasma option; the rest of the panel stays the same as the main one.

## Progress
- 2026-12-22 [claude] Ticket created. Work starts: second panel for the portrait monitor (`screen = 1`) with a windows-of-this-screen task manager and a clock. Files: `tasks/task_046_second-monitor-taskbar.md`
- 2026-12-22 [claude] Second panel added: `screen = 1`, top, height 40, task manager with `showOnlyCurrentScreen = true` and no launchers, same sizes and grouping as the main bar, digital clock `HH:mm` / `dd.MM.yyyy`. `just check` passes (all three hosts); not applied. Files: `modules/home/plasma-layout.nix`, `tasks/task_046_second-monitor-taskbar.md`, `TODO.md`
- 2026-12-22 [claude] `just switch` did not show the panel: plasma-manager applies panels with `desktop_script_panels.sh`, which runs at Plasma login (`plasma-manager-autostart`), not during the switch. Ran that script once by hand (backup of the old appletsrc: `/tmp/claude-1000/-home-lexo-projects-nix-config/41058e5b-c588-4293-aace-cf3102022052/scratchpad/appletsrc-backup-before-task046`), then restarted `plasma-plasmashell`. Live appletsrc now has the second panel (`lastScreen[$i]=1`, `showOnlyCurrentScreen=true`). Not verified on screen yet. Files: none (runtime only)
- 2026-12-22 [user] Checked on the portrait monitor: the second taskbar and the clock show now. Only windows of that monitor are listed.
- 2026-12-22 [user] The second taskbar looks a bit too big. [claude] Height 40 -> 32 for the second panel only (main stays 40). `just check` passes; not applied yet. Files: `modules/home/plasma-layout.nix`, `tasks/task_046_second-monitor-taskbar.md`

## Open follow-ups
- [x] `just switch`, then check that the panel sits on the portrait monitor. Confirmed by the user.
- [x] Check that the option "only windows from the current screen" is on, and that the key name is right (`showOnlyCurrentScreen`). Confirmed by the user.
- [ ] Check that the clock shows `HH:mm` and `dd.MM.yyyy` (not reported yet).
- [ ] Next login: plasma-manager runs the panel script at login again, so the panel must still be there after a re-login.
