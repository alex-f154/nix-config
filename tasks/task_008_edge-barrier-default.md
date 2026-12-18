# task_008: Edge barrier back to KWin default

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
`modules/home/plasma-layout.nix` sets `kwin.edgeBarrier = 0`, so the pointer crosses between monitors without any push (the "seamless" behaviour). The live `~/.config/kwinrc` has `[EdgeBarrier] EdgeBarrier=0`. KWin's default is 100.

## Task
Remove the seamless edge setting and go back to the KWin default (edge barrier 100). In scope: `modules/home/plasma-layout.nix`, the live `kwinrc` value. Out of scope: the software cursor (`KWIN_FORCE_SW_CURSOR` in `modules/nixos/plasma.nix`), which is a separate fix for refresh-rate stutter.

## Options
1. **A:** Delete the `kwin.edgeBarrier` line. Pro: nothing is managed any more. Con: plasma-manager does not remove the old `EdgeBarrier=0` from the live `kwinrc`, so the value would stay at 0.
2. **B:** Set `kwin.edgeBarrier = 100;` (the KWin default), so the switch writes the default into the live file. Pro: the live value is reset too. Con: the option stays in the repo.
- **Decision:** B. Setting 100 writes the KWin default into the live `kwinrc`, which option A would leave at 0.

## Progress
- 2026-12-17 [claude] Ticket opened. Files: `tasks/task_008_edge-barrier-default.md`
- 2026-12-17 [claude] `kwin.edgeBarrier` changed from `0` to `100` (KWin default), comment updated. `just check` passes. `just switch` could not run here (sudo needs a password in this shell), so the live `kwinrc` still has `EdgeBarrier=0` until the switch runs. Files: `modules/home/plasma-layout.nix`

## Open follow-ups
- [ ] Run `just switch` on nebula (needs sudo), then check that `~/.config/kwinrc` shows `EdgeBarrier=100` and the pointer stops at monitor edges again
- [ ] Open question: the software cursor (`KWIN_FORCE_SW_CURSOR` in `modules/nixos/plasma.nix`) is also part of the seamless setup. Leave it or revert it too?
