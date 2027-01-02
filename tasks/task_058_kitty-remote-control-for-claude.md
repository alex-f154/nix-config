# task_058: Claude can open Kitty tabs and splits (remote control)

**Status:** done
**Created:** 2027-01-01 | **Updated:** 2027-01-02 | **Owner:** both
**TODO item:** none

## Current state
- Kitty has splits (`enabled_layouts = "splits:..."`, keys `alt+shift+minus` / `alt+shift+numbersign`) and tabs (`ctrl+t`), in `modules/home/shell.nix`.
- Remote control is off: Kitty's default `allow_remote_control no`. So Claude cannot open, list or focus tabs and splits.

## Task
- Let Claude (and the user's scripts) open tabs and splits in the same kitty window through the `kitten @` command, for example `kitten @ launch --type=tab` or `--location=vsplit`, so every session can be watched.
- Only this user's local processes can use it (a Unix socket, no network).
- In scope: `modules/home/shell.nix`, this ticket, `TODO.md`.
- Out of scope: a helper script or a CLAUDE.md note about how to use it (can follow after a test).

## Options
1. **A:** `allow_remote_control = "socket-only";` and `listen_on = "unix:/tmp/kitty-{kitty_pid}";` in `shell.nix`. Pro: kitty sets `KITTY_LISTEN_ON` in every window, so `kitten @` works from any shell or from Claude's shell. Con: any program running as this user can control kitty (it can already do everything else as this user).
2. **B:** `allow_remote_control = "yes"` without a socket. Pro: simpler. Con: only works from inside a kitty window; no socket for outside tools.

- **Decision:** A. Socket only, no network. Source: Kitty remote-control docs (sw.kovidgoyal.net/kitty/remote-control/).

## Progress
- 2027-01-01 [claude] Ticket created. Work started: remote control with a socket in `modules/home/shell.nix`.
- 2027-01-01 [claude] `allow_remote_control socket-only` and `listen_on unix:/tmp/kitty-{kitty_pid}` in `kitty.conf` (checked with `nix eval`). `just check` passes, `just boot` done; needs a new Kitty window to be active. Files: `modules/home/shell.nix`, `tasks/task_058_kitty-remote-control-for-claude.md`, `TODO.md`
- 2027-01-02 [user] Works in a new Kitty window (`kitten @ ls`). Files: `tasks/task_058_kitty-remote-control-for-claude.md`, `TODO.md`

## Open follow-ups
- [x] `just boot`, open a new Kitty window, run `echo $KITTY_LISTEN_ON` and `kitten @ ls`: it lists the windows.
- [ ] `kitten @ launch --type=tab --cwd=current` opens a tab; `kitten @ launch --location=vsplit` opens a split.
- [ ] Decide whether Claude should use it by default (a note in CLAUDE.md), after the test.
