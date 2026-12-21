# task_041: Kitty: back from the sliding tabs, tab bar stays on top

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- task_040 put the sliding tabs from `patricorgi/kitty-sliding-tabs` in place: `tab_bar.py` and the shader are copied to `~/.config/kitty/` (`modules/home/theme.nix`, `xdg.configFile`), with a pinned `fetchFromGitHub` (`slidingTabs`), `tab_bar_style = "custom"` and the Mocha tab colours and templates.
- `window_padding_width = 12` in `modules/home/shell.nix` was set only for the slide.
- The user finds the result not clean enough.

## Task
- Remove the sliding tabs: the repo fetch, the copied files, all custom tab settings.
- Keep the tab bar on the top edge (`tab_bar_edge = "top"`).
- Use Kitty's default tab style (no `tab_bar_style` line, so Kitty's default applies).
- Put `window_padding_width` back to 8, since the 12 px inset was only needed by the slide.
- In scope: `modules/home/theme.nix`, `modules/home/shell.nix`. Out of scope: Starship prompt, scrollback, notice (task_040, unchanged).

## Options
1. **A:** Remove the sliding tabs, keep only `tab_bar_edge = "top"`, Kitty's default style. Pro: smallest, no external code. Con: no fancy tabs.
2. **B:** Keep the repo, only switch to top edge. Pro: none; the user rejected the look.
- **Decision:** A. The user asked for the default look on top.

## Progress
- 2026-12-22 [claude] Ticket created, plan A.
- 2026-12-22 [claude] Removed `slidingTabs` and the `xdg.configFile` entries for `tab_bar.py` and the shader, and all custom tab settings (style, colours, templates, shader) in `modules/home/theme.nix`; kept `tab_bar_edge = "top"`. `window_padding_width` back to 8 in `modules/home/shell.nix`. `just check` passes; the evaluated nebula `kitty.conf` has `tab_bar_edge top` and no tab style line (Kitty default), no shader. Not applied yet. Files: `modules/home/theme.nix`, `modules/home/shell.nix`, `tasks/task_041_revert-sliding-tabs.md`, `TODO.md`

## Open follow-ups
- 2026-12-22 [claude] `just switch` done (exit 0). `~/.config/kitty/kitty.conf` on disk has `tab_bar_edge top`, `window_padding_width 8`, `scrollback_lines 5000`, `notify_on_cmd_finish`; the tab-bar files are gone from `~/.config/kitty/`.
- [ ] Open a new Kitty window and check that the tabs are on top and look like the default (the on-screen check is the user's).
