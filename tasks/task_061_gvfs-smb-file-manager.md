# task_061: gvfs for smb:// folders in file managers

**Status:** done
**Created:** 2027-01-01 | **Updated:** 2027-01-01 | **Owner:** user
**TODO item:** none

## Current state
- `modules/nixos/services.nix` has no `services.gvfs` option, so file managers cannot open `smb://` network folders through GVFS.

## Task
Enable `services.gvfs` on all hosts so file managers (Dolphin) can open `smb://` folders. In scope: the one option in `modules/nixos/services.nix`. Out of scope: SMB shares, credentials, mounts.

## Options
1. **A:** `services.gvfs.enable = true;` in `modules/nixos/services.nix` (system service, applies to every host). Pro: one line, matches the other system services. Con: adds the GVFS daemons to every host.
2. **B:** Put it in `hosts/nebula/default.nix` only. Pro: smallest scope. Con: the other hosts would miss it.
- **Decision:** A, chosen by the user's request.

## Progress
- 2027-01-01 [claude] Ticket opened. Files: `tasks/task_061_gvfs-smb-file-manager.md`
- 2027-01-01 [claude] `services.gvfs.enable = true` added to the system services. Files: `modules/nixos/services.nix`, `tasks/task_061_gvfs-smb-file-manager.md`, `TODO.md`. `just check` passes; `just switch` on nebula exit 0; `gvfs-daemon` user units installed.

## Open follow-ups
- [x] `just check` passes
- [x] `just switch` on nebula
- [x] Open an `smb://` folder in Dolphin and check it works (user: works, also in Luciole, 2027-01-02)
