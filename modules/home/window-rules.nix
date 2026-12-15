# BEHAVIOUR layer: windows open again where they were closed (position only).
# One KWin window rule per app with the policy "Remember": KWin saves the position
# when the window closes and applies it on the next start, also after a reboot.
{ lib, ... }:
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
    "Vesktop"              = "(?i)vesktop";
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

  names = builtins.attrNames apps;   # sorted, so the rule numbers stay stable
  count = builtins.length names;
in
{
  programs.plasma.configFile.kwinrulesrc = {
    # one group per rule, numbered 1..count
    General = {
      count = count;
      rules = lib.concatStringsSep "," (map toString (lib.range 1 count));
    };
  } // lib.listToAttrs (lib.imap1 (i: name: {
    name = toString i;
    value = {
      Description = "Remember position: ${name}";
      types = 1;             # 1 = normal windows only, so dialogs do not overwrite the position
      wmclass = apps.${name};
      wmclassmatch = 3;      # 3 = match the class with a regular expression
      positionrule = 4;      # 4 = Remember: saved on close, applied on the next start
      # no "position=" key here on purpose: KWin writes it, a rebuild must not reset it
    };
  }) names);
}
