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
      # No firewall rule on purpose: port 3389 is only reachable via tailscale0 (trusted above).
      # Login: lexo's normal system password (PAM), no extra RDP password in KWallet.
      environment.systemPackages = [ pkgs.kdePackages.krdp ];  # server + "Remote Desktop" page in System Settings
      systemd.user.services."app-org.kde.krdpserver" = {     # same name as upstream unit, so System Settings sees it
        description = "KRDP Server";
        after = [ "plasma-xdg-desktop-portal-kde.service" "plasma-core.target" ];
        wantedBy = [ "plasma-workspace.target" ];            # start with every Plasma session
        serviceConfig = {
          Type = "exec";
          ExecStart = "${pkgs.kdePackages.krdp}/bin/krdpserver";
          Restart = "on-failure";                            # come back if it crashes
          RestartSec = 5;
        };
      };
      home-manager.users.lexo.programs.plasma.configFile.krdpserverrc.General = {
        SystemUserEnabled = true;   # log in with the system user/password via PAM
        Autostart = true;           # matches the unit above (shown as enabled in System Settings)
        AdaptiveQuality = true;     # lower quality on slow links (mobile hotspot etc.)
      };
    }
    (lib.mkIf config.my.desktopServices.enable {
      services.sunshine = {                         # game streaming host (Moonlight)
        enable = true;
        capSysAdmin = true;                         # needed for Wayland capture
        openFirewall = true;
      };
      services.hardware.openrgb.enable = true;      # RGB control
    })
  ];
}
