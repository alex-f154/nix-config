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
      services.gvfs.enable = true;                  # lets file managers open smb:// network folders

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

      # RGB stays off: the RAM and board lights come back in their default effect after every power cycle,
      # so this unit sets them to black once per boot, after the OpenRGB server has started.
      # Device numbers are from `openrgb --list-detailed`: 0-3 = Corsair DRAM sticks, 4 = ASRock B550M Pro4.
      # If the hardware changes, check the numbers again. To turn RGB back on, remove this unit or set real colors.
      systemd.services.openrgb-off = {
        description = "Turn all OpenRGB devices off at boot";
        after = [ "openrgb.service" ];
        wants = [ "openrgb.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;                   # stays "active"; run again with: systemctl restart openrgb-off
          ExecStart = lib.escapeShellArgs [
            (lib.getExe config.services.hardware.openrgb.package)
            "--noautoconnect"                       # detect and set the devices directly, do not join the server
            "--device" "0" "--mode" "Direct" "--color" "000000"   # DRAM stick 1 (black)
            "--device" "1" "--mode" "Direct" "--color" "000000"   # DRAM stick 2 (black)
            "--device" "2" "--mode" "Direct" "--color" "000000"   # DRAM stick 3 (black)
            "--device" "3" "--mode" "Direct" "--color" "000000"   # DRAM stick 4 (black)
            "--device" "4" "--mode" "Off"                         # ASRock B550M Pro4 mainboard (its Off mode)
          ];
        };
      };
    })
  ];
}
