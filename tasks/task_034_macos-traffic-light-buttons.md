# task_034: macOS traffic-light window buttons

**Status:** done
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** none

## Current state
- Window buttons are drawn by the default Breeze decoration. Breeze uses grey icons, no colors.
- `modules/home/plasma-layout.nix` (`kwin.titlebarButtons`) sets the order and places them on the right: minimize, maximize, close (Windows order).
- No window decoration theme is set in the repo. Colors and icons belong in `modules/home/theme.nix` (look layer, CLAUDE.md).
- `pkgs.whitesur-kde` (nixpkgs, 2024-11-18) ships the Aurorae themes `WhiteSur` and `WhiteSur-dark`. Their close, minimize and maximize buttons are red, yellow and green circles, like macOS.

## Task
- Use the WhiteSur Aurorae decoration for the window title bars, with the light variant in light mode and the dark variant in dark mode (follows `my.theme.dark`).
- Keep the button order and side from `plasma-layout.nix` (right side, Windows order).
- Out of scope: moving the buttons to the left side (macOS layout), the macOS global theme, the macOS icon theme, the WhiteSur GTK theme, own button artwork.

## Options
1. **A:** Aurorae theme WhiteSur (from nixpkgs `whitesur-kde`), only the two Aurorae folders copied into the profile. Pro: real traffic-light colors, declarative, no download. Con: Aurorae themes are drawn by KWin's Aurorae engine, not Breeze, so the title bar may look a bit different from other Plasma apps.
2. **B:** Breeze with colored buttons via a color scheme. Pro: stays on the native decoration. Con: Breeze does not offer colored close, minimize and maximize buttons; this does not give the macOS look.
3. **C:** Own Aurorae theme. Pro: full control. Con: a lot of SVG work for the same result as A.

- **Decision:** A. It gives the look with no own artwork, and the folders come from nixpkgs.

## Progress
- 2026-12-21 [claude] Ticket opened. Checked `nix build nixpkgs#whitesur-kde`: the Aurorae folders WhiteSur and WhiteSur-dark have red, yellow and green buttons. Files: `tasks/task_034_macos-traffic-light-buttons.md`
- 2026-12-21 [claude] WhiteSur Aurorae decoration set in `theme.nix`: the two theme folders are copied into the profile, kwinrc `[org.kde.kdecoration2]` uses `WhiteSur-dark` when `my.theme.dark` is on, `WhiteSur` otherwise. Button order unchanged (right: minimize, maximize, close). Checked: the evaluated kwinrc for nebula has the Aurorae library and theme, `ButtonsOnRight=IAX`. `just check` passes. Files: `modules/home/theme.nix`, `tasks/task_034_macos-traffic-light-buttons.md`, `TODO.md`. Not applied with `just switch` yet.
- 2026-12-21 [claude] Closed as superseded by task_036: after `just switch` the WhiteSur title bars were clipped (see task_035). The decoration is back to Breeze. The colours from this task are gone. Files: `tasks/task_034_macos-traffic-light-buttons.md`

## Open follow-ups
- [ ] Decide whether a traffic-light look is wanted at all, now that the Aurorae version is removed (task_036). Today the buttons stay on the right, Breeze style.
