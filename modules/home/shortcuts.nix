# Windows shortcuts. Plasma already has: Meta, Alt+Tab, Meta+Arrows, Meta+E, Meta+L,
# Meta+D, Meta+Shift+S, Meta+V, Meta+. -> only the missing ones are added here.
{
  programs.plasma.shortcuts = {
    "services/org.kde.krunner.desktop"."_launch" = [ ];   # KRunner off: Win+R is rofi now (hotkey below)
    "services/systemsettings.desktop"."_launch" = "Meta+I";                    # Win+I
    "services/io.missioncenter.MissionCenter.desktop"."_launch" = "Ctrl+Shift+Esc";  # task manager
    "services/org.kde.konsole.desktop"."_launch" = [ ];                        # free Ctrl+Alt+T
    "services/kitty.desktop"."_launch" = "Ctrl+Alt+T";                         # terminal
    "services/org.kde.dolphin.desktop"."_launch" = [ ];                        # Dolphin is gone
    "services/dev.noctalia.luciole.desktop"."_launch" = "Meta+E";              # Win+E: file manager (Luciole)

    "kwin"."Edit Tiles" = [ ];                   # built-in tiles editor also uses Meta+T

    # Spectacle's default for region recording is Meta+Shift+R and Meta+R. Setting only Meta+Shift+R
    # left Meta+R active, so kglobalaccel dropped Win+R at login. Region recording is off instead.
    # key is the action id (RecordRegion), not the display name: the name left the old line behind
    "services/org.kde.spectacle.desktop"."RecordRegion" = [ ];

    # KZones' default keys for moving windows are Win+Arrows, which Plasma already uses for
    # quick tiling (Win+Left = left half). Free them so the Windows behaviour stays.
    "kwin"."KZones: Move active window up" = [ ];
    "kwin"."KZones: Move active window down" = [ ];
    "kwin"."KZones: Move active window left" = [ ];
    "kwin"."KZones: Move active window right" = [ ];
  };

  # Win+R: rofi replaces KRunner. "combi" lists apps and typed commands; its look and
  # modes are set in theme.nix (programs.rofi).
  programs.plasma.hotkeys.commands.rofi-run = {
    name = "Rofi run";
    # no comma here: plasma-manager writes "key,default,comment" and KDE drops the hotkey if the comment has one
    comment = "Run a command or start an app (Win+R)";
    key = "Meta+R";
    command = "rofi -show combi";
  };
}
