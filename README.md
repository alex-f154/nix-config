# nixos-desktop

NixOS desktop config for all my machines: KDE Plasma 6 in Windows 11 style, Flake + Home Manager + plasma-manager.

## Layout

```
flake.nix                 # inputs + one entry per machine
justfile                  # just switch / sync / update / check
.sops.yaml                # who may decrypt which secrets (public keys only)
docs/                     # step-by-step guides
hosts/
  nebula/                 # main PC: Ryzen 7 5700X, RTX 4070
  vm-nebula/              # Hyper-V test VM, no NVIDIA
  solar/                  # ThinkPad E15 Gen 3 AMD, dual boot with Windows
modules/nixos/            # system: base, Plasma, audio, NVIDIA, gaming, services
modules/home/             # user: theme (look), layout + shortcuts (behaviour), apps, Flatpaks
users/lexo/home.nix       # Home Manager entry, accent color
secrets/                  # sops-encrypted files only
pkgs/                     # own packages (e.g. KDE Store themes)
```

Look and behaviour are separate: `modules/home/theme.nix` is free to rice,
`plasma-layout.nix` and `shortcuts.nix` keep the Windows-like workflow fixed.

## Per-host switches

| Option | nebula | vm-nebula |
|---|---|---|
| `my.nvidia.enable` | on | off |
| `my.gaming.enable` | on | off |
| `my.desktopServices.enable` (Sunshine, OpenRGB) | on | off |
| `my.theme.accent` (in `users/lexo/home.nix`) | `#093824` | same |

## First run

`flake.lock` is intentionally missing; it is created by the first command:

```
nix flake lock
just check
```

Each host's `hardware-configuration.nix` is a placeholder and gets replaced during
install with the output of `nixos-generate-config --show-hardware-config`.

## Guides

- [Stage 1: Hyper-V test VM](docs/vm-nebula.md)
