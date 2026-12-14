# Background services from the Windows inventory
{ config, lib, ... }:
{
  options.my.desktopServices.enable = lib.mkEnableOption "Sunshine, OpenRGB, TeamViewer etc.";

  config = lib.mkMerge [
    {
      services.tailscale.enable = true;             # same tailnet as on Windows
      services.printing.enable = true;              # CUPS
      services.avahi = { enable = true; nssmdns4 = true; };  # find network printers
      services.flatpak.enable = true;               # fallback for apps not in nixpkgs
    }
    (lib.mkIf config.my.desktopServices.enable {
      services.sunshine = {                         # game streaming host (Moonlight)
        enable = true;
        capSysAdmin = true;                         # needed for Wayland capture
        openFirewall = true;
      };
      services.hardware.openrgb.enable = true;      # RGB control
      services.teamviewer.enable = true;            # remote support
    })
  ];
}
