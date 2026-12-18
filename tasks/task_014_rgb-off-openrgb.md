# task_014: Turn off the mainboard and RAM RGB with OpenRGB

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- OpenRGB 1.1 is already installed on nebula: `modules/nixos/services.nix:57` enables `services.hardware.openrgb` (inside `my.desktopServices`). The NixOS module starts `openrgb --server` at boot (`openrgb.service`, port 6742).
- `openrgb --list-detailed` finds 5 devices:
  - 0 to 3: Corsair Vengeance RGB Pro DDR4 (DRAM, I2C `/dev/i2c-0`). Modes have no "Off", so black is set with `Direct`.
  - 4: ASRock B550M Pro4 (Polychrome USB, `/dev/hidraw3`). Has an `Off` mode. Zones: RGB LED 1 and 2 header, Addressable Header 1 and 2.
- Nothing in the repo sets a color yet. After a reboot the hardware returns to its default effect.

## Task
Make all RGB on nebula black (off), now and after every boot.
- In scope: the live state now (OpenRGB CLI), and a boot-time service in `modules/nixos/services.nix` that sets the same state.
- Out of scope: the Stream Deck and other USB devices, the BIOS RGB setting, the `solar` laptop (no OpenRGB there).

## Options
1. **A:** Boot-time oneshot service that runs the OpenRGB CLI after `openrgb.service`. Pro: plain Nix, no state file, easy to undo by removing the unit. Con: a second OpenRGB process has to detect the hardware again.
2. **B:** Save a profile with `openrgb -sp off` and load it via the module's `startupProfile` option. Pro: uses the built-in mechanism. Con: the profile is a state file in `/var/lib/OpenRGB`, not in the repo, so it is not declarative.
3. **C:** Only the live state, no persistence. Pro: nothing to change in the repo. Con: RGB comes back after every reboot.

- **Decision:** A. It is the only option that survives a reboot without a state file. Tested the exact command by hand first. It is the same command the unit runs, so the live result and the boot result match.

## Progress
- 2026-12-17 [claude] Ticket created. Checked the live state: OpenRGB server running, 5 devices detected (4 DRAM, 1 ASRock board).
- 2026-12-17 [claude] Live: ran `openrgb --noautoconnect` with Direct/black on devices 0-3 and `Off` on device 4. Exit 0. The CLI cannot read LED colors back, so the result was not checked by reading values; check it visually.
- 2026-12-17 [claude] Added `systemd.services.openrgb-off` (oneshot after `openrgb.service`, same command as the live test). Files: `modules/nixos/services.nix`. `just check` passes. The generated ExecStart matches the tested command.

## Open follow-ups
- [ ] `just switch` applied (needs sudo)
- [ ] After `just switch`: `systemctl status openrgb-off` is active, and the RGB stays off
- [ ] After a reboot: RGB is still off (visual check of the RAM and the board)
- [ ] Open: the Stream Deck and other USB RGB devices are not covered
