# LOOK layer: everything here may change while ricing, behaviour stays untouched
{ config, lib, pkgs, ... }:
let
  cfg = config.my.theme;
  # "${...}" copies the image into its own store path and keeps it as a dependency.
  # A bare path would point into the flake source, which may not exist on this machine
  # (e.g. evaluated on the install USB) -> Plasma falls back to the default wallpaper.
  wallpaper = "${cfg.wallpaper}";
  # "#093824" -> "9,56,36" (format KDE uses in kdeglobals)
  hexToRgb = hex:
    lib.concatMapStringsSep "," (i: toString (lib.fromHexString (builtins.substring i 2 hex))) [ 1 3 5 ];
  # official Discord logo from the nixpkgs "discord" package; copied out so that only the PNG
  # ends up in the closure, not the whole Discord client
  discordIcon = pkgs.runCommand "discord-icon.png" { } ''
    cp ${pkgs.discord}/share/icons/hicolor/256x256/apps/discord.png $out
  '';
in
{
  options.my.theme = {
    accent = lib.mkOption {
      type = lib.types.strMatching "#[0-9a-fA-F]{6}";
      default = "#093824";
      description = "Accent color (hex) for buttons, selection and highlights.";
    };
    wallpaper = lib.mkOption {
      type = lib.types.path;
      default = ../../assets/wallpapers/madeira-02.jpg;
      description = "Wallpaper for desktop and lock screen.";
    };
    dark = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Dark color scheme.";
    };
  };

  config = {
    # Windows 11 style icons, but Fluent also ships a Windows logo for every "start-here*"
    # icon, which would show up as the start menu button. Replace those with the NixOS logo.
    # Fluent's own "nix-snowflake" has a round background; swap it for the bare snowflake too.
    home.packages = [
      (pkgs.fluent-icon-theme.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          startLogo=${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg
          find $out/share/icons \( -name 'start-here*.svg' -o -name 'nix-snowflake*.svg' \) | while read -r f; do
            rm -f "$f" && cp "$startLogo" "$f"   # rm first: some entries are symlinks
          done
        '';
      }))
    ];

    programs.plasma.workspace = {
      # no lookAndFeel: applying a global theme resets the desktop and wallpaper on login;
      # color scheme, icons and cursor below give the same result without that side effect
      colorScheme = if cfg.dark then "BreezeDark" else "BreezeLight";
      iconTheme = if cfg.dark then "Fluent-dark" else "Fluent";
      cursor.theme = "breeze_cursors";
      wallpaper = wallpaper;                        # desktop background
    };

    programs.plasma.kscreenlocker.appearance.wallpaper = wallpaper;  # same image on the lock screen

    # plasma-manager sets the wallpaper only once, and on a fresh install that run can
    # happen before plasmashell is ready. Re-apply it on every login once the shell is up.
    programs.plasma.startup.startupScript."wallpaper_every_login" = {
      text = ''
        for i in $(seq 60); do
          qdbus org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 && break   # wait for the desktop
          sleep 1
        done
        plasma-apply-wallpaperimage ${wallpaper}
      '';
      runAlways = true;   # not only after config changes
      priority = 8;       # last: after the other plasma-manager scripts
    };

    # custom accent color instead of "from wallpaper"
    programs.plasma.configFile.kdeglobals.General = {
      AccentColor = hexToRgb cfg.accent;
      LastUsedCustomAccentColor = hexToRgb cfg.accent;
    };

    programs.plasma.fonts.general = {
      family = "Inter";        # closest free match to Segoe UI
      pointSize = 10;
    };

    # Vesktop shows the official Discord logo in the taskbar and app launcher.
    # Own copy of the desktop entry in ~/.local/share/applications (it takes precedence over
    # the package's file). Only the icon differs; Exec and StartupWMClass match the package,
    # so the taskbar still links the window to this launcher.
    xdg.desktopEntries.vesktop = {
      name = "Vesktop";
      genericName = "Internet Messenger";
      comment = "Alternative Discord client with Vencord built-in";
      exec = "${pkgs.vesktop}/bin/vesktop %U";
      icon = "${discordIcon}";                       # the look change
      categories = [ "Network" "InstantMessaging" "Chat" ];
      mimeType = [ "x-scheme-handler/discord" ];
      settings.StartupWMClass = "Vesktop";           # window class of Vesktop
    };
  };
}
