# task_059: RustDesk as remote viewer (nebula over Tailscale)

**Status:** in progress
**Created:** 2027-01-01 | **Updated:** 2027-01-02 | **Owner:** both
**TODO item:** none

## Current state
- No remote viewer is installed for use from outside the home network. Tailscale is on every host, and trusted on the firewall (`modules/nixos/services.nix`).
- KRDP (KDE RDP server, `krdpserver`) is in the repo but OFF: no TLS certificate yet (task_007). Port 3389 is only reachable on `tailscale0`.
- `uinput` is enabled on nebula (`hardware.uinput.enable`), needed for RustDesk's input on Wayland.
- nixpkgs has `rustdesk-flutter` 1.5.0 (binary `rustdesk`). The old `rustdesk` package is marked deprecated in the NixOS wiki.
- Wayland: RustDesk captures the screen through the desktop portal (PipeWire). Unattended access on Wayland is still being developed upstream (RustDesk guide), and the login screen cannot be captured. Nebula autologs in, so a user session always exists.

## Task
- Install RustDesk on all hosts (viewer and host), so the user can connect to nebula from anywhere on the tailnet.
- Start RustDesk at login on nebula, so it is ready for unattended access.
- Connect by the Tailscale IP (direct IP access): no relay or own server needed.
- In scope: `modules/home/apps.nix` (package), `modules/home/autostart.nix` (login start, off by default), `hosts/nebula/default.nix` (turn it on), this ticket, `TODO.md`.
- Out of scope: a self-hosted RustDesk server (hbbs/hbbr) on zenith; the permanent password (set by hand in RustDesk, not in the repo); a change to the Wayland session.

## Options
1. **A:** RustDesk over Tailscale, direct IP, autostart on nebula. Pro: no server, no secret in the repo, works with the tailnet already set up. Con: the host needs a click to allow the screen share after a login (portal permission, not tested); no login-screen access.
2. **B:** Self-hosted relay and ID server on zenith. Pro: works without Tailscale, the ID stays fixed. Con: another server to run and keep up.
3. **C:** Finish KRDP (RDP, the Windows Remote Desktop app). Pro: already in the repo. Con: needs a TLS certificate first (task_007), and it is not a TeamViewer-style viewer.

- **Decision:** A now. B and C are listed for later. The permanent password and the "direct IP access" switch are set by hand in RustDesk (Settings > Security and Network), because they are secrets or per-device choices.

## Progress
- 2027-01-01 [claude] Ticket created. Work started: package and login start.
- 2027-01-01 [claude] `rustdesk-flutter` 1.5.0 in `apps.nix` (all hosts). Login start `my.autostart.rustdesk` (off by default) and `hosts/nebula` turns it on. `just check` passes, `just boot` done. Files: `modules/home/apps.nix`, `modules/home/autostart.nix`, `hosts/nebula/default.nix`, `tasks/task_059_rustdesk-remote-viewer.md`, `TODO.md`
- 2027-01-02 [claude] RustDesk runs on nebula after the reboot; direct IP access is still off. Correction: in 1.5.0 the switch "Enable direct IP access" is under Settings > Security, not Network. Files: `tasks/task_059_rustdesk-remote-viewer.md`

## Open follow-ups
- [ ] `just boot`, reboot. In RustDesk on nebula: set a permanent password (Settings > Security), turn on direct IP access (Settings > Security).
- [ ] From another device on the tailnet: connect to nebula's Tailscale IP with the permanent password. Check mouse, keyboard and picture.
- [ ] Check after a login that the screen share is allowed without a new prompt each time.
