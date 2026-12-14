# KDE Plasma 6 desktop (Wayland only since Plasma 6.8)
{ pkgs, ... }:
{
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;   # login screen runs on Wayland too
  };

  # Windows-like system tools that live outside Home Manager
  programs.partition-manager.enable = true;   # replaces Windows "Disk Management"
  programs.kdeconnect.enable = true;          # replaces Unified Remote, opens firewall ports

  # fonts close to Segoe UI + good fallbacks
  fonts.packages = with pkgs; [ inter noto-fonts noto-fonts-color-emoji jetbrains-mono ];
}
