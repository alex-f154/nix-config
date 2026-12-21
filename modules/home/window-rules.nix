# BEHAVIOUR layer: window positions.
# 1) Most apps: "Remember" policy. KWin saves the position when the window closes and applies
#    it on the next start, also after a reboot.
# 2) my.fixedWindows: apps that always open at one fixed spot (policy "Apply initially").
#    KWin places them when the window opens; afterwards they can be moved freely.
#
# kwinrulesrc is NOT written by plasma-manager: that would replace the whole file on every
# switch and wipe the positions KWin saved. Instead an activation script sets only the rule
# keys with kwriteconfig6, so the "position=" lines KWin writes survive a rebuild.
{ config, lib, pkgs, ... }:
let
  cfg = config.my.fixedWindows;

  # app name -> window class as regex; (?i) ignores case
  # (Sonora is not here: it has a fixed spot in my.fixedWindows instead)
  apps = {
    "Firefox"              = "(?i)firefox";
    "kitty"                = "(?i)kitty";
    "Luciole"              = "(?i)^dev\\.noctalia\\.luciole$";   # exact: not the file picker window
    "Kate"                 = "(?i)kate$";
    "Ark"                  = "(?i)(^|\\.)ark$";
    "System Settings"      = "(?i)systemsettings";
    "Termius"              = "(?i)termius";
    "VS Code"              = "(?i)^code(-oss)?$";
    "OBS Studio"           = "(?i)^obs$|obsproject";
    "Obsidian"             = "(?i)obsidian";
    "Bitwarden"            = "(?i)bitwarden";
    "Nextcloud"            = "(?i)nextcloud";
    "Trayscale"            = "(?i)trayscale";
    "Proton VPN"           = "(?i)protonvpn";
    "FileZilla"            = "(?i)filezilla";
    "HandBrake"            = "(?i)handbrake";
    "qBittorrent"          = "(?i)qbittorrent";
    "Mission Center"       = "(?i)missioncenter";
    "KSystemLog"           = "(?i)ksystemlog";
    "FSearch"              = "(?i)fsearch";
    "qpwgraph"             = "(?i)qpwgraph";
    "StreamController"     = "(?i)streamcontroller";
    "Moonlight"            = "(?i)moonlight";
    "Raspberry Pi Imager"  = "(?i)rpi-imager";
    "virt-manager"         = "(?i)virt-manager";
  };

  fixedNames = builtins.attrNames cfg;   # sorted as well

  # an app with a fixed spot on this host gets no "Remember" rule here (the two would fight over the position)
  names = builtins.filter (n: !(builtins.hasAttr n cfg)) (builtins.attrNames apps);   # sorted, so the order in the rules list is stable
  # stable group id per app, e.g. "remember-luciole": KWin keeps the saved position in this group,
  # so the id must not depend on the app's position in the list
  idOf = name: "remember-" + lib.toLower (builtins.replaceStrings [ " " ] [ "-" ] name);

  fixedIdOf = name: "fixed-" + lib.toLower (builtins.replaceStrings [ " " ] [ "-" ] name);

  # Trayscale starts minimized; its own --hide-window flag only hides it on the first start
  minimizeId = "start-minimized-trayscale";

  ids = map idOf names ++ map fixedIdOf fixedNames ++ [ minimizeId ];

  kwrite = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kwinrulesrc";
  # sets one key of one rule group; keys that are not set here (e.g. "position" of a remember rule) are never touched
  setKey = group: key: value: "${kwrite} --group '${group}' --key '${key}' '${value}'";

  fixedRule = name:
    let
      w = cfg.${name};
      id = fixedIdOf name;
      # size only when the entry sets it; otherwise KWin keeps the size it remembers
      sizeLines = lib.optionals (w.width != null && w.height != null) [
        (setKey id "size" "${toString w.width},${toString w.height}")
        (setKey id "sizerule" "3")           # 3 = Apply initially, same as the position
      ];
      # minimized only when the entry asks for it
      minimizedLines = lib.optionals w.minimized [
        (setKey id "minimized" "true")
        (setKey id "minimizerule" "3")       # 3 = Apply initially: minimized when the window opens, restorable afterwards
      ];
    in lib.concatStringsSep "\n" ([
      (setKey id "Description" "Fixed position: ${name}")
      (setKey id "types" "1")                # 1 = normal windows only
      (setKey id "wmclass" w.wmclass)
      (setKey id "wmclassmatch" "3")         # 3 = match the class with a regular expression
      (setKey id "position" "${toString w.x},${toString w.y}")
      (setKey id "positionrule" "3")         # 3 = Apply initially: placed when the window opens, free to move afterwards
    ] ++ sizeLines ++ minimizedLines);
in
{
  options.my.fixedWindows = lib.mkOption {
    default = { };
    description = "Apps that always open at one fixed spot. Name -> geometry in the global screen layout (px).";
    type = lib.types.attrsOf (lib.types.submodule {
      options = {
        wmclass = lib.mkOption {
          type = lib.types.str;
          description = "Window class as regex, e.g. \"(?i)spotify\".";
        };
        x = lib.mkOption {
          type = lib.types.int;
          description = "Left edge in the global layout (see System Settings > Display).";
        };
        y = lib.mkOption {
          type = lib.types.int;
          description = "Top edge in the global layout.";
        };
        width = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = null;
          description = "Width in px. null: no size rule, KWin keeps the size it remembers.";
        };
        height = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = null;
          description = "Height in px. null: no size rule, KWin keeps the size it remembers.";
        };
        minimized = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Open minimized (still restorable from the taskbar). Applies to every window of the app, also new ones.";
        };
      };
    });
  };

  config.home.activation.kwinRememberRules = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    lib.concatMapStringsSep "\n" (name:
      let id = idOf name; in lib.concatStringsSep "\n" [
        (setKey id "Description" "Remember position: ${name}")
        (setKey id "types" "1")                # 1 = normal windows only, so dialogs do not overwrite the position
        (setKey id "wmclass" apps.${name})
        (setKey id "wmclassmatch" "3")         # 3 = match the class with a regular expression
        (setKey id "positionrule" "4")         # 4 = Remember: saved on close, applied on the next start
      ]) names
    + "\n" + lib.concatMapStringsSep "\n" fixedRule fixedNames
    + "\n" + lib.concatStringsSep "\n" [
      (setKey minimizeId "Description" "Start minimized: Trayscale")
      (setKey minimizeId "types" "1")                # 1 = normal windows only
      (setKey minimizeId "wmclass" "(?i)trayscale")
      (setKey minimizeId "wmclassmatch" "3")         # 3 = match the class with a regular expression
      (setKey minimizeId "minimized" "true")
      (setKey minimizeId "minimizerule" "3")         # 3 = Apply initially: minimized when the window opens, restorable afterwards
    ]
    + "\n" + setKey "General" "count" (toString (builtins.length ids))
    + "\n" + setKey "General" "rules" (lib.concatStringsSep "," ids)
  );
}
