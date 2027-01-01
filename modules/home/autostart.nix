# Apps that start automatically at login, declared as XDG autostart entries.
# Every app is on by default; a host turns off what it does not need
# (e.g. hosts/solar/default.nix sets home-manager.users.lexo.my.autostart.sonora = false).
{ config, lib, pkgs, ... }:
let
  cfg = config.my.autostart;

  # builds ~/.config/autostart/<file>.desktop; file = name without ".desktop"
  autostart = file: label: exec: {
    "autostart/${file}.desktop" = {
      force = true;   # overwrite the file an app wrote when its own "start on login" toggle was used
      text = ''
        [Desktop Entry]
        Type=Application
        Name=${label}
        Exec=${exec}
        Terminal=false
        X-GNOME-Autostart-enabled=true
      '';
    };
  };
in
{
  options.my.autostart = {
    bitwarden = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start Bitwarden in the tray at login.";   # password manager
    };
    vesktop = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start Vesktop (Discord) with its window open at login.";
    };
    spotify = lib.mkOption {
      type = lib.types.bool;
      default = false;   # off: Sonora takes its place
      description = "Start Spotify at login.";
    };
    sonora = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start Sonora (music player, Flatpak) at login.";
    };
    trayscale = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start Trayscale (Tailscale GUI) in the tray at login.";
    };
    rustdesk = lib.mkOption {
      type = lib.types.bool;
      default = false;   # only the PC that is remotely controlled needs it running (nebula, task_059)
      description = "Start RustDesk at login, so this PC can be reached for remote access.";
    };
  };

  config.xdg.configFile = lib.mkMerge [
    (lib.mkIf cfg.bitwarden (autostart "bitwarden" "Bitwarden" "${pkgs.bitwarden-desktop}/bin/bitwarden --autostart"))
    (lib.mkIf cfg.vesktop (autostart "vesktop" "Vesktop" "${pkgs.vesktop}/bin/vesktop"))   # window opens directly, no --start-minimized
    (lib.mkIf cfg.spotify (autostart "spotify" "Spotify" "${pkgs.spotify}/bin/spotify"))
    (lib.mkIf cfg.sonora (autostart "sonora" "Sonora" "${pkgs.flatpak}/bin/flatpak run io.github.nolight132.sonora"))   # Flatpak, so started via flatpak run
    (lib.mkIf cfg.trayscale (autostart "trayscale" "Trayscale" "${pkgs.trayscale}/bin/trayscale --hide-window"))
    (lib.mkIf cfg.rustdesk (autostart "rustdesk" "RustDesk" "${pkgs.rustdesk-flutter}/bin/rustdesk"))
  ];
}
