# task_060: Bigger SSD for NixOS, same system (plan only)

**Status:** blocked (waiting for the user: new SSD model and size, and how it is connected; see Options)
**Created:** 2027-01-01 | **Updated:** 2027-01-01 | **Owner:** user
**TODO item:** none

## Current state
- NixOS root (`/`, ext4) is on `nvme1n1`: SAMSUNG MZVLW256HEHP-000L7, NVMe M.2, 238.5 GiB disk. Partitions: `nvme1n1p1` vfat `/boot` (1 GiB), `nvme1n1p2` ext4 `nixos` `/` (237.5 GiB). `lsblk` on 2027-01-01.
- `/` is 233 GB, 208 GB used, 14 GB free (94 %).
- Windows is on `nvme0n1`: WD_BLACK SN770 2TB (NVMe M.2). Its partitions are not touched by this plan.
- `/mnt/data` is the 2 TB Seagate HDD (`sda`, SATA), not involved.
- Both M.2 slots are in use (the two NVMe drives). The only free connection is a SATA port (used by the HDD) or a USB enclosure.
- No disk was changed. This ticket is the plan.

## Task
- Move NixOS to a bigger SSD, so the system is identical: same partitions, same files, same boot entries. Nothing is lost.
- In scope: a written plan and the questions below. The actual clone needs the user's go-ahead (CLAUDE.md: never touch disks without asking).
- Out of scope: the Windows SSD, the HDD, any partition change on the current SSD until the user says so.

## Options
1. **A: Block clone with `dd` from a live USB** (cleanest, identical). Boot the NixOS installer USB, `dd` the whole Samsung onto the new SSD (same or larger), then grow the ext4 partition to fill the new disk (`parted`, `resize2fs`). Pro: bit-identical, boot entries and UUIDs stay the same. Con: the clone can only be taken while NixOS is off; the new disk is connected via USB or the SATA port.
2. **B: File copy with `rsync`** (`rsync -aAXH --numeric-ids /` onto a new ext4, then reinstall the boot loader). Pro: can be done while running, can resize freely. Con: more steps, the EFI partition and boot loader must be set up again, easier to get wrong.
3. **C: Swap and reinstall from this repo.** The config is in git (`nix-config`), so a fresh install and `just sync` rebuilds the system. Pro: clean. Con: the home data (`/home/lexo`) and the Nebula app data still need a copy; not "nothing lost" by itself.

- **Decision:** _open_ (user). Recommendation: A, with the new SSD in a USB enclosure, then a test boot. Keep the old Samsung until the new one has booted and the files are checked.

## Questions for the user
1. Which new SSD (model and size)? The size must be at least 256 GB. A 1 TB NVMe is the usual choice.
2. How is it connected: a free SATA port, or a USB enclosure for the clone? (The two M.2 slots are both in use.)
3. Is it OK to boot from a USB stick for the clone, and to keep the old Samsung as a fallback until the new disk boots?
4. What should go away first? `/` is 94 % full: check `du -xh / --max-depth=2 | sort -h | tail` and the Nix store (`nix-collect-garbage -d` deletes old generations, the user decides).

## Progress
- 2027-01-01 [claude] Ticket created. Disk facts from `lsblk` and `df`. No disk was changed. Plan written, waiting for the user's answers. Files: `tasks/task_060_ssd-upgrade-plan.md`, `TODO.md`

## Open follow-ups
- [ ] User answers the four questions above.
- [ ] After the answers: a step-by-step plan with exact commands, confirmed by the user, then the clone.
- [ ] Which M.2 the Samsung sits in and the SSD's form factor (2280 or other): check on the physical board before buying.
