# task_057: Short Kitty tab titles

**Status:** done
**Created:** 2027-01-01 | **Updated:** 2027-01-02 | **Owner:** both
**TODO item:** none

## Current state
- Kitty tab titles come from the running program or the shell (Kitty default `tab_title_template "{title}"`, no length limit). Long titles take the whole tab.
- `modules/home/shell.nix` (`programs.kitty.settings`) has no title settings.
- Kitty 0.51.1 (nixpkgs): `tab_title_max_length` caps the title length (`kitty/tab_bar.py`, `max_tab_title_length`). Renaming a tab: `set_tab_title`, default `ctrl+shift+alt+t` (`kitty/options/definition.py`).

## Task
- Cap every tab title at a fixed length, so all tabs stay the same small width.
- Renaming stays Kitty's default shortcut, so the user can name a tab by hand.
- In scope: `modules/home/shell.nix`, this ticket, `TODO.md`.
- Out of scope: tab colours and the tab bar look (`theme.nix`).

## Options
1. **A:** `tab_title_max_length = 12;` Pro: one line, the titles are cut with "…" at 12 characters. Con: Kitty does not pad short titles, so tab widths still vary a bit.
2. **B:** A custom `tab_title_template` with a fixed-width slice. Pro: exactly N characters, padded. Con: Kitty's template language has no padding for this in 0.51 without custom Python code; not worth it for now.

- **Decision:** A, 12 characters. If 12 is too short or too long, change the number.

## Progress
- 2027-01-01 [claude] Ticket created. Work started: `tab_title_max_length` in `modules/home/shell.nix`.
- 2027-01-01 [claude] `tab_title_max_length = 12` in `kitty.conf` (checked with `nix eval`). `just check` passes, `just boot` done; the next Kitty window uses it. Files: `modules/home/shell.nix`, `tasks/task_057_kitty-tab-title-length.md`, `TODO.md`
- 2027-01-02 [user] Works: titles are cut at 12 characters. Files: `tasks/task_057_kitty-tab-title-length.md`, `TODO.md`

## Open follow-ups
- [x] `just boot` (or `just switch` and a new Kitty window), check the tab titles are cut at 12 characters.
- [ ] Rename a tab with `ctrl+shift+alt+t`, check the new name shows and stays.
- [ ] Decide the length (12 now).
