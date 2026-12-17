# task_007: Duplicate autostart and KRDP restart loop after re-login

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- `modules/nixos/home-manager.nix` sets `backupFileExtension = "hm-backup"`. When home-manager takes over a file that an app or Plasma wrote itself, it renames the old file to `<name>.hm-backup` in the same folder.
- `~/.config/autostart/` contains `vesktop.desktop.hm-backup` (Dec 16) and `bitwarden.desktop.hm-backup` (Dec 15). systemd starts these as extra units next to the real `vesktop.desktop` and `bitwarden.desktop`, so Vesktop and Bitwarden start twice at every login.
  - The journal shows the duplicate Vesktop (`app-vesktop.desktop.hm\x2dbackup@autostart.service`) dumping core with SIGILL right after login, and the duplicate Bitwarden runs as a second process (PIDs 2512 and 2513).
- `modules/nixos/services.nix`: the `app-org.kde.krdpserver` user unit has `Restart = "on-failure"` and `RestartSec = 5` but no start limit. The server exits at once with "A valid TLS certificate ("") and key ("") is required", so the unit restarts every 5 seconds. The restart counter was at 137 at 17:03 and the journal logged 3668 restart jobs in this session.
  - No certificate or key is configured: `~/.local/share/krdpserver/` does not exist and `~/.config/krdpserverrc` has no `Certificate` / `CertificateKey` entries.
- Login at 17:03 (log out and back in): `krdpserver`, `plasma-fallback-session-restore`, `kdeconnectd`, `trayscale` and a Vesktop process started while the Wayland session was being replaced and aborted with "could not connect to display" (Qt `init_platform`). These were start-up races during the session switch, not separate faults.

## Task
- Remove the stale `*.hm-backup` files from `~/.config/autostart/` so each app starts once.
- Stop the KRDP restart loop with a start limit, so the unit gives up after a few failures instead of retrying forever.
- In scope: `modules/nixos/services.nix`, the live autostart folder, `TODO.md` progress log.
- Out of scope: creating the TLS certificate and key for KRDP (needs a decision on where the key lives, see Open follow-ups), changing the `backupFileExtension` setting, the session-switch crashes.

## Options
1. **A:** Remove the stale backups once and add a start limit to the KRDP unit. Pro: fixes the duplicates and the log spam, small change. Con: the backups can come back if an app rewrites its own autostart file again (HM then backs it up again).
2. **B:** Also turn off `backupFileExtension` for the autostart folder. Pro: no more backups there. Con: HM has no per-folder setting, so this would turn off backups for every file.
3. **C:** Disable KRDP entirely until a certificate exists. Pro: no failing unit. Con: RDP for work stays off.
- **Decision:** A. Option B is not possible without changing backups everywhere; option C is a choice for the user, the start limit gives the same quiet result without turning RDP off.

## Progress
- 2026-12-17 [claude] Ticket created after reading the coredumps and the journal of the 17:03 re-login. Next: move the stale backups out of `~/.config/autostart/`, add the start limit to `modules/nixos/services.nix`, then `just check`.
- 2026-12-17 [claude] Added `unitConfig` start limit (`StartLimitIntervalSec = 120`, `StartLimitBurst = 3`) to `app-org.kde.krdpserver`. Files: `modules/nixos/services.nix`. `just check` passes, `just switch` applied. krdpserver now ends in `failed (start-limit-hit)` instead of restarting every 5 seconds.
- 2026-12-17 [claude] KRDP switched off (user decision (c)): `wantedBy = [ ]` and `Autostart = false` in krdpserverrc; the package and the System Settings page stay. Files: `modules/nixos/services.nix`. `just check` passes, `just switch` applied, unit is inactive.
- 2026-12-17 [claude] Moved `vesktop.desktop.hm-backup` and `bitwarden.desktop.hm-backup` out of `~/.config/autostart/` (copies kept in the scratchpad folder, not in the repo). Files: none in the repo, live `~/.config/autostart/` only.

## Open follow-ups
- [x] `modules/nixos/services.nix`: start limit on `app-org.kde.krdpserver` (`StartLimitIntervalSec`, `StartLimitBurst`)
- [x] Stale `~/.config/autostart/*.hm-backup` removed (moved out of the folder)
- [x] `just check` passes, `just switch` applied
- [x] KRDP needs a TLS certificate and key. Decision by user: (c) keep RDP off for now.
- [ ] Later, when RDP is wanted: pick a cert source (a: self-signed pair under `~/.local/share/krdpserver/`, outside the repo; b: sops-nix secret) and then re-enable the unit and `Autostart`.
- [ ] After re-login: check that Vesktop and Bitwarden each run once, and that krdpserver stops after the start limit
