# nix-config

My NixOS setup for two machines. The desktop is KDE Plasma 6, styled like a
rice but used like Windows 11: taskbar at the bottom, familiar shortcuts, windows
that open where I expect them.

Built with a Nix flake, Home Manager for the user environment and
[plasma-manager](https://github.com/nix-community/plasma-manager) for KDE settings.

## Machines

| Host | What it is |
|---|---|
| `nebula` | Main desktop: Ryzen 7 5700X, RTX 4070, NVIDIA driver, gaming, Stream Deck |
| `solar` | ThinkPad E15 Gen 3 (AMD), dual boot with Windows |

Each host has its own folder in `hosts/`, with the hardware file that
`nixos-generate-config` produced for it.

## Per-host switches

Some features are not needed on every machine. Each host turns them on or off
with one line. For example, in `hosts/nebula/default.nix`:

```nix
my.nvidia.enable = true;   # install the NVIDIA driver
my.gaming.enable = true;   # Steam, Proton, GameMode
```

The switches are defined in `modules/nixos/`. A switch that no host sets to
`true` does nothing. Everything else is shared by all hosts.

| Switch | nebula | solar | What it does |
|---|---|---|---|
| `my.nvidia.enable` | on | off | NVIDIA driver (solar uses only its AMD graphics) |
| `my.gaming.enable` | on | on | Steam, Proton, GameMode |
| `my.desktopServices.enable` | on | off | Sunshine (remote play) and OpenRGB |
| `my.autoLogin.enable` | on | off | skip the login screen (solar can be stolen, so it keeps the login screen) |
| `my.virtualisation.enable` | on | off | KVM and virt-manager |

Login autostart is also per host, in `my.autostart`. For example, solar does
not start Discord or Sonora at login.

## Layout

```
flake.nix                 inputs and one entry per host
justfile                  just switch / sync / update / check
hosts/<host>/             host settings and hardware file
modules/nixos/            system: Plasma, audio, NVIDIA, gaming, services
modules/home/             user: look, layout, shortcuts, apps, Stream Deck
users/lexo/home.nix       user entry point, accent colour
scripts/                  install script and Stream Deck helpers
streamdeck/               icons and a small StreamController plugin
secrets/                  sops-nix encrypted files (none yet)
pkgs/                     own packages
docs/                     extra notes and KDE settings dumps
tasks/                    one ticket per change, with progress notes
TODO.md                   plan and progress log
```

Look and behaviour are kept apart on purpose:

- `modules/home/theme.nix` is for looks: colours, fonts, icons, wallpaper.
- `modules/home/plasma-layout.nix` and `modules/home/shortcuts.nix` are for
  behaviour: panel, taskbar, shortcuts. Ricing must not change the workflow.

## Commands

```
just check     # evaluate all hosts, no build
just switch    # apply to this machine (needs sudo)
just sync      # git pull, then switch
just update    # update flake inputs
```

## Install

From the NixOS live USB, inside the folder that contains the cloned repo:

```
sudo nix-config/scripts/install.sh <host> <partition-to-replace>...
```

The script installs only onto the partitions you name. Other partitions,
including Windows, stay untouched.

## Secrets

Secrets go in `secrets/`, encrypted with sops-nix. `.sops.yaml` lists the
public keys that may decrypt them. Plain-text secrets are never committed.
