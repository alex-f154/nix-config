# Base system: boot, locale, user, nix settings
{ pkgs, ... }:
{
  # UEFI + systemd-boot; Windows stays on its own SSD and is picked in the BIOS boot menu
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 15;  # keep the boot menu short
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages;            # default LTS kernel, best NVIDIA support

  # German locale and keyboard (from the Windows inventory: de-DE, QWERTZ)
  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "de_DE.UTF-8";
  console.keyMap = "de";
  services.xserver.xkb.layout = "de";
  # Windows already keeps the hardware clock in UTC, so no localtime hack needed

  networking.networkmanager.enable = true;             # WLAN / LAN with tray icon

  users.users.lexo = {
    isNormalUser = true;
    description = "Lexo";
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "gamemode" ];
  };

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;                        # dedupe the store
  };
  nixpkgs.config.allowUnfree = true;                   # NVIDIA, Steam, Spotify, ...

  # tools needed on every machine before Home Manager runs
  environment.systemPackages = with pkgs; [ git just micro sops age ];
  environment.variables.EDITOR = "micro";

  system.stateVersion = "26.11";  # never change after install
}
