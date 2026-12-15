# Hyprland (tiling Wayland compositor) as a second session next to Plasma
{ ... }:
{
  # installs the session, portals and polkit agent; shows up in the SDDM session menu
  programs.hyprland.enable = true;
}
