# CLAUDE.md

NixOS desktop config for all of Lexo's machines (Flake + Home Manager + plasma-manager).
Goal: KDE Plasma that looks "riced" but works like Windows 11.

## Rules

- Everything in this repo is English: code, comments, docs, commit messages.
- Comment every option briefly.
- Look vs. behaviour: colors, icons, wallpaper, fonts go in `modules/home/theme.nix`;
  panel, widgets and shortcuts go in `plasma-layout.nix` / `shortcuts.nix`. Ricing must not change the Windows-like workflow.
- Programs: user apps in `modules/home/apps.nix`, Flatpak-only apps in `modules/home/flatpak.nix`, system services in `modules/nixos/`.
- Per-host switches: `my.nvidia.enable`, `my.gaming.enable`, `my.desktopServices.enable`.
- No secrets in the repo; use sops-nix (`secrets/`, `.sops.yaml`).
- Never touch disks, partitions, bootloader or the Windows SSD without asking.
- Progress tracking: `TODO.md` is the source of truth. Tick `[x]` an item only after it is done and `just check` passes.
  Log every finished change under "Progress log" in `TODO.md` (date, what changed, which files, open follow-ups).
  Reference material from creators goes in `otw.md`.

## Task tickets

Each piece of work gets one ticket file in `tasks/`, like a project ticket in Asana.

- **File name:** `tasks/task_NNN_short-name.md`. `NNN` is zero-padded and one higher than the highest existing number (`task_001`, `task_002`, ...). `short-name` is lowercase kebab-case.
- **Layout:** keep the section order of the template below. Status stays at the top.
- **Status:** `open`, `in progress`, `blocked` (name the blocker) or `done`. Set `done` only after `just check` passes.
- **Creating a ticket:** create it when the work starts, not in advance, with status `in progress` and a first Progress entry before changing code. The number follows the order in which work is started, not the position in `TODO.md`.
- **Progress entries:** one line each, starting with the date and the author in brackets, `[user]` or `[claude]`. Name the files that changed.
- **Never delete or renumber tickets.** Close them as `done`.
- **Link to TODO:** a ticket names its `TODO.md` item in its header, or `none` if there is none. When a TODO item gets a ticket, the item gets a link to the ticket. TODO items without a ticket stay as they are. The Progress log in `TODO.md` still gets one line per finished change.

Template (copy it into a new ticket file):

```markdown
# task_NNN: <Title>

**Status:** open
**Created:** YYYY-MM-DD | **Updated:** YYYY-MM-DD | **Owner:** user | claude | both
**TODO item:** <stage and item from TODO.md, or none>

## Current state
What exists today and what is wrong or missing. Facts only, with file paths.

## Task
What we want to achieve. Say what is in and out of scope.

## Options
1. **A:** what it means. Pro: ... Con: ...
2. **B:** ...
- **Decision:** _open_ (write the chosen option and why)

## Progress
- YYYY-MM-DD [claude] what was done. Files: `path/to/file.nix`

## Open follow-ups
- [ ] ...
```

## Commands

- `just check` – evaluate all hosts
- `just switch` – apply on this machine
- `just sync` – git pull + switch (run before starting work on a machine)
- `just update` – update flake inputs

Hosts: `nebula` (main PC, RTX 4070), `vm-nebula` (Hyper-V test VM), `solar` (ThinkPad E15 Gen 3 AMD, dual boot).
