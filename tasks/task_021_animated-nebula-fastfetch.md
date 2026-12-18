# task_021: Animated Nebula planet in fastfetch

**Status:** in progress
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** Stage 3, "Animated fastfetch with a rotating Nebula symbol" (`TODO.md`)

## Current state
- fastfetch shows the small NixOS logo (`source = "nixos_small"` in `modules/home/shell.nix`). Every new interactive terminal runs `nebula-fetch` (was `fastfetch`).
- `nebula-fetch` (`modules/home/nebula-fetch.nix`) prints fastfetch with 42 columns of indent and draws an ASCII planet in the left 40 columns. The planet turns around its own axis in a background loop while the shell is in use.
- The planet frames are rendered at build time by `assets/nebula/render.awk` (60 frames, a ring, a hazy nebula surface that moves with the spin).
- The user's reference is a 40x42 px Terraria GIF (pink-purple glowing orb). We do not copy it into the repo.
- Tested: `nix build` (ShellCheck passes), `just check`, no-terminal fallback, and a simulated terminal answer in a pty (39 frames in 4 s, cursor saved and restored per frame).

## Task
An ASCII planet with a ring (Saturn-like) that spins around its own vertical axis, with a veiled nebula surface, next to the fastfetch info. It turns continuously, also while you type.
In scope: `assets/nebula/render.awk`, `modules/home/nebula-fetch.nix`, `modules/home/shell.nix` (calls `nebula-fetch`), `modules/home/default.nix` (import).
Out of scope: other hosts' symbols (Vital, Zenith, vm-nebula, solar), the final artwork, other terminals than the usual cursor codes support.

## Options
1. **A (first try, dropped):** A Kitty image, with SVG frames rendered by Nix and played by Kitty's own animation. The user found it too plain (a static-looking glow).
2. **B:** ASCII planet drawn by awk at build time, shown by a background loop that writes at a fixed place in the terminal (save cursor, move, write, restore cursor). Pro: works in any terminal, looks like the ASCII style the user asked for. Con: the position is fixed when the shell starts; if the screen scrolls, the planet can go stale.
- **Decision:** B, chosen by the user's request for an ASCII planet that spins on its own axis.

## Progress
- 2026-12-18 [claude] Ticket created. Plan: option A (Kitty image).
- 2026-12-18 [claude] Placeholder SVG symbol and 32 Kitty frames built; checked. Files: `assets/nebula/nebula.svg`, `modules/home/nebula-logo.nix` (both removed later).
- 2026-12-18 [user] `just switch` on nebula succeeded. [claude] `nebula-fetch` is in the PATH of a new shell; the kitty desktop entry has the new icon (task_019).
- 2026-12-18 [user] Feedback: "todes arsch", wanted an ASCII planet like Saturn turning on its own axis, with the veiled nebula look.
- 2026-12-18 [claude] Switched to option B. Files added: `assets/nebula/render.awk`, `modules/home/nebula-fetch.nix`. Changed: `modules/home/shell.nix` (`nebula-fetch` instead of `fastfetch`), `modules/home/default.nix` (import of `nebula-fetch.nix` instead of `nebula-logo.nix`). Removed: `modules/home/nebula-logo.nix`, `assets/nebula/nebula.svg`. `just check` passes; `nix build` passes ShellCheck.
- 2026-12-18 [claude] Fixed during the pty test: the loop stopped after one frame because `$$` pointed to the script itself; it now uses `$PPID` (the shell). Also fixed: no-terminal check opened nothing useful (`/dev/tty` exists without a terminal), and an unset variable when the terminal does not answer.

- 2026-12-18 [user] Feedback: the wait before the prompt feels very long; the planet has no colours.
- 2026-12-18 [claude] Colours added in `assets/nebula/render.awk`: violet-pink nebula palette, hot white glints, pink ring, twinkling stars (256-colour codes, width still 40). Measured: `nebula-fetch` returns in about 0.2 s when the terminal answers the cursor query, so the delay is not in the script itself; cause not yet found. Added `NEBULA_ANIMATE=0` (one still frame) to compare with and without the animation. Files: `assets/nebula/render.awk`, `modules/home/nebula-fetch.nix`. `just check` passes, `nix build` passes ShellCheck.

- 2026-12-18 [user] `just switch` ran; the colours show. Screenshot: no prompt, Ctrl+C needed before typing.
- 2026-12-18 [claude] Cause found in the screenshot: the planet (12 rows) is taller than the info text (about 10 rows). Its last rows drew over the prompt line, so the prompt was never visible and the cursor jumped. Fix: `nebula-fetch` adds empty lines until the info block is as tall as the planet, so the prompt comes below it. Files: `modules/home/nebula-fetch.nix`. `just check` passes, `nix build` passes, pty test: planet rows 18 to 29, prompt row 30. Not yet confirmed on screen.

## Open follow-ups
- [ ] Confirm on screen after `just switch`: prompt visible, typing works without Ctrl+C.
- [ ] Measure the start: `time bash -ic exit` vs. `time NEBULA_ANIMATE=0 bash -ic exit` in a new Kitty window.
- [ ] `just switch`, then open a new Kitty window: does the planet turn on the left, the text sit right of it (`textIndent = 42`, `width = 40` in `nebula-fetch.nix`), and does typing still work?
- [ ] Check the speed (0.1 s per frame, one turn is 6 s) and the look of the haze (`render.awk`: `haze`, `shade`, `tilt`).
- [ ] If the planet goes stale after the screen scrolls, decide: redraw on each prompt, or accept it.
- [ ] Per-host symbols for vm-nebula, solar and the others (TODO Stage 3) are not part of this ticket.
