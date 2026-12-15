# KDE Plasma 6 desktop (Wayland only since Plasma 6.8)
{ pkgs, ... }:
{
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;   # login screen runs on Wayland too
  };

  # Remove Plasma default apps that are not needed (add a package here to drop it)
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa              # music player (Spotify / VLC instead)
    khelpcenter        # offline help
    krdp               # RDP server
    discover           # app store; apps come from this repo
    qrca               # QR code scanner
    plasma-keyboard    # on-screen touch keyboard
  ];
  programs.kde-pim.enable = false;   # KMail, Kontact, Merkuro, Akonadi
  services.orca.enable = false;      # screen reader

  # Windows-like system tools that live outside Home Manager
  programs.partition-manager.enable = true;   # replaces Windows "Disk Management"
  programs.kdeconnect.enable = true;          # replaces Unified Remote, opens firewall ports

  # fonts close to Segoe UI + good fallbacks
  fonts.packages = with pkgs; [ inter noto-fonts noto-fonts-color-emoji jetbrains-mono ];
}
