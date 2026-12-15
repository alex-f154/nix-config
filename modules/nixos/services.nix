# Background services from the Windows inventory
{ config, lib, ... }:
{
  options.my.desktopServices.enable = lib.mkEnableOption "Sunshine, OpenRGB etc.";

  config = lib.mkMerge [
    {
      services.tailscale.enable = true;             # same tailnet as on Windows
      networking.firewall.trustedInterfaces = [ "tailscale0" ];  # tailnet peers may reach all ports
      services.printing.enable = true;              # CUPS
      services.avahi = { enable = true; nssmdns4 = true; };  # find network printers
      services.flatpak.enable = true;               # fallback for apps not in nixpkgs
    }
    (lib.mkIf config.my.desktopServices.enable {
      services.sunshine = {                         # game streaming host (Moonlight)
        enable = true;
        capSysAdmin = true;                         # needed for Wayland capture
        openFirewall = true;
        settings.output_name = lib.mkDefault "DP-3"; # stream the primary landscape monitor, not the rotated one
        applications.apps = [                       # app list shown in Moonlight (replaces the web UI list)
          { name = "Desktop"; image-path = "desktop.png"; }  # plain desktop stream
          {
            name = "Steam Big Picture";             # start Steam in Big Picture mode
            image-path = "steam.png";
            detached = [ "setsid steam steam://open/bigpicture" ];  # launch without blocking the stream
            prep-cmd = [ { do = ""; undo = "setsid steam steam://close/bigpicture"; } ];  # leave Big Picture on disconnect
          }
        ];
      };
      services.hardware.openrgb.enable = true;      # RGB control
    })
  ];
}
