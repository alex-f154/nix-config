{
  description = "Lexo's NixOS desktop config (Windows 11 style KDE Plasma)";

  inputs = {
    # stable release; bump both branches together on the next release
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # declarative KDE Plasma settings (panel, shortcuts, theme)
    plasma-manager.url = "github:nix-community/plasma-manager";
    plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.inputs.home-manager.follows = "home-manager";

    # encrypted secrets, same tool as in the homelab
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    # declarative Flatpaks (Sober, Vinegar, ArtCraft)
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # hardware quirks for laptops (ThinkPad E15 later)
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # newer Claude Code than the stable release; only claude-code is taken from it (modules/home/apps.nix)
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # file manager Luciole (Noctalia project, not in nixpkgs); replaces Dolphin.
    # Own nixpkgs on purpose: its package pins gdk-pixbuf and glycin for unstable
    luciole.url = "github:noctalia-dev/luciole";

    # Prism (Claude sessions in the browser, runs on zenith) from the local repo, only commits on main count.
    # Used by nebula only (hosts/nebula); updating this input or `just check` needs the repo at this path.
    prism.url = "git+file:///home/lexo/projects/prism?ref=main";
    prism.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, ... }@inputs:
    let
      # build one machine: its host folder + all shared modules
      mkHost = name: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/${name}
          ./modules/nixos
          inputs.home-manager.nixosModules.home-manager
          inputs.sops-nix.nixosModules.sops
          { networking.hostName = name; }  # hostname = folder name
        ];
      };
    in {
      nixosConfigurations = {
        nebula    = mkHost "nebula";     # main PC (Ryzen 7 5700X, RTX 4070)
        vm-nebula = mkHost "vm-nebula";  # Hyper-V test VM, same desktop, no NVIDIA
        solar     = mkHost "solar";      # ThinkPad E15 Gen 3 AMD, dual boot with Windows
      };
    };
}
