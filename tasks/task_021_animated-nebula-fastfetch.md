# task_021: Animated Nebula planet in fastfetch

**Status:** in progress
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** Stage 3, "Animated fastfetch with a rotating Nebula symbol" (`TODO.md`)

## Current state
- fastfetch shows the small NixOS logo (`source = "nixos_small"` in `modules/home/shell.nix`). Every new interactive terminal runs `nebula-fetch` (was `fastfetch`).
- `nebula-fetch` (`modules/home/nebula-fetch.nix`) shows a coloured ASCII planet in the left 40 columns as a Kitty animation, and prints fastfetch with 42 columns of indent. Other terminals get plain fastfetch.
- The planet frames are rendered at build time by `assets/nebula/render.awk` (60 frames, a ring, a hazy nebula surface that moves with the spin).
- The user's reference is a 40x42 px Terraria GIF (pink-purple glowing orb). We do not copy it into the repo.
- Tested: `nix build` (ShellCheck passes), `just check`, no-terminal fallback, and a simulated terminal answer in a pty (39 frames in 4 s, cursor saved and restored per frame).

## Task
An ASCII planet with a ring (Saturn-like) that spins around its own vertical axis, with a veiled nebula surface, next to the fastfetch info. It turns continuously, also while you type.
In scope: `assets/nebula/render.awk`, `modules/home/nebula-fetch.nix`, `modules/home/shell.nix` (calls `nebula-fetch`), `modules/home/default.nix` (import).
Out of scope: other hosts' symbols (Vital, Zenith, vm-nebula, solar), the final artwork, other terminals than the usual cursor codes support.

## Options
1. **A (first try, dropped):** A Kitty image, with SVG frames rendered by Nix and played by Kitty's own animation. The user found it too plain (a static-looking glow).
2. **B (dropped):** ASCII planet drawn by awk, shown by a background loop that writes at a fixed place in the terminal (save cursor, move, write, restore cursor). Pro: works in any terminal. Con: it shares the save-cursor slot with ble.sh, so the typing cursor jumped; the planet overwrote the prompt line until the info block was padded.
3. **C:** The same colored ASCII planet, drawn as PNG frames at build time and played by Kitty's animation. Pro: no cursor writes, no loop, kitty keeps the image with the text when the screen scrolls. Con: Kitty only (other terminals get plain fastfetch).
- **Decision:** C, chosen after B broke the cursor. The look stays the ASCII planet the user asked for.

## Progress
- 2026-12-18 [claude] Ticket created. Plan: option A (Kitty image).
- 2026-12-18 [claude] Placeholder SVG symbol and 32 Kitty frames built; checked. Files: `assets/nebula/nebula.svg`, `modules/home/nebula-logo.nix` (both removed later).
- 2026-12-18 [user] `just switch` on nebula succeeded. [claude] `nebula-fetch` is in the PATH of a new shell; the kitty desktop entry has the new icon (task_019).
- 2026-12-18 [user] Feedback: "todes arsch", wanted an ASCII planet like Saturn turning on its own axis, with the veiled nebula look.
- 2026-12-18 [claude] Switched to option B. Files added: `assets/nebula/render.awk`, `modules/home/nebula-fetch.nix`. Changed: `modules/home/shell.nix` (`nebula-fetch` instead of `fastfetch`), `modules/home/default.nix` (import of `nebula-fetch.nix` instead of `nebula-logo.nix`). Removed: `modules/home/nebula-logo.nix`, `assets/nebula/nebula.svg`. `just check` passes; `nix build` passes ShellCheck.
- 2026-12-18 [claude] Fixed during the pty test: the loop stopped after one frame because `$$` pointed to the script itself; it now uses `$PPID` (the shell). Also fixed: no-terminal check opened nothing useful (`/dev/tty` exists without a terminal), and an unset variable when the terminal does not answer.

