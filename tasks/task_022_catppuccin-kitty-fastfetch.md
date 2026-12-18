# task_022: Catppuccin Mocha in Kitty and fastfetch

**Status:** in progress
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** Stage 1, "Change the color scheme (current one is not liked; decide which one)" (`TODO.md`)

## Current state
- Kitty uses the Everforest theme (`programs.kitty.themeFile` was in `modules/home/shell.nix`).
- fastfetch text is in the default colours (`modules/home/shell.nix`, `programs.fastfetch`).
- The Plasma look (Breeze Dark, Evergreen accent `#093824`) is not changed by this ticket.
- The user said the terminal looks dull and does not match the rest of the look. They chose Catppuccin Mocha.

## Task
Use Catppuccin Mocha for the Kitty terminal and for the fastfetch text on all hosts.
In scope: the Kitty theme (`modules/home/theme.nix`, moved out of `shell.nix` because colours are look), the fastfetch colours (`modules/home/shell.nix`).
Out of scope: the Plasma colour scheme and accent (TODO Stage 1, still open), the Nebula planet's colours (`assets/nebula/render.awk`), other apps.

## Options
1. **A:** Catppuccin Mocha for Kitty and fastfetch only. Pro: small, the palette already fits the pink-violet planet. Con: Plasma stays green.
2. **B:** Catppuccin for Kitty, fastfetch and Plasma (colour scheme and accent). Pro: one look everywhere. Con: bigger change, touches the Plasma look.
3. **C:** Gruvbox Dark. Pro: matches rofi. Con: the user chose Catppuccin.
- **Decision:** A, chosen by the user ("Catppuccin Mocha"). Plasma follows later under the TODO Stage 1 item.

## Progress
- 2026-12-18 [claude] Ticket created. Decision A.
- 2026-12-18 [claude] Kitty theme set to `Catppuccin-Mocha` in `modules/home/theme.nix`; the old `themeFile` line in `modules/home/shell.nix` removed. Checked: the built `kitty.conf` includes the theme (background `#1E1E2E`, foreground `#CDD6F4`).
- 2026-12-18 [claude] fastfetch colours in `modules/home/shell.nix`: title `#f5c2e7`, keys `#cba6f7`, output `#cdd6f4`. Checked in a pty with a test config: hex colours come out as truecolour codes. `just check` passes.

- 2026-12-18 [user] fastfetch text was still in the default colours: fastfetch drops colours when its output goes into a pipe. `nebula-fetch` now uses `--pipe false` (branch `fastfetch-pipe-colours`, commit `a8679f6`). Confirmed on screen by the user.
- 2026-12-18 [user] Asked for a layout like a reference screenshot, without battery. Layout in `modules/home/shell.nix`: groups separated by `break`, icon and label per line (`display.key.type = "both-1"`), Pkgs, DE, WM, Shell, Term, CPU, GPU, RAM, Disk and Data (`/mnt/data`), colour dots at the end. Checked with the generated config file: `just check` passes.

## Open follow-ups
- [ ] `just switch`, then open a new Kitty window: the theme and the fastfetch colours show.
- [ ] Decide whether Plasma follows (colour scheme and accent), TODO Stage 1.
- [ ] Commit (the branch `task-021-nebula-planet` is pushed; this change is not committed yet).
