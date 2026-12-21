# task_015: Desktop font to GoMono Nerd Font

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** Stage 1: Look, "Change the font to GoMono Nerd Font" (`TODO.md`)

## Current state
- Plasma's general UI font is "Inter" (`programs.plasma.fonts.general` in `modules/home/theme.nix`).
- Installed system fonts are in `fonts.packages` in `modules/nixos/plasma.nix`: inter, noto, jetbrains-mono. GoMono is not installed.
- The terminal (`modules/home/shell.nix`, kitty) uses JetBrains Mono. It is not part of this ticket.
- The font named in the mokyu setup (`otw.md`) is GoMono Nerd Font.

## Task
Set the desktop font to GoMono Nerd Font. In scope: the Plasma general font (`modules/home/theme.nix`) and the font package (`modules/nixos/plasma.nix`). Out of scope: kitty's font, the fixed-width font for other apps, font sizes.

## Options
1. **A:** Only the Plasma general font. Pro: smallest change, kitty stays JetBrains Mono. Con: fixed-width font in other apps still differs.
2. **B:** Plasma general font plus `fonts.fixed` and kitty. Pro: one font everywhere. Con: bigger change, not asked for.
- **Decision:** A. The request was for the desktop font, and kitty and the fixed font can follow later if the look is right.

## Progress
- 2026-12-17 [claude] Family name checked in the built package: `GoMono Nerd Font` (regular; `Mono` and `Propo` are the other variants). `programs.plasma.fonts.general.family` set in `modules/home/theme.nix`; `nerd-fonts.go-mono` added to `fonts.packages` in `modules/nixos/plasma.nix`. `just check` passes. Not applied yet. Files: `modules/home/theme.nix`, `modules/nixos/plasma.nix`, `tasks/task_015_gomono-font.md`, `TODO.md`

- 2026-12-21 [claude] Superseded by `tasks/task_030_fonts-jetbrains-sf-pro.md`: GoMono is removed again. UI uses SF Pro Display, code and the terminal use JetBrains Mono Nerd Font. Files: `modules/home/theme.nix`, `modules/nixos/plasma.nix`. Nothing was applied on a machine, so nothing to undo there.

## Open follow-ups
- [x] Superseded by task_030 (GoMono no longer used). The follow-ups below are moot.
- [ ] Run `just switch`, log out and back in, check the font in menus, window titles and the desktop. (moot, see task_030)
- [ ] Decide whether kitty and the fixed-width font should also be GoMono (option B). (moot, see task_030)
- [ ] Mark the TODO item `[x]` after the switch is checked on screen. (moot, see task_030)
