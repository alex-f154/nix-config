# task_036: Back to the Breeze title bars

**Status:** done
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** none

## Current state
- task_034 put the WhiteSur Aurorae decoration in place, task_035 patched its frame paddings to 0.
- After `just switch`, the title bars look broken (user check, screenshot): the kitty title bar is cut off at the top edge, the Sonora title bar is missing, the sides and the bottom of the frames are missing, and Firefox shows no traffic-light buttons.
- `modules/home/theme.nix`: `whitesurAurorae` copy in `home.packages`; kwinrc `[org.kde.kdecoration2]` with `library = org.kde.kwin.aurorae` and `theme = __aurorae__svg__WhiteSur(-dark)`.
- Before task_034 the decoration was Breeze (`library = org.kde.breeze`, no theme key). `modules/home/plasma-layout.nix` (`kwin.titlebarButtons`) is unchanged.

## Task
- Go back to the default Breeze decoration: set the library to `org.kde.breeze`, remove the WhiteSur package and its Aurorae kwinrc entry from `modules/home/theme.nix`.
- In scope: `modules/home/theme.nix`, the ticket and the TODO log. Button order and side stay as they are.
- Out of scope: own button artwork, the macOS global theme, moving the buttons to the left.
- Tickets task_034 and task_035 are closed as done with this decision (superseded), not deleted.

## Options
1. **A:** Breeze again (the fallback named in task_035). Pro: known look, nothing clipped. Con: no red, yellow and green buttons.
2. **B:** Keep WhiteSur with the original paddings (no patch). Pro: keeps the colours. Con: the frame overlaps the neighbour windows (the problem from task_035).
3. **C:** Own Aurorae theme with the right geometry. Pro: exact. Con: a lot of SVG work (task_034, option C).

- **Decision:** A. The patched WhiteSur look is clipped on screen, and the user asked to go back to the default.

## Progress
- 2026-12-21 [claude] Ticket opened after the user reported the broken title bars with the task_035 patch. Files: `tasks/task_036_back-to-breeze-decoration.md`
- 2026-12-21 [claude] Removed the `whitesurAurorae` copy and its `home.packages` entry from `theme.nix`; kwinrc `[org.kde.kdecoration2]` now sets `library = "org.kde.breeze"`. Checked: the evaluated kwinrc for nebula has `library = org.kde.breeze`, and no WhiteSur package is in `home.packages`. `just check` passes. Files: `modules/home/theme.nix`, `tasks/task_036_back-to-breeze-decoration.md`, `TODO.md`, `tasks/task_034_macos-traffic-light-buttons.md`, `tasks/task_035_aurorae-frame-padding.md`

## Open follow-ups
- [ ] `just switch`, then log out and in; check that the title bars are Breeze again.
- [ ] A leftover `theme` key may remain in `~/.config/kwinrc` after the switch (plasma-manager does not delete keys it no longer sets). Breeze ignores it.
