# Voice dictation, system side: lets the user session press keys (Ctrl+Shift+V) on its behalf
{ ... }:
{
  # ydotoold: background daemon that injects key presses into whatever window has focus
  programs.ydotool.enable = true;

  # lets lexo talk to the daemon without sudo; takes effect after the next login
  users.users.lexo.extraGroups = [ "ydotool" ];
}
