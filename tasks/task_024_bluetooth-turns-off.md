# task_024: Bluetooth turns off on nebula, tray icon missing

**Status:** in progress
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** none

## Current state
- `modules/nixos/bluetooth.nix` sets `hardware.bluetooth.powerOnBoot = true` and `AutoEnable=true` (`/etc/bluetooth/main.conf`). Both only act when `bluetoothd` starts.
- `bluetoothd` (PID 873) started at boot 2026-12-18 14:59 and was not restarted.
- Bluetooth was on at 18:19 (headset `B0:38:E2:54:99:69` connected, audio over it).
- Later the adapter was off. The user had to search for Bluetooth and enable it by hand (about 18:20-18:23). Cause unknown.
- `rfkill`: no soft or hard block. No airplane-mode or power-off entry in the journal since boot.
- `modules/home/plasma-layout.nix`: `org.kde.plasma.systemtray` has no settings, so the Bluetooth applet is not shown in the tray.
- No sleep on nebula (`modules/home/power.nix`: `autoSuspend.action = "nothing"`).

## Task
Find out what turns the Bluetooth adapter off while the system runs, then make it stay on. Also make the Bluetooth applet visible in the tray.
- In scope: the cause, `bluetooth.nix`, the tray entry in `plasma-layout.nix`.
- Out of scope: the TP-Link UB500 USB power rule (already in `bluetooth.nix`), the solar laptop.

## Options
1. **A:** Find the cause first (monitor log), then fix it at the source. Pro: real fix. Con: may take several on/off cycles.
2. **B:** Re-enable the adapter at login or on a timer as a workaround. Pro: quick. Con: hides the cause, and it can fight a manual "off".
- **Decision:** _open_ (A first; B only if the cause is outside the repo's control)

## Progress
- 2026-12-18 [claude] Ticket created. Checked the journal and rfkill (see Current state). Started a read-only monitor of BlueZ `Powered` changes with sender, logging to `/tmp/claude-1000/-home-lexo-projects-nixos-desktop/35796824-bbd6-4d46-a146-92cd20113970/scratchpad/bt-powered.log`. Files: none changed.
- 2026-12-18 [claude] Tray: `systemTray.items.shown = [ "org.kde.plasma.bluetooth" ]` in the panel of `plasma-layout.nix` (typed plasma-manager option, `shownItems` checked in the generated config). `just check` passes. Not applied yet: `just switch`, then re-login. Files: `modules/home/plasma-layout.nix`, `tasks/task_024_bluetooth-turns-off.md`.

## Open follow-ups
- [ ] Next time the adapter turns off: note the time, and read the monitor log to see who set `Powered` to false
- [ ] Decide on the cause (fix A or B)
- [x] Tray: make the Bluetooth applet always visible in `modules/home/plasma-layout.nix` (`just check` passes)
- [ ] After `just switch` and re-login: the Bluetooth icon sits in the bar
- [ ] After `just switch` and a re-login: test that Bluetooth stays on for a full session
