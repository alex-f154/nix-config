# task_053: Prism link as a service on nebula

**Status:** done
**Created:** 2026-12-30 | **Updated:** 2026-12-30 | **Owner:** claude
**TODO item:** none

## Current state
- Prism (`~/projects/prism`, runs on zenith) shows this PC's Claude sessions only while `prism link` runs in a terminal. Closing the terminal stops it.

## Task
- Run the link in the background on nebula, for both Claude accounts (`~/.claude` = Main, `~/.claude-work` = Work).
- Out of scope: the other hosts, the Prism server (homelab repo), the token itself.

## Options
1. **A:** NixOS module `services.prism-link` from the Prism repo as a flake input. Pro: starts at login, restarts by itself. Con: the input is a local path, so updating it needs the Prism repo on that PC.
2. **B:** Own systemd unit that calls `nix run ~/projects/prism`. Pro: no input. Con: not pinned, builds at start.
- **Decision:** A, imported in `hosts/nebula` only, so solar and vm-nebula do not need the Prism repo to build.

## Progress
- 2026-12-30 [claude] Added input `prism` (pinned to `2484d5e`, uses our nixpkgs) and `services.prism-link` with both accounts. Files: `flake.nix`, `flake.lock` (only Prism added), `hosts/nebula/default.nix`
- 2026-12-30 [claude] Found by testing with the unit's environment: started while logged in, the service did not find `claude`, because Plasma passes on `__ETC_PROFILE_DONE` and `__NIXOS_SET_ENVIRONMENT_DONE`. Fixed with `UnsetEnvironment`. File: `hosts/nebula/default.nix`
- 2026-12-30 [claude] `just check` passes, the nebula build passes. Compared with the running system, the first build only added the Prism service and its packages. solar evaluates without the Prism repo. Not switched.
- 2026-12-30 [claude] The `UnsetEnvironment` fix moved into the Prism module (Prism `5111012`, with a VM test) and was removed here. `just check` and the nebula build pass. Files: `flake.lock` (only Prism), `hosts/nebula/default.nix`

## Open follow-ups
- [ ] Stop the link in the terminal (Ctrl+C), `just switch`, then `systemctl --user status prism-link`
- [ ] `just check` and `just update` need `~/projects/prism`, so they fail on a PC without it (solar). `just switch` works there.
- [x] Move the `UnsetEnvironment` fix into the module in the Prism repo, then remove it here
