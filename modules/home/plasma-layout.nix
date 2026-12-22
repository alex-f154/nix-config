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
    # Portrait layouts (MSI 1080x1920, DP-2): stacked rows instead of columns.
    # KZones has one shared list, so these also show on the landscape monitor; they are
    # appended last so the numbers 1-4 above stay the same.
    {                                        # 5: top half, bottom half (same spots as Sonora/Vesktop)
      name = "Portrait Halves";
      row = 2;                               # shown in the second row of the selector
      zones = [ (zone 0 0 100 50) (zone 0 50 100 50) ];
    }
    {                                        # 6: top two thirds, bottom third
      name = "Portrait Two Thirds";
      row = 2;
      zones = [ (zone 0 0 100 66) (zone 0 66 100 34) ];
    }
    {                                        # 7: three equal rows
      name = "Portrait Thirds";
      row = 2;
      zones = [ (zone 0 0 100 33) (zone 0 33 100 34) (zone 0 67 100 33) ];
    }
  ];

  # KZones 0.9.2 with the patched selector: layouts with "row": 2 appear in a second row.
  # Only the picker is replaced; the rest of the script is the nixpkgs build.
  kzones = pkgs.kdePackages.kzones.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      cp ${./kzones/Selector.qml} $out/share/kwin/scripts/kzones/contents/ui/components/Selector.qml
    '';
  });
in
{
  programs.plasma = {
    enable = true;
    overrideConfig = false;   # keep manual tweaks for now; set true once the layout is final

    panels = [{
      location = "top";       # taskbar at the top
      height = 40;            # panel height in px; smaller = narrower, smaller task icons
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
          # task manager like Windows: one icon per program, windows and tabs do not add icons,
          # and the order of the icons stays fixed (manual sorting)
          name = "org.kde.plasma.taskmanager";
          config.General = {
            launchers = builtins.concatStringsSep "," (map (d: "applications:${d}.desktop") (
              [
                "systemsettings"              # System Settings (Win+I), first pin
                "dev.noctalia.luciole"        # Explorer (Luciole file manager)
                "kitty"                       # terminal (PowerShell)
                "firefox"
                "io.github.nolight132.sonora" # Sonora music player (replaces Spotify)
                "vesktop"                     # Discord
              ]
              # pin only what this machine has installed
              ++ lib.optional osConfig.my.gaming.enable "steam"
              ++ [ "termius-app" ]
            ));
            groupingStrategy = 1;           # group by program: all windows of one app share one icon
            sortingStrategy = 1;            # manual: icons keep their place, new apps go to the end
            maxStripes = 1;                 # one row
            taskMaxWidth = "Narrow";        # max width of a task button: Narrow (as set in the live bar)
            highlightWindows = true;        # hovering a task highlights its window (as set in the live bar)
          };
        }
        "org.kde.plasma.panelspacer"    # push tray to the right
        {
          # system tray (volume, network, clipboard, Tailscale); Bluetooth is always shown in the bar, not only when Plasma decides to
          systemTray.items.shown = [ "org.kde.plasma.bluetooth" ];
        }
        {
          digitalClock = {                       # clock + date, e.g. 23:35 / 14.12.2026
            time.format = "24h";
            date.format.custom = "dd.MM.yyyy";
          };
        }
        "org.kde.plasma.showdesktop"    # "peek" button in the corner
      ];
    }
    {
      # second taskbar on the portrait monitor (DP-2, left of the main): only the windows on this monitor, plus the clock
      location = "top";       # same side as the main taskbar
      height = 32;            # smaller than the main taskbar (40): the second monitor's bar was too big
      floating = false;       # no floating panel, as the main one
      screen = 1;             # second monitor (MSI portrait, DP-2); index 0 is the main monitor
      widgets = [
        {
          # task manager: windows only, no pinned launchers; the same grouping, order and sizes as the main taskbar
          name = "org.kde.plasma.taskmanager";
          config.General = {
            launchers = "";                 # no pins here, the main taskbar has them
            showOnlyCurrentScreen = true;   # only windows on this monitor (Sonora, Discord), not the windows of the main monitor
            groupingStrategy = 1;           # group by program: all windows of one app share one icon
            sortingStrategy = 1;            # manual: icons keep their place, new apps go to the end
            maxStripes = 1;                 # one row
            taskMaxWidth = "Narrow";        # same task button width as the main taskbar
            highlightWindows = true;        # hovering a task highlights its window
          };
        }
        "org.kde.plasma.panelspacer"    # push the clock to the right
        {
          digitalClock = {                       # clock + date, same format as the main taskbar
            time.format = "24h";
            date.format.custom = "dd.MM.yyyy";
          };
        }
      ];
    }];

    # Edge barrier: how hard the pointer must be pushed to cross into another monitor.
    # 100 = KWin default (back to the default after the seamless 0 setting).
    kwin.edgeBarrier = 100;

    kwin.titlebarButtons = {
      left = [ ];
      right = [ "minimize" "maximize" "close" ];   # Windows button order
    };

    # KZones: FancyZones-like snapping. Drag a window to the top edge to pick a layout.
    configFile.kwinrc.Plugins.kzonesEnabled = true;      # turn the script on
    configFile.kwinrc."Script-kzones".layoutsJson = builtins.toJSON kzonesLayouts;   # snap layouts, see the let block above
    configFile.kwinrc."Script-kzones".zoneOverlayShowWhen = 1;   # 0 = while moving, 1 = only on the toggle shortcut
    configFile.kwinrc."Script-kzones".trackLayoutPerScreen = true;   # each monitor keeps its own active layout (portrait stays on a portrait layout)

    # Hide "Switch user" in the Plasma menu and on the lock screen. Visitors log in
    # after lexo logs out (login screen), so no session is switched while lexo is running.
    configFile.kdeglobals."KDE Action Restrictions"."action/switch_user" = false;
  };

  # the KZones script; KWin finds it in the user profile
  home.packages = [ kzones ];
}
