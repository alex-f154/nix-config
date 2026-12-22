# task_044: Planet blank bottom row

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- `assets/nebula/render.awk` draws the planet on `H` rows. `modules/home/nebula-fetch.nix` passes `H = 17`, the number of info lines.
- The ring's front part (`=`, `ringFront`) reaches the last row (row 16) in 9 of 60 frames. Dim stars (`.`) sit on that row in most frames.
- On the Kitty screen the ring bars and the stars sit on the same line as the colour dots, right above the prompt (`homelab main`). The user sees them as stripes above the prompt.

## Task
Keep the last row of the planet empty in every frame, so there is always one blank line above the prompt.
- In scope: the last row of the planet in `assets/nebula/render.awk`.
- Out of scope: the planet's size, position and shading, the info text, the prompt, the frame count and timing.

## Options
1. **A:** Skip the last row in `render.awk` (no ring, no stars there). Pro: one line changed, geometry and the rest of the planet stay as they are. Con: the planet loses its bottom row of dots; the ring's lowest bars are gone too.
2. **B:** Shrink the planet to `H - 1` rows and centre it in the rows above. Pro: the planet stays centred. Con: changes the geometry and the look of every frame.
3. **C:** Remove only the ring bars in the last row, keep the stars. Pro: smallest visual change. Con: the row is not empty, so the "blank line" is not guaranteed.
- **Decision:** A. The user asked for an empty line above the prompt, and A is the smallest change that guarantees it.

## Progress
- 2026-12-22 [claude] Ticket created. Work starts: last row of the planet blank. Files: `tasks/task_044_planet-blank-bottom-row.md`
- 2026-12-22 [claude] Option A: `continue` on the last row in the row loop, so no ring and no stars are drawn there. Geometry (H = 17) unchanged. Checked: all 60 frames rendered with H = 17 have no character on the last row; frame 07 is identical to the old frame apart from that row. `just check` passes; not applied. Files: `assets/nebula/render.awk`, `tasks/task_044_planet-blank-bottom-row.md`, `TODO.md`
- 2026-12-22 [user] `just switch` on nebula: exit 0, the planet frames were rebuilt, applied. Files: none

## Open follow-ups
- [ ] Open a new Kitty window: one blank line above the prompt, planet otherwise unchanged.
