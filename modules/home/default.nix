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
    ./luciole.nix        # file manager like Explorer (replaces Dolphin)
    ./autostart.nix      # apps that start at login
    ./window-rules.nix   # windows reopen at the position they were closed
    ./snap-assist.nix    # after a half-tile, offer the open windows for the other half (task_032)
    ./nebula-fetch.nix   # nebula-fetch: fastfetch with a spinning ASCII planet (task_021)
    ./capture-card.nix   # capture card picture + audio, launcher (task_023)
    ./umbriel.nix        # Umbriel session + Noctalia shell, vm-nebula only (task_025)
  ];
}
