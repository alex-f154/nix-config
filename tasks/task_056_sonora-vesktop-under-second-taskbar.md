# task_056: Sonora and Vesktop sit under the second taskbar

**Status:** done
**Created:** 2027-01-01 | **Updated:** 2027-01-02 | **Owner:** both
**TODO item:** none

## Current state
- The portrait monitor (DP-2, 1080x1920, left of the main) has a top panel since task_046 (`modules/home/plasma-layout.nix`, `screen = 1`, height 32).
- The fixed spots in `hosts/nebula/default.nix` were made before that panel: Sonora `y = 0, height = 960`, Vesktop `y = 960, height = 960`. The top 32 px of Sonora sit under the bar, and the two halves are not 50/50 under the bar.

## Task
- Sonora and Vesktop (Discord) each take half of the portrait monitor under the second taskbar: 1920 - 32 = 1888 px, so 944 px each.
- In scope: `hosts/nebula/default.nix` (`my.fixedWindows`), this ticket, `TODO.md`.
- Out of scope: the KZones portrait layouts (`modules/home/plasma-layout.nix`, layouts 5-7). They are in percent and may overlap the bar too. Checked later, see follow-ups.

## Options
1. **A:** Sonora `y = 32, height = 944`; Vesktop `y = 976, height = 944`. Pro: the exact space under the bar, no Plasma change. Con: the numbers are hard-coded; if the bar height changes they must change too.
2. **B:** Read the panel height from the Plasma config. Pro: no hard-coded number. Con: much more code for one value.

- **Decision:** A. The bar height is set in the same repo, so a comment next to the numbers says where 32 comes from.

## Progress
- 2027-01-01 [claude] Ticket created. Work started: fixed spots moved below the 32 px bar.
- 2027-01-01 [claude] Sonora `y 32, height 944`, Vesktop `y 976, height 944` (`my.fixedWindows`, checked with `nix eval`). `just check` passes, `just boot` done; the window rules apply at the next login. Files: `hosts/nebula/default.nix`, `tasks/task_056_sonora-vesktop-under-second-taskbar.md`, `TODO.md`
- 2027-01-02 [user] After the reboot: both windows sit perfectly under the bar. Files: `tasks/task_056_sonora-vesktop-under-second-taskbar.md`, `TODO.md`

## Open follow-ups
- [x] `just boot`, then after login check Sonora and Vesktop: top edge right under the bar, bottom edge on the bottom of the screen, 50/50.
- [ ] Check the KZones portrait layouts (5-7) on the portrait monitor. If a zone starts under the bar, use the same 32 px offset.
