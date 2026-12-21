# task_035: WhiteSur title bars overlap neighbour windows

**Status:** done
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** none

## Current state
- `modules/home/theme.nix` uses the WhiteSur Aurorae decoration (task_034) for the title bars.
- The WhiteSur theme file `WhiteSurrc` reserves invisible frame space around the window for its drop shadow: `PaddingTop=21`, `PaddingBottom=79`, `PaddingLeft=41`, `PaddingRight=41`, and `Shadow=true`.
- Effect on the desktop: the window frame extends 79 px below the visible window and 41 px to each side. Windows look too short at the bottom, and the invisible frame overlaps the neighbour window (seen with Sonora next to Discord on the second monitor).
- Breeze has no such padding, so the windows looked normal before task_034.

## Task
- Keep the WhiteSur look (red, yellow, green buttons) and remove the extra frame space.
- In scope: a patched copy of the two WhiteSur theme folders in `modules/home/theme.nix`.
- Out of scope: the button position, the Breeze fallback (only if the patch does not work), own artwork.

## Options
1. **A:** Patch the copied `WhiteSurrc` at build time: all four paddings 0, `Shadow=false`. Pro: keeps the look, declarative. Con: the SVG was drawn for the padded frame, so the title bar graphic may be slightly off; needs a look at the screen.
2. **B:** Go back to the Breeze decoration. Pro: no overlap, known behaviour. Con: loses the traffic-light look.
3. **C:** Own Aurorae theme with the right geometry. Pro: exact. Con: a lot of SVG work (see task_034, option C).

- **Decision:** A, because the look is wanted. If the title bars look wrong after `just switch`, go back to B.

## Progress
- 2026-12-21 [claude] Ticket opened. Found the cause in the theme file: paddings 21/79/41/41 and `Shadow=true` in `WhiteSurrc`. Files: `tasks/task_035_aurorae-frame-padding.md`
- 2026-12-21 [claude] Patched the copied theme: all paddings 0 and `Shadow=false` in the config file of each folder. The copy now includes the scaled variants (`_x1.25` ... `_x2.0`), because KWin uses them on scaled displays. Checked: a test build gives 10 theme folders, each config with four zero paddings and `Shadow=false`. `just check` passes. Files: `modules/home/theme.nix`, `tasks/task_035_aurorae-frame-padding.md`, `TODO.md`. Not visually checked yet (no screen access here).
- 2026-12-21 [user] Screen check after `just switch`: the patched title bars are clipped (kitty's title bar cut off at the top, Sonora's missing, sides and bottom missing, no buttons on Firefox). The padding patch does not work with the SVGs.
- 2026-12-21 [claude] Closed with decision B (Breeze), as planned above: see task_036. The padding patch is removed from `modules/home/theme.nix`. Files: `tasks/task_035_aurorae-frame-padding.md`

## Open follow-ups
- [x] Look at the title bars after `just switch`: they are clipped, so the patch was reverted (task_036).
- [x] Fallback to Breeze (option B): done in task_036.
