# BEHAVIOUR layer: windows open again where they were closed (position only).
# One KWin window rule per app with the policy "Remember": KWin saves the position
# when the window closes and applies it on the next start, also after a reboot.
#
# kwinrulesrc is NOT written by plasma-manager: that would replace the whole file on every
# switch and wipe the positions KWin saved. Instead an activation script sets only the rule
# keys with kwriteconfig6, so the "position=" lines KWin writes survive a rebuild.
{ lib, pkgs, ... }:
let
  # app name -> window class as regex; (?i) ignores case, because e.g. Spotify reports "Spotify"
  apps = {
    "Firefox"              = "(?i)firefox";
    "kitty"                = "(?i)kitty";
    "Dolphin"              = "(?i)dolphin";
    "Kate"                 = "(?i)kate$";
    "Ark"                  = "(?i)(^|\\.)ark$";
    "System Settings"      = "(?i)systemsettings";
    "Spotify"              = "(?i)spotify";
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
    "VLC"                  = "(?i)vlc";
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

  names = builtins.attrNames apps;   # sorted, so the order in the rules list is stable
  # stable group id per app, e.g. "remember-dolphin": KWin keeps the saved position in this group,
  # so the id must not depend on the app's position in the list
  idOf = name: "remember-" + lib.toLower (builtins.replaceStrings [ " " ] [ "-" ] name);
  ids = map idOf names;

  kwrite = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kwinrulesrc";
  # sets one key of one rule group; "position" is never touched
  setKey = group: key: value: "${kwrite} --group '${group}' --key '${key}' '${value}'";
in
{
  home.activation.kwinRememberRules = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    lib.concatMapStringsSep "\n" (name:
      let id = idOf name; in lib.concatStringsSep "\n" [
        (setKey id "Description" "Remember position: ${name}")
        (setKey id "types" "1")                # 1 = normal windows only, so dialogs do not overwrite the position
        (setKey id "wmclass" apps.${name})
        (setKey id "wmclassmatch" "3")         # 3 = match the class with a regular expression
        (setKey id "positionrule" "4")         # 4 = Remember: saved on close, applied on the next start
      ]) names
    + "\n" + setKey "General" "count" (toString (builtins.length names))
    + "\n" + setKey "General" "rules" (lib.concatStringsSep "," ids)
  );
}
