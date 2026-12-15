# Shared system modules, imported by every host
{
  imports = [
    ./core.nix
    ./avatar.nix         # profile picture for lexo
    ./plasma.nix
    ./audio.nix
    ./nvidia.nix
    ./gaming.nix
    ./services.nix
    ./virtualisation.nix
    ./home-manager.nix
  ];
}