- 2026-12-18 [claude] Switched to option C (below): the planet is drawn as coloured characters, rendered to PNG frames at build time, and played by Kitty. The background loop is gone. Cause of the cursor problem: ble.sh and the loop both use ESC 7 / ESC 8 (one shared save slot), so the loop moved the typing cursor to a stale position (seen in the screenshot as a block next to the info text). Files: `assets/nebula/render.awk` (SVG output), `modules/home/nebula-fetch.nix` (Kitty placement, no cursor query, no loop). `just check` passes, `nix build` passes ShellCheck, 60 PNG frames, simulated Kitty run: first frame identical to the file. Not yet confirmed on screen.
- 2026-12-18 [user] "Only on nebula; the other systems get their own logo later."
- 2026-12-18 [claude] Per-host switch `my.nebulaFetch.enable` (default off) in `modules/home/nebula-fetch.nix`, set to true in `hosts/nebula/default.nix`. `modules/home/shell.nix` starts `nebula-fetch` only when it is on, otherwise `fastfetch`. Checked with `nix eval`: nebula runs `nebula-fetch`, vm-nebula and solar run `fastfetch`. `just check` passes. Files: `modules/home/nebula-fetch.nix`, `modules/home/shell.nix`, `hosts/nebula/default.nix`.
- 2026-12-18 [user] Feedback: the wait before the prompt feels very long; the planet has no colours.
- 2026-12-18 [claude] Colours added in `assets/nebula/render.awk`: violet-pink nebula palette, hot white glints, pink ring, twinkling stars (256-colour codes, width still 40). Measured: `nebula-fetch` returns in about 0.2 s when the terminal answers the cursor query, so the delay is not in the script itself; cause not yet found. Added `NEBULA_ANIMATE=0` (one still frame) to compare with and without the animation. Files: `assets/nebula/render.awk`, `modules/home/nebula-fetch.nix`. `just check` passes, `nix build` passes ShellCheck.

- 2026-12-18 [user] `just switch` ran; the colours show. Screenshot: no prompt, Ctrl+C needed before typing.
- 2026-12-18 [claude] Cause found in the screenshot: the planet (12 rows) is taller than the info text (about 10 rows). Its last rows drew over the prompt line, so the prompt was never visible and the cursor jumped. Fix: `nebula-fetch` adds empty lines until the info block is as tall as the planet, so the prompt comes below it. Files: `modules/home/nebula-fetch.nix`. `just check` passes, `nix build` passes, pty test: planet rows 18 to 29, prompt row 30. Not yet confirmed on screen.

- 2026-12-18 [user] Asked for the planet tilted 45 degrees, and the ring to move too. Decision: option A (tilt) combined with option B (the ring opens and closes once per turn), as the comparison page recommended.
- 2026-12-18 [claude] `assets/nebula/render.awk`: axis and ring tilted 45 degrees (screen point turned into the planet's frame, light turned the same way), ring flatness `0.4 + 0.22 * sin(theta)`. Checked by rendering frames 0 and 15 to PNG. `modules/home/nebula-fetch.nix`: `fastfetch` is an alias for `nebula-fetch` on nebula only. `just check` passes; the alias evaluates on nebula and is absent on solar. Not committed yet; not applied yet.

- 2026-12-18 [user] `just switch` done. The planet was cut off at the top and bottom (the tilted ring needs about 7 rows above and below the centre), and fastfetch showed `nebula-fetch` as the terminal.
- 2026-12-18 [claude] Planet larger: `Rx = 10.5`, `Ry = 5.25` in `assets/nebula/render.awk`; area 14 rows (`height = 14` in `modules/home/nebula-fetch.nix`). Rendered frames checked as PNG. Terminal module fixed to `format = "kitty"` in `modules/home/shell.nix`, because the wrapper hides the real terminal. `just check` passes. Not applied yet.

- 2026-12-18 [user] Too much empty space under the planet: either centred, or no empty space.
- 2026-12-18 [claude] The planet now takes the height of the info text: `height = 19` in `modules/home/nebula-fetch.nix` (the 19 info lines), and the script computes the info first and places the picture with `r=<info lines>`, so it stays in step with the text. The old spare-lines logic is gone. Checked: placement `r=19` against 19 info lines. `just check` and `nix build` pass. Not applied yet.

## Open follow-ups
- [ ] Confirm on screen after `just switch`: prompt visible, typing works without Ctrl+C.
- [ ] Measure the start: `time bash -ic exit` vs. `time NEBULA_ANIMATE=0 bash -ic exit` in a new Kitty window.
- [ ] `just switch`, then open a new Kitty window: does the planet turn on the left, the text sit right of it (`textIndent = 42`, `width = 40` in `nebula-fetch.nix`), and does typing still work?
- [ ] Check the speed (0.1 s per frame, one turn is 6 s) and the look of the haze (`render.awk`: `haze`, `shade`, `tilt`).
- [ ] If the planet goes stale after the screen scrolls, decide: redraw on each prompt, or accept it.
- [ ] Per-host symbols for vm-nebula, solar and the others (TODO Stage 3) are not part of this ticket.
