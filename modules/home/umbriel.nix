# BEHAVIOUR layer: the Umbriel session (Wayland compositor) and its Noctalia shell.
# Off by default; switched on per host in hosts/vm-nebula (home-manager.users.lexo.my.umbriel.enable).
# The look (theme, font, wallpaper) of Noctalia comes from theme.nix.
{ config, lib, pkgs, ... }:
let
  cfg = config.my.umbriel;
  tomlFormat = pkgs.formats.toml { };
in
{
  options.my.umbriel.enable = lib.mkEnableOption "the Umbriel session settings (Umbriel config and the Noctalia shell)";

  config = lib.mkIf cfg.enable {
    # Noctalia shell: bar, launcher, control centre. Home Manager installs the package and
    # validates the generated config at build time (checkConfig).
    programs.noctalia = {
      enable = true;
      settings.bar.default.position = "top";   # top bar, same side as the Plasma taskbar (plasma-layout.nix)
    };

    # Umbriel config: start Noctalia once after the compositor starts. This is what makes the
    # shell appear after picking "Umbriel" at the login screen, without a terminal.
    xdg.configFile."umbriel/config.toml".source = tomlFormat.generate "umbriel-config.toml" {
      general.autostart = [ "noctalia" ];   # Umbriel runs these commands once after start-up
    };
  };
}
