# task_027: Kate as default text editor

**Status:** in progress
**Created:** 2026-12-20 | **Updated:** 2026-12-20 | **Owner:** claude
**TODO item:** none

## Current state
- Text files (`text/plain`, `text/markdown`, JSON, YAML, ...) open in micro, set in `modules/home/apps.nix` (`xdg.mimeApps`).
- Home Manager owns `~/.config/mimeapps.list` (read-only symlink into the Nix store), so changes in System Settings > Default Applications are not saved.

## Task
Open text files in Kate. micro stays the terminal `$EDITOR` (`modules/nixos/core.nix`). Out of scope: making the GUI dialog writable.

## Options
1. **A:** Point the text MIME types to `org.kde.kate.desktop` in `apps.nix`. Pro: declarative, same on all hosts. Con: default apps can only be changed in Nix.
2. **B:** Drop `xdg.mimeApps` and let Plasma write `mimeapps.list`. Pro: GUI works. Con: loses the declarative defaults (Luciole, Dragon Player, URL handlers).
- **Decision:** A, keeps every default in the repo.

## Progress
- 2026-12-20 [claude] Renamed `microTypes` to `textTypes`, handler now `org.kde.kate.desktop`. Files: `modules/home/apps.nix`, `tasks/task_027_kate-default-text-editor.md`, `TODO.md`

## Open follow-ups
- [ ] `just switch`, then open a `.txt` file from Luciole and check it opens in Kate
