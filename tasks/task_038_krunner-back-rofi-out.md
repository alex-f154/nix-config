# task_038: Rofi out, KRunner back on Win+R

**Status:** in progress
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** user | claude
**TODO item:** none

## Current state
- Win+R (`Meta+R`) runs rofi (`rofi -show combi`): hotkey `rofi-run` in `modules/home/shortcuts.nix` (lines 28-36).
- KRunner is switched off: `services/org.kde.krunner.desktop` `_launch = []` in `modules/home/shortcuts.nix` (line 5).
- rofi is installed and styled by `programs.rofi` in `modules/home/theme.nix` (theme gruvbox-dark, modes, fuzzy matching). Earlier tickets: task_004, task_011.
- The user sees no use for rofi and wants KRunner back.

## Task
Remove rofi completely (package, config, hotkey) and give Win+R back to KRunner.
- In scope: `modules/home/shortcuts.nix`, `modules/home/theme.nix` (the `programs.rofi` block only), this ticket, `TODO.md`.
- Out of scope: the Meta key (Kickoff start menu), other shortcuts, KRunner's own settings.

## Options
1. **A:** Remove rofi and set KRunner's launch key to `Meta+R`. Pro: Win+R works as on Windows, one launcher less. Con: KRunner's look is the Plasma default.
2. **B:** Keep rofi, only remove the hotkey. Pro: nothing else changes. Con: rofi stays installed without a key.

- **Decision:** A. Requested by the user on 2026-12-21.

## Progress
- 2026-12-21 [claude] Ticket created before the change. Files: `tasks/task_038_krunner-back-rofi-out.md`
- 2026-12-21 [claude] rofi removed: `programs.rofi` block deleted from `theme.nix` (this also removes the rofi package), `rofi-run` command hotkey replaced by an empty entry in `shortcuts.nix` (clears the old Meta+R in the live file). KRunner `_launch` = `Meta+R` in `shortcuts.nix`. `just check` passes; evaluated for nebula: `services/org.kde.krunner.desktop._launch = "Meta+R"`, `plasma-manager-commands.desktop.rofi-run = []`. Files: `modules/home/shortcuts.nix`, `modules/home/theme.nix`, `tasks/task_038_krunner-back-rofi-out.md`, `TODO.md`

## Open follow-ups
- [ ] `just boot` (applies at the next start; the running session is not changed)
- [ ] After the next start: Win+R opens KRunner, no rofi process, and `kglobalshortcutsrc` has no `rofi-run` line
