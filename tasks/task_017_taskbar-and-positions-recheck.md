# task_017: Taskbar and window positions do not work after task_003 / task_006

**Status:** in progress
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** none

## Current state
- The taskbar is declared in `modules/home/plasma-layout.nix` (12 launchers, grouping 1, manual sorting 1, top edge, main monitor).
- The panel script that applies it at login (`~/.local/share/plasma-manager/data/desktop_script_panels.js`) has the full list.
- The live panel config (`~/.config/plasma-org.kde.plasma.desktop-appletsrc`, taskmanager applet 56) had only 9 launchers: `systemsettings`, `code` (VS Code) and `com.obsproject.Studio` (OBS) were missing. Cause not confirmed (see Open follow-ups).
- Window positions from `my.fixedWindows` (`modules/home/window-rules.nix`, `hosts/nebula/default.nix`) are correct in the live session: Sonora at 0,0 1080x960 and Vesktop at 0,960 1080x960 on DP-2 (the portrait monitor). Checked with a temporary KWin script that only logs window geometry.

## Task
Find out what in the taskbar and the window positions does not match the request from task_003 (Sonora top half) and task_006 (Sonora pin, one icon per app, stable order), and fix what is wrong.
- In scope: the live taskbar launchers, the fixed window spots, the checks needed to see them.
- Out of scope: visual checks Claude cannot see (icon look, how the bar feels); the Spotify pin question (task_003 follow-up).

## Options
1. **A:** Re-run the panel script with `rm last_run_desktop_script_panels` (plasma-manager re-applies the whole panel; deletes and rebuilds the panel config). Pro: exact declared state. Con: rebuilds all panel and desktop-containment config, more side effects.
2. **B:** Fix only the `launchers=` line in the live taskmanager section, then restart `plasma-plasmashell`. Pro: touches only the broken key. Con: live state only, the repo is unchanged.
- **Decision:** B. The repo already declares the right list, so only the live file drifted. A backup of the config before the change: `/tmp/claude-1000/-home-lexo-nixos-desktop/c9dcc81f-7c58-4925-8dbb-74afc71be5f8/scratchpad/appletsrc.before-taskbar-fix`.

## Progress
- 2026-12-18 [claude] Ticket created. Checked the live state: fixed window spots are correct (Sonora and Vesktop on DP-2), grouping and sorting are set, panel is on the top edge of the main monitor. Taskbar had 9 of 12 launchers.
- 2026-12-18 [claude] Restored the 3 missing launchers in the live taskmanager config (`~/.config/plasma-org.kde.plasma.desktop-appletsrc`, section `[Containments][54][Applets][56][Configuration][General]`, `launchers=`), restarted `plasma-plasmashell`. After the restart all 12 launchers are in the file. No file in the repo changed. Files: `~/.config/plasma-org.kde.plasma.desktop-appletsrc` (not in repo).

- 2026-12-18 [user] Said the 3 missing launchers (System Settings, VS Code, OBS) were removed by hand on purpose. They are not wanted.
- 2026-12-18 [claude] Removed them again: `modules/home/plasma-layout.nix` (launchers list), and the live taskmanager config (9 launchers, plasmashell restarted). `just check` passes. This replaces the note above that said they were restored.
- 2026-12-18 [claude] Compared the open windows with the launcher ids (KWin script, desktop file id per window). Match: kitty, vesktop (Discord), firefox, io.github.nolight132.sonora, dev.noctalia.luciole. Mismatch: the open Virtual Machine Manager window reports the id `.virt-manager-wrapped` (nixpkgs sets `StartupWMClass=.virt-manager-wrapped`), but the launcher is `virt-manager`. So an open VM Manager gets its own unpinned icon. Steam is not running, so it could not be checked.

## Open follow-ups
- [ ] virt-manager: open window does not sit on its pinned icon. Options: (a) a desktop entry named `.virt-manager-wrapped.desktop` so the launcher matches the window id; (b) drop virt-manager from the pins. Not changed yet, the user decides.
- [ ] Steam: check whether its open window matches `steam.desktop` (start Steam, then run the KWin id check again).
- [ ] User check on screen: the open pinned apps (kitty, Discord, Steam) sit on their pinned slot, not in a new place at the end.
- [ ] User check on screen: Sonora and Vesktop sit on the top and bottom half of the portrait monitor (confirmed by KWin, not visually).
