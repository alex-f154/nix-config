# task_033: Taskbar settings from the live desktop into the config

**Status:** done
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** user
**TODO item:** none

## Current state
- The user changed the taskbar by hand on nebula (live file `~/.config/plasma-org.kde.plasma.desktop-appletsrc`, not in the repo).
- Differences between the live taskbar and `modules/home/plasma-layout.nix` (before this ticket):
  - Pins: `systemsettings.desktop` added as the first pin; `org.vinegarhq.Sober` (Roblox) and `virt-manager` no longer pinned.
  - Pin order: `steam` now sits before `termius-app`.
  - Panel thickness: 40 px live, 36 px in the config (`[PlasmaViews][Panel 102][Defaults] thickness=40`).
  - Task manager: `taskMaxWidth=Narrow` and `highlightWindows=true` are set live, not in the config.

## Task
- Copy the taskbar settings as they are now into `modules/home/plasma-layout.nix`, so that `just switch` gives the same bar.
- In scope: pins and their order, panel height, task manager options listed above.
- Out of scope: the tray, clock, show-desktop button and kickoff (they already match the live file).

## Options
1. **A:** Copy the live state by hand into the Nix config. Pro: matches the desktop the user chose. Con: nothing else is checked.
2. **B:** Keep the config and reset the live bar on the next switch. Pro: no transcription. Con: throws away the user's changes.

- **Decision:** A. The user asked to take the settings over as they are.

## Progress
- 2026-12-21 [claude] Ticket opened. Read the live file and the config; plan: copy pins, order, height 40 and the two task manager options. Files: `tasks/task_033_taskbar-live-settings.md`
- 2026-12-21 [claude] Live taskbar copied into the config: pins are now System Settings, Luciole, kitty, Firefox, Sonora, Vesktop, Steam (nebula only), termius-app; Sober and virt-manager dropped; panel height 36 -> 40; `taskMaxWidth = "Narrow"` and `highlightWindows = true` added. Checked: the evaluated launcher string for nebula equals the live `launchers=` line. Files: `modules/home/plasma-layout.nix`, `tasks/task_033_taskbar-live-settings.md`, `TODO.md`. `just check` passes. Not applied with `just switch` yet.

## Open follow-ups
- [ ] `just switch` on nebula, then check the bar (log out and in if the pins do not update).
- [ ] Confirm that dropping Sober and virt-manager from the pins was intended; re-add them in `plasma-layout.nix` if not.
