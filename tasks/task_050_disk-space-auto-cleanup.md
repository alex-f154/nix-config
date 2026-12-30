# task_050: Disk space auto-cleanup

**Status:** done
**Created:** 2026-12-25 | **Updated:** 2026-12-25 | **Owner:** claude
**TODO item:** none

## Current state
- Root disk `/` (nvme0n1p2, 233 GB) was 100 % full (0 bytes free) on 2026-12-25 and is at 86 % (32 GB free) after manual cleanup.
- `/nix/store` is 31 GB with 20 system generations. `modules/nixos/core.nix` sets no `nix.gc`, so old generations are never removed automatically.
- `/var/lib/systemd/coredump` holds about 2.1 GB of crash dumps. No size limit is set for them.
- `/var/log/journal` holds about 400 MB. No size limit is set.
- `/tmp/claude-1000` (Claude Code scratch space) held about 6.6 GB on the same disk.

## Task
Stop the root disk from filling up again without manual cleanup.
- In scope: automatic Nix garbage collection, size caps for the journal and for coredumps, all in `modules/nixos/core.nix`.
- Out of scope: deleting files by hand (done by the user), the Windows SSD, partitions, bootloader, and `/mnt/data`.

## Options
1. **A:** Automatic Nix GC (weekly, delete generations older than 14 days) plus size caps for journal (500 MB) and coredumps (500 MB) in `core.nix`. Pro: fixes the three growing sources with no runtime cost. Con: generations older than 14 days cannot be rolled back to.
2. **B:** Only a manual reminder or a script. Pro: nothing changes automatically. Con: it can fill up again unnoticed.
- **Decision:** A. The user asked for prevention, and the 14-day window still keeps recent rollbacks. Option B is not needed.

## Progress
- 2026-12-25 [claude] Ticket created. Disk inspected: `/nix/store` 31 GB, `/var/lib/systemd/coredump` 2.1 GB, journal 400 MB, `/tmp/claude-1000` 6.6 GB.

- 2026-12-25 [claude] Added `nix.gc` (weekly, `--delete-older-than 14d`), `services.journald.settings.Journal.SystemMaxUse = "500M"` and `systemd.coredump.settings.Coredump.MaxUse = "500M"`. First try used the old `extraConfig` options, which this NixOS version rejects; switched to `settings`. Files: `modules/nixos/core.nix`. `just check` passes.

## Open follow-ups
- [x] `modules/nixos/core.nix`: add `nix.gc` and journal and coredump size caps
- [x] `just check` passes
- [ ] user: `just switch` (needs sudo password), then `sudo rm -rf /var/lib/systemd/coredump/*` once (about 2.1 GB, crash dumps only)
