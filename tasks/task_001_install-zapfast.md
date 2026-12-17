# task_001: Install zapfast

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- `zapfast` (nixpkgs 0.21.3, "Fast native WhatsApp client") is not installed on any host.
- `modules/home/apps.nix` has no WhatsApp client.

## Task
Install `zapfast` for the user on this machine via Home Manager.
- In scope: add the package to `modules/home/apps.nix`, check with `just check`, apply with `just switch`.
- Out of scope: Flatpak, autostart, any config for the WhatsApp account.

## Options
1. **A:** `home.packages` in `modules/home/apps.nix`. Pro: same as all other user apps, one line. Con: none noticeable.
2. **B:** `modules/home/flatpak.nix`. Pro: none for this case (nixpkgs has it). Con: not on Flathub in this setup, and the repo rule says Flatpak only for Flatpak-only apps.
- **Decision:** A. zapfast is in nixpkgs, so it belongs in `apps.nix` (repo rule: user apps go there).

## Progress
- 2026-12-17 [claude] Ticket created, zapfast found in nixpkgs (`legacyPackages.x86_64-linux.zapfast`, 0.21.3). Next: add to `modules/home/apps.nix`.
- 2026-12-17 [claude] Added `zapfast` to `home.packages` in `modules/home/apps.nix`. `just check` passed, `just switch` applied, `zapfast --version` prints 0.21.3 from `/etc/profiles/per-user/lexo/bin/zapfast`. Files: `modules/home/apps.nix`, `tasks/task_001_install-zapfast.md`, `TODO.md`

## Open follow-ups
- [x] Add `zapfast` to `modules/home/apps.nix`
- [x] `just check` passes
- [x] `just switch` applied and `zapfast` starts
- [ ] First start: log in to WhatsApp via the app (not done by Claude, needs your phone)
