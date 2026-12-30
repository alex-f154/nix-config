# task_048: Pin Claude Code to the newest release (Opus 5.6 support)

**Status:** done
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- `modules/home/apps.nix` takes `claude-code` from `nixpkgs-unstable` (task_047). Unstable still has 2.1.347 after `nix flake update nixpkgs-unstable`; the newest release is 2.1.356.
- 2.1.347 does not know the model `claude-opus-5-6`: it runs with `--model claude-opus-5-6` but prints `[claude-code:unrecognized_model]`.
- `claude update` does not work on NixOS: it downloads a generic binary to `~/.local/share/claude/versions/` that cannot start, and the `claude` on `PATH` stays the Nix one.

## Task
- Get Claude Code 2.1.356 for `claude` and `claude-work`, so Opus 5.6 is known to the client.
- In scope: the `claude-code` package only.
- Out of scope: other flake inputs, the `claude-work` alias, login data.

## Options
1. **A:** Wait for nixpkgs-unstable. Pro: no extra file. Con: lags behind by days.
2. **B:** Override the package's `manifest` argument with the official release manifest (version and checksums) stored in the repo. Pro: any release, no hand-computed hashes, the nixpkgs build recipe stays. Con: one file to refresh by hand.
- **Decision:** B. The nixpkgs package takes `manifest` as an argument, so the override is one line.

## Progress
- 2026-12-22 [claude] Ticket opened. `nix flake update nixpkgs-unstable` changed nothing for claude-code (still 2.1.347). Files: `flake.lock`
- 2026-12-22 [claude] Stored the release manifest of 2.1.356 and overrode `manifest`. `just check` passes, `just build` passes; the only closure difference to the running system is claude-code 2.1.347 -> 2.1.356. The built binary accepts `--model claude-opus-5-6` without the warning. Files: `pkgs/claude-code-manifest.json` (new, added to git with `git add -N` so the flake sees it), `modules/home/apps.nix`
- 2026-12-22 [claude] Applied with `just switch` on nebula (exit 0); `claude --version` shows 2.1.356. Files: none

## Open follow-ups
- [x] `just switch`, then `claude --version` in a new shell (2.1.356)
- [ ] To update later: run the `curl` line from the comment in `modules/home/apps.nix`, then `just switch`
