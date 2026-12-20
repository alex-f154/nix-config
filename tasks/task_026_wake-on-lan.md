# task_026: Wake-on-LAN on nebula

**Status:** in progress
**Created:** 2026-12-20 | **Updated:** 2026-12-20 | **Owner:** both
**TODO item:** none

## Current state
- Wake-on-LAN works after a Windows shutdown, but not after a NixOS shutdown.
- NIC: onboard Realtek, `enp5s0`, driver `r8169`.
- `/sys/class/net/enp5s0/device/power/wakeup` is `disabled`; NetworkManager profile "Wired connection 1" has `wake-on-lan = default`.
- No WoL setting anywhere in the repo. The Linux driver keeps WoL off unless it is set; the Windows Realtek driver turns it on.

## Task
Turn on magic-packet WoL for `enp5s0` on nebula. Out of scope: BIOS settings (already fine, WoL works from Windows), solar and vm-nebula.

## Options
1. **A:** `networking.interfaces.enp5s0.wakeOnLan.enable` (udev .link file) plus NetworkManager global default `ethernet.wake-on-lan = magic`. Pro: declarative, survives reboots, NM and udev agree. Con: tied to the interface name.
2. **B:** systemd oneshot running `ethtool -s enp5s0 wol g`. Pro: simple. Con: extra service, NM can still override it.
- **Decision:** A, declarative and no extra service.

## Progress
- 2026-12-20 [claude] Found WoL off on `enp5s0`; added the NixOS WoL option and the NM default. Files: `hosts/nebula/default.nix`, `tasks/task_026_wake-on-lan.md`, `TODO.md`
- 2026-12-20 [claude] `git add -N modules/home/umbriel.nix` so flakes see it; `just check` passes. Files: none
- 2026-12-20 [user] `just switch` + reboot; `ethtool enp5s0` shows `Wake-on: g`. Files: none

## Open follow-ups
- [x] `just switch`, then check `sudo ethtool enp5s0 | grep Wake-on` shows `g`
- [ ] Shut down from NixOS and test a wake from another device
