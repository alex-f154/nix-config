# BEHAVIOUR layer: taskbar at the top (like StartAllBack before), Windows-like widgets
{ lib, pkgs, osConfig, ... }:
let
  # one KZones zone: x/y = top-left corner, width/height = size, all in percent of the screen
  zone = x: y: width: height: { inherit x y width height; };

  # KZones snap layouts; Meta+Num+1..9 activate them in this order.
  # The first two are KZones' defaults, written out here because setting layoutsJson replaces them.
  kzonesLayouts = [
    {                                        # 1: left quarter, centre half, right quarter
      name = "Priority Grid";
      padding = 0;
      zones = [ (zone 0 0 25 100) (zone 25 0 50 100) (zone 75 0 25 100) ];
    }
    {                                        # 2: 2x2 grid
      name = "Quadrant Grid";
      zones = [ (zone 0 0 50 50) (zone 0 50 50 50) (zone 50 50 50 50) (zone 50 0 50 50) ];
    }
    {                                        # 3: left two thirds, right third
      name = "Two Thirds";
      zones = [ (zone 0 0 66 100) (zone 66 0 34 100) ];
    }
    {                                        # 4: left half, right half
      name = "Halves";
      zones = [ (zone 0 0 50 100) (zone 50 0 50 100) ];
    }
  ];
in
{
  programs.plasma = {
    enable = true;
    overrideConfig = false;   # keep manual tweaks for now; set true once the layout is final

    panels = [{
      location = "top";       # taskbar at the top
      height = 36;            # panel height in px; smaller = narrower, smaller task icons
      floating = false;       # true = "riced" floating panel
      screen = 0;             # main monitor only
      widgets = [
        {
          # start menu, opens with the Meta key; NixOS logo by full path,
          # because the Fluent icon theme replaces the normal icon with a Windows logo
          name = "org.kde.plasma.kickoff";
          config.General.icon =
            "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
        }
        {
          # task manager like Windows "never combine": pinned apps = icon only,
          # open windows = icon + title
          name = "org.kde.plasma.taskmanager";
          config.General = {
            launchers = builtins.concatStringsSep "," (map (d: "applications:${d}.desktop") ([
              "systemsettings"              # Control Panel
              "org.kde.dolphin"             # Explorer
              "kitty"                       # terminal (PowerShell)
              "firefox"
              "spotify"
              "vesktop"                     # Discord
              "termius-app"
              "code"                        # VS Code
              "org.vinegarhq.Sober"         # Roblox
              "com.obsproject.Studio"       # OBS
            ]
            # pin only what this machine has installed
            ++ lib.optional osConfig.my.gaming.enable "steam"
            ++ lib.optional osConfig.my.virtualisation.enable "virt-manager"   # Hyper-V Manager
            ));
            groupingStrategy = 0;           # never group windows of one app
            maxStripes = 1;                 # one row
          };
        }
        "org.kde.plasma.panelspacer"    # push tray to the right
        "org.kde.plasma.systemtray"     # volume, network, clipboard, Tailscale
        {
          digitalClock = {                       # clock + date, e.g. 23:35 / 14.12.2026
            time.format = "24h";
            date.format.custom = "dd.MM.yyyy";
          };
        }
        "org.kde.plasma.showdesktop"    # "peek" button in the corner
      ];
    }];

    # Edge barrier: the pointer must be pushed hard to cross into another monitor (default 100).
    # 0 disables it, so the mouse moves over monitor edges like on Windows.
    kwin.edgeBarrier = 0;

    kwin.titlebarButtons = {
      left = [ ];
      right = [ "minimize" "maximize" "close" ];   # Windows button order
    };

    # Krohnkite (auto-tiling) is off: it tiles every window, which fights with snapping.
    configFile.kwinrc.Plugins.krohnkiteEnabled = false;  # script stays installed, not running

    # KZones: FancyZones-like snapping. Drag a window to the top edge to pick a layout.
    configFile.kwinrc.Plugins.kzonesEnabled = true;      # turn the script on
    configFile.kwinrc."Script-kzones".layoutsJson = builtins.toJSON kzonesLayouts;   # snap layouts, see the let block above
    configFile.kwinrc."Script-kzones".zoneOverlayShowWhen = 1;   # 0 = while moving, 1 = only on the toggle shortcut
    # Spotify and Vesktop are not tiled: they keep their fixed spot from my.fixedWindows (comma-separated classes)
    configFile.kwinrc."Script-krohnkite".ignoreClass = "spotify,vesktop";

    # Hide "Switch user" in the Plasma menu and on the lock screen. Visitors log in
    # after lexo logs out (login screen), so no session is switched while lexo is running.
    configFile.kdeglobals."KDE Action Restrictions"."action/switch_user" = false;
  };

  # the scripts themselves; KWin finds them in the user profile
  home.packages = [ pkgs.kdePackages.krohnkite pkgs.kdePackages.kzones ];
}
