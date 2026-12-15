# Hyprland session: keybindings and layout only, Plasma stays the default session
{ lib, ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;   # use the system package from programs.hyprland (NixOS module)
    settings = {
      "$mod" = "SUPER";   # Windows key
      monitor = [ ",preferred,auto,1" ];   # every monitor at its preferred mode, auto position
      input.kb_layout = "de";   # QWERTZ, same as the system keyboard
      general = {
        gaps_in = 4;          # gap between windows
        gaps_out = 8;         # gap to the screen edges
        border_size = 2;      # window border width
        layout = "dwindle";   # tiling layout (windows split automatically)
      };
      bind = [
        "$mod, Return, exec, kitty"             # terminal (Windows Terminal style)
        "$mod, E, exec, dolphin"                # file manager (Explorer)
        "$mod, L, exec, hyprlock"               # lock screen (Win+L)
        "ALT, F4, killactive"                   # close window (Alt+F4)
        "$mod, F, fullscreen"                   # fullscreen toggle
        "$mod SHIFT, Space, togglefloating"     # switch window between tiled and floating
        "$mod, left, movefocus, l"              # move focus with arrow keys
        "$mod, right, movefocus, r"
        "$mod, up, movefocus, u"
        "$mod, down, movefocus, d"
      ]
      ++ map (i: "$mod, ${toString i}, workspace, ${toString i}") (lib.range 1 5)          # Win+1..5 switch workspace
      ++ map (i: "$mod SHIFT, ${toString i}, movetoworkspace, ${toString i}") (lib.range 1 5);  # Win+Shift+1..5 move window
      bindm = [
        "$mod, mouse:272, movewindow"           # Win + left drag moves a window
        "$mod, mouse:273, resizewindow"         # Win + right drag resizes a window
      ];
      exec-once = [ "waybar" ];   # top bar, started with the session
    };
  };

  programs.hyprlock.enable = true;   # lock screen used by the Win+L binding
  programs.waybar.enable = true;     # status bar with the default config
}
