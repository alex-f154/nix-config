# Windows shortcuts. Plasma already has: Meta, Alt+Tab, Meta+Arrows, Meta+E, Meta+L,
# Meta+D, Meta+Shift+S, Meta+V, Meta+. -> only the missing ones are added here.
{
  programs.plasma.shortcuts = {
    "services/org.kde.krunner.desktop"."_launch" = [ ];   # KRunner off: Win+R is rofi now (hotkey below)
    "services/systemsettings.desktop"."_launch" = "Meta+I";                    # Win+I
    "services/io.missioncenter.MissionCenter.desktop"."_launch" = "Ctrl+Shift+Esc";  # task manager
    "services/org.kde.konsole.desktop"."_launch" = [ ];                        # free Ctrl+Alt+T
    "services/kitty.desktop"."_launch" = "Ctrl+Alt+T";                         # terminal

    "kwin"."Edit Tiles" = [ ];                   # built-in tiles editor also uses Meta+T

    # Spectacle's default for region recording is Meta+Shift+R and Meta+R; Meta+R is Win+R (rofi)
    "services/org.kde.spectacle.desktop"."Start/Stop Region Recording" = "Meta+Shift+R";

    # KZones' default keys for moving windows are Win+Arrows, which Plasma already uses for
    # quick tiling (Win+Left = left half). Free them so the Windows behaviour stays.
    "kwin"."KZones: Move active window up" = [ ];
    "kwin"."KZones: Move active window down" = [ ];
    "kwin"."KZones: Move active window left" = [ ];
    "kwin"."KZones: Move active window right" = [ ];
  };

  # Win+R: rofi's run prompt replaces KRunner (rofi itself is installed in apps.nix)
  programs.plasma.hotkeys.commands.rofi-run = {
    name = "Rofi run";
    comment = "Run a command, like Win+R";
    key = "Meta+R";
    command = "rofi -show run";
  };
}
