# nixos-desktop

Eigene NixOS-Desktop-Config für alle Rechner: KDE Plasma 6 im Windows-11-Stil, Flake + Home Manager + plasma-manager.

## Aufbau

```
flake.nix                 # Eingänge + ein Eintrag je Rechner
justfile                  # just switch / update / check
.sops.yaml                # wer welche Secrets entschlüsseln darf (nur öffentliche Keys)
hosts/
  nebula/                 # Main-PC: Ryzen 7 5700X, RTX 4070
  vm-nebula/              # Hyper-V-Test-VM, ohne NVIDIA
modules/nixos/            # System: Basis, Plasma, Audio, NVIDIA, Gaming, Dienste
modules/home/             # Benutzer: Theme (Optik), Layout + Kürzel (Bedienung), Apps, Flatpaks
users/lexo/home.nix       # Einstieg Home Manager, Akzentfarbe
secrets/                  # nur sops-verschlüsselte Dateien
pkgs/                     # eigene Pakete (z. B. Themes aus dem KDE-Store)
```

Optik und Bedienung sind getrennt: `modules/home/theme.nix` darf man beliebig „ricen“,
`plasma-layout.nix` und `shortcuts.nix` halten die Windows-Bedienung fest.

## Schalter je Rechner

| Option | nebula | vm-nebula |
|---|---|---|
| `my.nvidia.enable` | an | aus |
| `my.gaming.enable` | an | aus |
| `my.desktopServices.enable` (Sunshine, OpenRGB, TeamViewer) | an | aus |
| `my.theme.accent` (in `users/lexo/home.nix`) | `#093824` | gleich |

## Erster Start

`flake.lock` fehlt noch absichtlich, sie wird beim ersten Befehl erzeugt:

```
nix flake lock
just check
```

Die `hardware-configuration.nix` in jedem Host ist ein Platzhalter und wird bei der
Installation durch die Ausgabe von `nixos-generate-config --show-hardware-config` ersetzt.
