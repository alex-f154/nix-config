# Windows shortcuts. Plasma already has: Meta, Alt+Tab, Meta+Arrows, Meta+E, Meta+L,
# Meta+D, Meta+Shift+S, Meta+V, Meta+. -> only the missing ones are added here.
{
  programs.plasma.shortcuts = {
    "services/org.kde.krunner.desktop"."_launch" = [ "Alt+Space" "Meta+R" ];  # Win+R
    "services/systemsettings.desktop"."_launch" = "Meta+I";                    # Win+I
    "services/io.missioncenter.MissionCenter.desktop"."_launch" = "Ctrl+Shift+Esc";  # task manager
    "services/org.kde.konsole.desktop"."_launch" = [ ];                        # free Ctrl+Alt+T
    "services/kitty.desktop"."_launch" = "Ctrl+Alt+T";                         # terminal
  };
}
