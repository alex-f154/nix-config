# task_019: Kitty logo as the terminal icon on all systems

**Status:** done
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** none

## Current state
- Kitty is the main terminal (`modules/home/shell.nix`, `programs.kitty`) and is pinned in the taskbar (`modules/home/plasma-layout.nix`, launcher `kitty`). It also opens on Ctrl+Alt+T (`modules/home/shortcuts.nix`, `services/kitty.desktop`).
- Kitty shows the stock icon from its package (`share/icons/hicolor/256x256/apps/kitty.png`, desktop file `kitty.desktop` with `Icon=kitty`).
- The repo has no custom Kitty icon yet. Vesktop already uses its own icon the same way (`modules/home/theme.nix`, `xdg.desktopEntries.vesktop`).
- `modules/home` is shared by all hosts (`users/lexo/home.nix`), so one change covers nebula, vm-nebula and solar.

## Task
Use the Kitty logo the user supplied (`~/Downloads/Kitty_Terminal_logo.png`, 1024x1024 RGBA) as the Kitty icon on every host, in the taskbar, the launcher and Ctrl+Alt+T's window list.
In scope: the image in `assets/icons/kitty.png`, the desktop entry for Kitty in `modules/home/theme.nix`.
Out of scope: the fastfetch logo (`modules/home/shell.nix`, still the NixOS logo), the Kitty colors and fonts, the start menu icon.

## Options
1. **A:** Own `xdg.desktopEntries.kitty` with the new icon, same pattern as Vesktop. Pro: the taskbar, the launcher and the window icon all change; no change to Kitty itself. Con: the desktop entry is a copy of the package's file and must stay in sync with it.
2. **B:** Replace the icon in the kitty package (overrideAttrs on `pkgs.kitty`). Pro: no copy of the desktop file. Con: rebuilds Kitty, and the icon theme cache may still show the old one.
3. **C:** Use the logo for fastfetch only. Pro: small. Con: not the taskbar or launcher icon, which is what "logo" most likely means here.
- **Decision:** A. It follows the Vesktop pattern in this repo and changes only the look.

## Progress
- 2026-12-18 [claude] Ticket created. Plan: option A. Copied the logo to `assets/icons/kitty.png` (1024x1024 RGBA PNG, 1.3 MB).
- 2026-12-18 [claude] Added `kittyIcon` and `xdg.desktopEntries.kitty` (same fields as kitty's package entry, icon swapped) in `modules/home/theme.nix`. First `just check` passed, but a check with `nix eval` showed Nix cannot read the untracked logo, so `just switch` would fail. Ran `git add -N assets/icons/kitty.png` (intent-to-add, nothing committed). `just check` passes again; the icon path evaluates on nebula. Files: `assets/icons/kitty.png`, `modules/home/theme.nix`, `tasks/task_019_kitty-logo.md`, `TODO.md`. Not applied yet.

## Open follow-ups
- [ ] Commit `assets/icons/kitty.png` with the rest of the rice changes; until then the flake only sees it through the intent-to-add mark.
- [ ] `just switch`, then log out and in (the icon cache refreshes at login).
- [ ] Check the taskbar pin, the launcher entry and Ctrl+Alt+T on screen.
- [ ] Check the icon on solar and vm-nebula too (same config, but not yet tested there).
- [ ] Decide whether fastfetch should show the Kitty logo too (see option C).
