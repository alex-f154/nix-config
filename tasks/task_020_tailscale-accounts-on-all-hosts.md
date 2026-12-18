# task_020: Tailscale logins (two accounts) on all hosts

**Status:** open
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** both
**TODO item:** none

## Current state
- Trayscale is installed as a user app in `modules/home/apps.nix` (line 43) and autostarts via `modules/home/autostart.nix`.
- Tailscale daemon is enabled in `modules/nixos/services.nix` (line 8). There is no `services.tailscale.authKeyFile`, so logins are manual.
- On `nebula` two accounts are added in Tailscale. Only one is active at a time (`tailscale switch`). The account list lives in `/var/lib/tailscale`, which survives reboots and rebuilds but not a reinstall.
- Other hosts (`solar`, `vm-nebula`) have no Tailscale login yet, or it is not confirmed.
- sops-nix is wired in `flake.nix` (line 39), but `.sops.yaml` still has placeholder age keys and `secrets/` only contains `.gitkeep`. No secret can be decrypted yet.

## Task
Make the Tailscale logins (both accounts) available on every host.
- In scope: how logins are set up per host; an optional declarative auth key via sops-nix; documenting the manual steps.
- Out of scope: copying node state between machines (contains node keys, must not go in the repo); creating the age keys (needs the user's own key material).

## Options
1. **A: Manual login per host.** Log in once per host with both accounts (Trayscale or `tailscale login`). Pro: no secrets, works now. Con: must be repeated after a reinstall; not declarative.
2. **B: sops-nix auth key.** Create a reusable auth key in the Tailscale admin console, store it in `secrets/` encrypted with sops, set `services.tailscale.authKeyFile`. Pro: automatic first login on fresh installs. Con: needs real age keys in `.sops.yaml`; keys expire (max 90 days); covers only the account the key belongs to, the second account stays manual.
3. **C: Both.** Manual for the second account, sops auth key for the primary account.

- **Decision:** _open_ (pick A now and revisit B once `.sops.yaml` has real keys)

## Progress
- 2026-12-18 [claude] Ticket created as an open reminder, no code changed. Files: `tasks/task_020_tailscale-accounts-on-all-hosts.md`

## Open follow-ups
- [ ] Log in with both accounts on `nebula`, `solar` and `vm-nebula`
- [ ] Replace the placeholder age keys in `.sops.yaml` (needs the user's keys)
- [ ] Decide between option A, B or C and write the chosen option into Decision
