# task_043: Compact fastfetch with section lines

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- `programs.fastfetch` in `modules/home/shell.nix` had 19 lines: title, four groups of info lines separated by empty `break` lines, and the colour dots.
- The Pkgs line was very long (`38 (flatpak-user), 2120 (nix-system), 1215 (nix-user)`). The user does not need it.
- The values were long: OS showed the arch, CPU and GPU showed the full model strings, disk lines showed the filesystem type.
- `modules/home/nebula-fetch.nix` drew the planet with `height = 19` to match the 19 info lines.

## Task
Make the fastfetch output more compact and give each group a section header with a line, as in the reference screenshots (section lines with a title, icons on the keys).
- In scope: `modules/home/shell.nix` (module list, format strings, colours), `modules/home/nebula-fetch.nix` (planet height, to match the new line count).
- Out of scope: the Nebula planet's drawing (`assets/nebula/render.awk`), the Plasma look, the per-host logo (TODO Stage 3).

## Options
1. **A:** Section headers as a `custom` line with `──` characters, in place of the empty `break` lines. Pro: no extra height, works with the current icons. Con: the line is fixed-width text, not a real border.
2. **B:** Full box borders around each group, as in the Windows screenshot. Pro: closest to the reference. Con: fastfetch has no box module; needs a fixed width and more lines.
3. **C:** Keep the blank lines and only shorten the values and remove Pkgs. Pro: smallest change. Con: no sections.
- **Decision:** A. Section lines take the place of the blank lines, so the block stays short. Box borders (B) would add lines and need a fixed width. Option C was not enough for the look the user asked for.

## Progress
- 2026-12-22 [claude] Ticket created. Work starts: compact layout with section lines. Files: `tasks/task_043_fastfetch-compact-sections.md`
- 2026-12-22 [claude] Option A. Pkgs removed. Three section headers (System, Desktop, Hardware) with `custom` modules, 38 columns, sky blue `#89dceb`. Short values: OS `{name} {version}`, kernel `{release}`, GPU `{name}`, RAM and disks `{used} / {total} ({percentage})`. 17 info lines instead of 19. Files: `modules/home/shell.nix`
- 2026-12-22 [claude] Planet height 19 -> 17 in `modules/home/nebula-fetch.nix`. Checked: `just check` passes; the generated config renders 17 lines with the headers; the planet frames render at H=17 (340 px). Not applied. Files: `modules/home/nebula-fetch.nix`, `TODO.md`
- 2026-12-22 [user] The sky blue of the section lines did not fit the palette.
- 2026-12-22 [claude] Section lines changed from sky blue `#89dceb` to lavender `#b4befe`. `just check` passes; not applied. Files: `modules/home/shell.nix`

## Open follow-ups
- [ ] `just switch`, then open a new Kitty window: the headers, the planet height and the text position.
- [ ] Decide whether the headers should get icons too (the keys already have them).
