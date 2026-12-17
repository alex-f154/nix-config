# Background services from the Windows inventory
{ config, lib, pkgs, ... }:
{
  options.my.desktopServices.enable = lib.mkEnableOption "Sunshine, OpenRGB etc.";

  config = lib.mkMerge [
    {
      services.tailscale.enable = true;             # same tailnet as on Windows
      networking.firewall.trustedInterfaces = [ "tailscale0" ];  # tailnet peers may reach all ports
      services.printing.enable = true;              # CUPS
      services.avahi = { enable = true; nssmdns4 = true; };  # find network printers
      services.flatpak.enable = true;               # fallback for apps not in nixpkgs

      # RDP server (KDE krdp), e.g. for the Windows Remote Desktop client at work.
      # OFF for now: krdpserver needs a TLS certificate and key, none is configured yet (tasks/task_007).
      # To turn it on later: set a cert/key, then wantedBy below and Autostart in krdpserverrc back to true.
      # No firewall rule on purpose: port 3389 is only reachable via tailscale0 (trusted above).
      # Login: lexo's normal system password (PAM), no extra RDP password in KWallet.
      environment.systemPackages = [ pkgs.kdePackages.krdp ];  # server + "Remote Desktop" page in System Settings
      systemd.user.services."app-org.kde.krdpserver" = {     # same name as upstream unit, so System Settings sees it
        description = "KRDP Server";
        after = [ "plasma-xdg-desktop-portal-kde.service" "plasma-core.target" ];
        wantedBy = [ ];                                      # not started with Plasma while RDP is off (no TLS cert yet)
        unitConfig = {
          StartLimitIntervalSec = 120;                       # count restarts over 2 minutes
          StartLimitBurst = 3;                               # give up after 3 failed starts (e.g. no TLS cert configured)
        };
        serviceConfig = {
          Type = "exec";
          ExecStart = "${pkgs.kdePackages.krdp}/bin/krdpserver";
          Restart = "on-failure";                            # come back if it crashes
          RestartSec = 5;
        };
      };
      home-manager.users.lexo.programs.plasma.configFile.krdpserverrc.General = {
        SystemUserEnabled = true;   # log in with the system user/password via PAM
        Autostart = false;          # RDP off until a TLS cert and key are configured (tasks/task_007)
        AdaptiveQuality = true;     # lower quality on slow links (mobile hotspot etc.)
      };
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
