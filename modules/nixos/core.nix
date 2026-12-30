# Base system: boot, locale, user, nix settings
{ pkgs, ... }:
{
  # UEFI + systemd-boot; Windows stays on its own SSD and is picked in the BIOS boot menu
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 15;  # keep the boot menu short
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages;            # default LTS kernel, best NVIDIA support

  # English system language; keyboard stays QWERTZ because that is the physical layout
  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings.LC_TIME = "en_GB.UTF-8";  # day before month, 24h clock, English names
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
  nix.gc = {
    automatic = true;                                  # free disk space on a schedule
    dates = "weekly";                                  # how often the cleanup runs
    options = "--delete-older-than 14d";               # drop store paths and generations older than 14 days
  };

  # cap the systemd journal so logs cannot fill the root disk
  services.journald.settings.Journal.SystemMaxUse = "500M";  # total size of /var/log/journal

  # cap crash dumps kept by systemd-coredump
  systemd.coredump.settings.Coredump.MaxUse = "500M";        # total size of /var/lib/systemd/coredump

  nixpkgs.config.allowUnfree = true;                   # NVIDIA, Steam, Spotify, ...

  # sudo: ask for the password once after boot, then keep it until the next restart (like Bitwarden).
  # -1 = never expires; the cache lives in /run (tmpfs), so a reboot clears it. "sudo -k" clears it earlier.
  # timestamp_type=global shares it across all terminals.
  security.sudo.extraConfig = ''
    Defaults timestamp_timeout=-1
    Defaults timestamp_type=global
  '';

  # tools needed on every machine before Home Manager runs
  environment.systemPackages = with pkgs; [ git just micro wl-clipboard sops age efibootmgr ];  # wl-clipboard: system clipboard for micro on Wayland (wl-copy/wl-paste); efibootmgr: one-time boot into Windows
  environment.variables.EDITOR = "micro";

  system.stateVersion = "26.11";  # never change after install
}
