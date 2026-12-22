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
    ./capture-card.nix   # virtual camera copy of the capture card, my.captureCard.enable (task_045)
    ./home-manager.nix
  ];
}
