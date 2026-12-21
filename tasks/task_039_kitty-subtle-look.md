# task_039: Kitty: cursor trail and subtle dimming of inactive panes

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- Kitty's look is set in `modules/home/theme.nix` (Catppuccin Mocha theme file, font JetBrainsMono Nerd Font Mono, size 11).
- Window settings are in `modules/home/shell.nix` (`programs.kitty.settings`): `background_opacity = "0.92"`, `window_padding_width = 8`, `tab_bar_style = "powerline"`.
- No cursor effect and no dimming of inactive panes yet.

## Task
Quick visual touches for Kitty, no new packages, no change to keys or behaviour.
- In scope: a cursor trail (`cursor_trail`, `cursor_trail_decay`) and a subtle dimming of text in inactive panes (`inactive_text_alpha`), both in `modules/home/theme.nix` (look layer).
- Out of scope: a wallpaper behind the text (user declined), bold active tab (user did not want it), title bar changes (`hide_window_decorations`), keybindings.

## Options
1. **A:** Only the two requested options in `theme.nix`. Pro: small, look-only. Con: none noticeable.
2. **B:** Also a wallpaper background and a bold active tab. Pro: more change. Con: declined by the user.
- **Decision:** A. The user accepted the cursor trail and a subtle dimming; the other ideas were declined or not wanted.

## Progress
- 2026-12-22 [claude] Ticket created, plan A.
- 2026-12-22 [claude] Added `programs.kitty.settings` with `cursor_trail = 1`, `cursor_trail_decay = "0.1 0.4"`, `inactive_text_alpha = 0.85` in `modules/home/theme.nix`. `just check` passes; the evaluated nebula `kitty.conf` contains all three lines. Not applied yet. Files: `modules/home/theme.nix`, `tasks/task_039_kitty-subtle-look.md`, `TODO.md`

## Open follow-ups
- [ ] `just switch`, open a new Kitty window, check the cursor trail and the dimming of inactive panes.
