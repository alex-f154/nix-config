# CLAUDE.md

NixOS desktop config for all of Lexo's machines (Flake + Home Manager + plasma-manager).
Goal: KDE Plasma that looks "riced" but works like Windows 11.

## Rules

- Everything in this repo is English: code, comments, docs, commit messages.
- Comment every option briefly.
- Look vs. behaviour: colors, icons, wallpaper, fonts go in `modules/home/theme.nix`;
  panel, widgets and shortcuts go in `plasma-layout.nix` / `shortcuts.nix`. Ricing must not change the Windows-like workflow.
- Programs: user apps in `modules/home/apps.nix`, Flatpak-only apps in `modules/home/flatpak.nix`, system services in `modules/nixos/`.
- Per-host switches: `my.nvidia.enable`, `my.gaming.enable`, `my.desktopServices.enable`.
- No secrets in the repo; use sops-nix (`secrets/`, `.sops.yaml`).
- Never touch disks, partitions, bootloader or the Windows SSD without asking.

## Commands

- `just check` – evaluate all hosts
- `just switch` – apply on this machine
- `just sync` – git pull + switch (run before starting work on a machine)
- `just update` – update flake inputs

Hosts: `nebula` (main PC, RTX 4070), `vm-nebula` (Hyper-V test VM), `solar` (ThinkPad E15 Gen 3 AMD, dual boot).
