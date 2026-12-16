# Shared user modules
{
  imports = [
    ./theme.nix          # look: colors, icons, wallpaper (free to rice)
    ./plasma-layout.nix  # behaviour: panel at the top, widgets (fixed)
    ./shortcuts.nix      # Windows key shortcuts
    ./dictation.nix      # Meta+H voice dictation (offline Whisper)
    ./audio.nix          # mic chain (replaces Voicemeeter)
    ./apps.nix           # programs from the Windows inventory
    ./flatpak.nix        # apps only available as Flatpak
    ./shell.nix          # terminal basics
    ./power.nix          # sleep, screen, power button
    ./windows-boot.nix   # start menu entry: restart once into Windows
    ./dolphin.nix        # file manager like Explorer
    ./autostart.nix      # apps that start at login
    ./window-rules.nix   # windows reopen at the position they were closed
  ];
}
