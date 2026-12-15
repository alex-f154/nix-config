# Shared system modules, imported by every host
{
  imports = [
    ./core.nix
    ./avatar.nix         # profile picture for lexo
    ./plasma.nix
    ./hyprland.nix       # second login session (Hyprland), next to Plasma
    ./audio.nix
    ./bluetooth.nix      # BlueZ, managed via the KDE applet
    ./nvidia.nix
    ./gaming.nix
    ./services.nix
    ./virtualisation.nix
    ./home-manager.nix
  ];
}
