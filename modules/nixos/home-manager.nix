# Wire Home Manager + plasma-manager into every host
{ inputs, ... }:
{
  home-manager = {
    useGlobalPkgs = true;          # same nixpkgs (and allowUnfree) as the system
    useUserPackages = true;
    backupFileExtension = "hm-backup";  # keep files Plasma wrote before HM took over
    extraSpecialArgs = { inherit inputs; };
    sharedModules = [
      inputs.plasma-manager.homeModules.plasma-manager
      inputs.nix-flatpak.homeManagerModules.nix-flatpak   # services.flatpak.packages in HM
    ];
    users.lexo = import ../../users/lexo/home.nix;
  };
}
