# Shared system modules, imported by every host
{
  imports = [
    ./core.nix
    ./avatar.nix         # profile picture for lexo
    ./guest.nix          # guest login account "gast" for visitors
    ./plasma.nix
    ./audio.nix
    ./bluetooth.nix      # BlueZ, managed via the KDE applet
    ./nvidia.nix
    ./gaming.nix
    ./services.nix
    ./dictation.nix      # ydotool daemon for the Meta+H voice dictation
    ./virtualisation.nix
    ./home-manager.nix
  ];
}
