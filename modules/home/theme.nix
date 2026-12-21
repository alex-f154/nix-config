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
  # Kitty logo from the repo (assets/icons/kitty.png); "${...}" copies it into the Nix store,
  # so it also works on a machine where the flake source is not at the same path
  kittyIcon = "${../../assets/icons/kitty.png}";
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

    # Fonts: SF Pro Display for all UI text, JetBrains Mono Nerd Font for code and the terminal.
    # SF Pro is not in nixpkgs: the Apple files are installed by hand (tasks/task_030_fonts-jetbrains-sf-pro.md).
    # Until they are there, the fallback alias in modules/nixos/plasma.nix gives Inter.
    programs.plasma.fonts = {
      general = {
        family = "SF Pro Display";   # UI text: desktop, dialogs, labels
        pointSize = 10;
      };
      fixedWidth = {
        family = "JetBrainsMono Nerd Font Mono";   # code and monospace text in Plasma apps (Kate)
        pointSize = 10;                            # Plasma's default size for the fixed font
      };
      small = {
        family = "SF Pro Display";            # captions under icons
        pointSize = 8;                        # Plasma's default size for small text
      };
      toolbar = {
        family = "SF Pro Display";            # toolbars
        pointSize = 10;
      };
      menu = {
        family = "SF Pro Display";            # menus
        pointSize = 10;
      };
      windowTitle = {
        family = "SF Pro Display";            # window title bars
        pointSize = 10;
      };
    };

    # rofi is the Win+R launcher (hotkey in shortcuts.nix, started with "rofi -show combi").
    # Home Manager writes ~/.config/rofi/config.rasi; the old hand-made file is kept as *.hm-backup.
    programs.rofi = {
      enable = true;                        # installs rofi too
      theme = "gruvbox-dark";              # built-in theme; browse others with rofi-theme-selector
      settings = {
        modi = "combi,drun,run";           # modes: combined list, installed apps, commands in PATH
        combi-modi = "drun,run";           # the Win+R list: apps first, then typed commands
        show-icons = true;                 # app icons in the list (Fluent icon theme)
        cache-dir = "${config.xdg.cacheHome}/rofi";  # cache under ~/.cache/rofi
        matching = "fuzzy";                # typed letters only need to appear in order: "ffx" finds Firefox
        sort = true;                       # sort the list by how well each entry matches
        sorting-method = "fzf";            # fzf-style scoring for the sort above
        drun-match-fields = "name,generic,keywords";  # app search looks at name, generic name and keywords
      };
    };

    # Kitty colours: Catppuccin Mocha (theme file from the kitty-themes package).
    # Set here because colours belong to the look layer; shell.nix keeps the rest of Kitty.
    programs.kitty.themeFile = "Catppuccin-Mocha";
    # Terminal font: the Mono variant of JetBrains Mono Nerd Font (its icons take one cell, so columns line up).
    programs.kitty.font = { name = "JetBrainsMono Nerd Font Mono"; size = 11; };   # size: unchanged from shell.nix
    programs.kitty.settings = {
      cursor_trail = 1;                   # cursor leaves a short fading trail when it moves
      cursor_trail_decay = "0.1 0.4";     # how fast the trail fades (fast end, slow end)
      inactive_text_alpha = 0.85;         # text in unfocused panes is only slightly dimmer
      tab_bar_edge = "top";                 # tab bar at the top
      tab_bar_style = "separator";          # flat tabs with a thin line between them, no gradient
      tab_separator = " │";                 # thin solid line (Kitty's default ┇ looks dashed)
    };

    # Noctalia shell (Umbriel session, see modules/home/umbriel.nix): the same look as the desktop.
    # Only written when programs.noctalia is enabled, so other hosts get no Noctalia config.
    programs.noctalia.settings = {
      theme = {
        mode = if cfg.dark then "dark" else "light";   # same dark/light switch as the Plasma colour scheme
        source = "builtin";
        builtin = "Catppuccin";                         # bundled palette, same family as Kitty (Catppuccin Mocha)
      };
      shell.font_family = "SF Pro Display";              # same UI font as Plasma (see the font block above)
      wallpaper.default.path = wallpaper;               # same wallpaper as the desktop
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

    # Kitty shows the Kitty logo from assets/icons in the taskbar, the launcher and for Ctrl+Alt+T.
    # Own copy of kitty's desktop entry with the same file name, so the taskbar pin ("kitty" in
    # plasma-layout.nix) and the shortcut (shortcuts.nix) still match. Only the icon differs.
    xdg.desktopEntries.kitty = {
      name = "kitty";
      genericName = "Terminal emulator";
      comment = "Fast, feature-rich, GPU based terminal";
      exec = "kitty";
      icon = kittyIcon;                              # the look change
      categories = [ "System" "TerminalEmulator" ];
      settings = {
        TryExec = "kitty";                           # the entry is hidden if kitty is not installed
        StartupNotify = "true";                      # busy cursor while kitty starts
        X-TerminalArgExec = "--";                    # how other apps pass a command to kitty
        X-TerminalArgTitle = "--title";
        X-TerminalArgAppId = "--class";
        X-TerminalArgDir = "--working-directory";
        X-TerminalArgHold = "--hold";
      };
    };

    # Vesktop (Vencord) reads this Quick CSS file at start-up: the whole Discord UI uses the desktop font.
    # The file is a read-only link into the Nix store, so the Quick CSS editor in Vesktop cannot save to it;
    # change the CSS here and run `just switch` instead.
    xdg.configFile."vesktop/settings/quickCss.css".text = ''
      /* SF Pro Display for all Vesktop text (same UI font as the desktop) */
      * {
        font-family: "SF Pro Display", sans-serif !important;   /* !important: Discord sets its own font per element */
      }
      /* code blocks and inline code stay monospace, like the terminal */
      code, pre {
        font-family: "JetBrainsMono Nerd Font Mono", monospace !important;
      }
    '';
  };
}
