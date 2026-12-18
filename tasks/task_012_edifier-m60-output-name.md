# task_012: Rename the onboard audio output to Edifier M60

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- The speakers are now an Edifier M60 connected to the onboard 3.5 mm jack via AUX. The output node `alsa_output.pci-0000_08_00.4.analog-stereo` shows as "Z207" in PipeWire and Plasma.
- `hosts/nebula/default.nix:29-35` sets that name with a `node.description` rule. The "Z207" name is stale because the Z207 is gone.
- The USB-C connection of the M60 was not detected by the kernel (checked 2026-12-17, no USB audio device), so the work uses AUX.

## Task
Change the friendly name of the onboard 3.5 mm output on nebula from "Z207" to "Edifier M60" in `hosts/nebula/default.nix`. In scope: that one rule and its comment. Out of scope: the USB-C path of the M60 (not detected yet), the IEM rule, the NVIDIA rule.

## Options
1. **A:** Rename the value in the existing rule. Pro: one-line change, same match. Con: none for this host. The name is still set by a node match, so it only works on nebula.
2. **B:** Rename through a WirePlumber port rule instead. Pro: could name the port too. Con: more complex, not needed for the node name.

- **Decision:** A (the existing node match is correct, only the label is wrong).

## Progress
- 2026-12-17 [claude] Ticket created. Checked the live state: the node is `alsa_output.pci-0000_08_00.4.analog-stereo` with description "Z207".
- 2026-12-17 [claude] Renamed the node description from "Z207" to "Edifier M60" and updated the comment. Files: `hosts/nebula/default.nix`. `just check` passes. `just switch` not run yet.

## Open follow-ups
- [ ] `just check` passes
- [ ] `just switch` applied (needs sudo)
- [ ] After switch and WirePlumber restart or re-login, the output shows "Edifier M60" in the Plasma volume applet
