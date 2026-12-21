# Windows shortcuts. Plasma already has: Meta, Alt+Tab, Meta+Arrows, Meta+E, Meta+L,
# Meta+D, Meta+Shift+S, Meta+V, Meta+. -> only the missing ones are added here.
{
  programs.plasma.shortcuts = {
    "services/org.kde.krunner.desktop"."_launch" = "Meta+R";   # Win+R: KRunner, the Windows Run box (rofi removed, task_038)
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

  # rofi is gone (task_038): its command hotkey is cleared, so the Meta+R key is free for KRunner.
  # The entry stays in the list only to remove the old key from the live kglobalshortcutsrc.
  programs.plasma.shortcuts."plasma-manager-commands.desktop"."rofi-run" = [ ];
}
