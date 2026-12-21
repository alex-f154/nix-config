# task_042: Kitty tab bar style: separator

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- Tab bar is on top (`tab_bar_edge = "top"`, `modules/home/theme.nix`), no `tab_bar_style` set, so Kitty's default `fade` style applies: gradient edges that look goofy to the user.
- Sliding tabs are gone (task_041).

## Task
Switch the tab bar to Kitty's `separator` style: flat tabs with a thin line between them, no gradient. Rounded edges are not possible with Kitty's built-in styles.
- In scope: `tab_bar_style = "separator"` in `modules/home/theme.nix`.
- Out of scope: custom drawing, rounded corners, shaders, keybindings.

## Options
1. **A:** `separator`. Pro: flat and quiet, built in. Con: no rounded corners.
2. **B:** `powerline`. Pro: flat arrow segments. Con: busier than separator.
- **Decision:** A. The user picked the second option (separator) from the list.

## Progress
- 2026-12-22 [claude] Ticket created, plan A.
- 2026-12-22 [claude] `tab_bar_style = "separator"` added in `modules/home/theme.nix`. `just check` passes; `just switch` exit 0; `~/.config/kitty/kitty.conf` has `tab_bar_style separator`.

## Open follow-ups
- 2026-12-22 [claude] Separator was Kitty's default `┇`, which looks dashed. `tab_separator = " │"` added in `modules/home/theme.nix`. `just check` passes; `just switch` exit 0; `~/.config/kitty/kitty.conf` has `tab_separator  │`.

## Open follow-ups
- [ ] Open a new Kitty window and check the tab bar (flat, solid line, no gradient).
