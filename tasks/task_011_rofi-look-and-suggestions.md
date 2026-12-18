# task_011: Rofi launcher looks bare, no app suggestions

**Status:** in progress
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- Win+R runs `rofi -show run` (`modules/home/shortcuts.nix`). The prompt is bare: no app list, no icons, no theme in the repo.
- `rofi` is only a package in `modules/home/apps.nix`. There is no `programs.rofi` block, so rofi has no Nix-managed config.
- The user has a hand-made `~/.config/rofi/config.rasi` (created 2026-12-17 18:01, `@theme "gruvbox-dark"`, written by `rofi-theme-selector`). Home Manager does not manage it yet.

## Task
Make the Win+R launcher look like the other rice setups: theme, icons and suggestions (apps and typed commands) in one prompt. Keep the Windows-like flow: Win+R opens a prompt where you type a command. In scope: `modules/home/theme.nix` (look), `modules/home/apps.nix` (rofi package), `modules/home/shortcuts.nix` (command). Out of scope: other launchers, KRunner.

## Options
1. **A:** Keep `rofi -show run`, add only a theme. Pro: smallest change. Con: still no app suggestions or icons.
2. **B:** `rofi -show combi` with `combi-modi = "drun,run"`, a theme, and icons. Apps appear as suggestions and typed commands still run. Pro: matches the "suggestions" look, Win+R stays a run prompt. Con: a bit more visible than the plain run prompt.
- **Decision:** B. Rofi's config is `programs.rofi.settings` (Home Manager writes `~/.config/rofi/config.rasi`); the theme is `programs.rofi.theme`. The look goes into `theme.nix`, the command into `shortcuts.nix`.

## Progress
- 2026-12-17 [claude] Ticket created. Cause of the bare prompt: `-show run` lists only commands and the config has no theme. Plan B. Files: `tasks/task_011_rofi-look-and-suggestions.md`
- 2026-12-17 [claude] `programs.rofi` added to `theme.nix` (theme `gruvbox-dark`, `modi = combi,drun,run`, `combi-modi = drun,run`, `show-icons`). `rofi` removed from `apps.nix` (the module installs it). Win+R command changed to `rofi -show combi` in `shortcuts.nix`. `just check` passes, `just switch` applied. Live `~/.config/rofi/config.rasi` is now the Home Manager file; the old one is `config.rasi.hm-backup`. Files: `modules/home/theme.nix`, `modules/home/apps.nix`, `modules/home/shortcuts.nix`
- 2026-12-17 [claude] Colleague's rofi settings merged into `programs.rofi.settings` in `theme.nix`: `matching = "fuzzy"`, `sort = true`, `sorting-method = "fzf"`, `drun-match-fields = "name,generic,keywords"`, `cache-dir`. Their `enable = lib.mkDefault true` is not needed (`enable = true` is already set). Their hotkey `Meta+P` → `rofi -show drun` is not added: Win+P is display switching on Windows, and the Windows-like workflow must stay. `just check` passes. Not applied yet. Files: `modules/home/theme.nix`, `tasks/task_011_rofi-look-and-suggestions.md`, `TODO.md`
- 2026-12-17 [claude] `just switch` failed in the Home Manager step, not in the rofi build: `~/.config/mimeapps.list` would be backed up to `mimeapps.list.hm-backup`, which already existed (the pre-Home-Manager original from 20:02). Fix on the machine: that original is renamed to `~/.config/mimeapps.list.hm-backup-original`; nothing in the repo changed. Next: run `just switch` again. Files: none

## Open follow-ups
- [ ] Log out and back in, press Win+R: apps with icons should show, and typed commands should still run. Not checked visually yet.
- [ ] If the look is not right, pick another theme with `rofi-theme-selector` and copy the name into `theme.nix`.
- [ ] Delete `~/.config/rofi/config.rasi.hm-backup` once the look is accepted.
