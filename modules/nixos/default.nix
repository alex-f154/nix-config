# Shared system modules, imported by every host
{
  imports = [
    ./core.nix
    ./plasma.nix
    ./audio.nix
    ./nvidia.nix
    ./gaming.nix
    ./services.nix
    ./teamviewer-fix.nix
    ./virtualisation.nix
    ./home-manager.nix
  ];
}
