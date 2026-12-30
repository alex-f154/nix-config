# task_047: Update Claude Code (claude and claude-work)

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- `modules/home/apps.nix` installs `claude-code` from the stable nixpkgs (`nixos-26.11`, pinned in `flake.lock`). That release has Claude Code 2.1.331, the same as the installed `claude`.
- `claude-work` is only a shell alias (`modules/home/apps.nix`): `CLAUDE_CONFIG_DIR=$HOME/.claude-work claude`. It uses the same binary, so updating the binary updates both.
- The latest release on npm is 2.1.356. `nixos-unstable` has 2.1.347.

## Task
- Get a newer Claude Code for `claude` and `claude-work`.
- In scope: take `claude-code` from nixpkgs-unstable only, so the rest of the system stays on the stable release.
- Out of scope: updating all flake inputs, changing the `claude-work` alias, changing login data in `~/.claude-work`.

## Options
1. **A:** Update the whole `nixpkgs` input to `nixos-unstable`. Pro: simplest. Con: moves the whole system to unstable.
2. **B:** Add a `nixpkgs-unstable` input and take only `claude-code` from it. Pro: one package changes, stable stays stable. Con: one more input to evaluate and download.
3. **C:** Override `claude-code` with the npm version 2.1.356 (new version and hashes). Pro: newest version. Con: hashes need computing, fragile on every update.
- **Decision:** B. It gives a newer version without touching the rest of the system. Unstable has 2.1.347, not yet the npm 2.1.356; a later `nix flake lock --update-input nixpkgs-unstable` picks up the newest.

## Progress
- 2026-12-22 [claude] Ticket opened. Installed 2.1.331, stable nixpkgs 2.1.331, unstable 2.1.347, npm 2.1.356. Files: `tasks/task_047_claude-code-update.md`
- 2026-12-22 [claude] Added input `nixpkgs-unstable` and took `claude-code` from it. First build failed on the unfree check; fixed with `allowUnfreePredicate` for `claude-code` only. Files: `flake.nix`, `flake.lock` (only the new input added), `modules/home/apps.nix`
- 2026-12-22 [claude] `just check` passes, `just build` passes; the built closure has claude-code 2.1.347. Not switched: the working tree also has the untested capture-card and taskbar changes. Follow-up: `just switch`, then `claude --version`.

## Open follow-ups
- [ ] `just switch`, then `claude --version` and `claude-work` in a new shell (`claude-work` needs no new login, it reads `~/.claude-work`)
- [ ] npm has 2.1.356; nixpkgs-unstable has 2.1.347. Run `nix flake lock --update-input nixpkgs-unstable` later to get the newest.
