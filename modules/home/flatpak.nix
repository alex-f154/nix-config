# Apps that only exist as Flatpak, installed declaratively by nix-flatpak
{
  services.flatpak = {
    remotes = [
      { name = "flathub"; location = "https://dl.flathub.org/repo/flathub.flatpakrepo"; }
      { name = "artcraft-oci"; location = "https://getartcraft.com/artcraft-oci.flatpakrepo"; }  # ArtCraft's own repo
      { name = "sonora"; location = "https://sonorahq.github.io/sonora/sonora.flatpakrepo"; }  # Sonora's own repo (not on Flathub); the .flatpakrepo carries its GPG key
    ];
    packages = [
      "org.vinegarhq.Sober"     # Roblox player (unofficial, runs the Android client)
      "org.vinegarhq.Vinegar"   # Roblox Studio via Wine
      "com.rustdesk.RustDesk"   # remote desktop; nixpkgs build fails on 26.11, no binary cache
      "net.lutris.Lutris"       # EA app and other launchers; not in the binary cache on 26.11
      "com.core447.StreamController"  # Stream Deck app; the nixpkgs build ships a too old StreamDeck library and crashes
      { appId = "ai.storyteller.artcraft-launcher"; origin = "artcraft-oci"; }  # ArtCraft Launcher
      { appId = "io.github.nolight132.sonora"; origin = "sonora"; }  # Sonora music player (Spotify, Subsonic, local files)
    ];
    update.auto = { enable = true; onCalendar = "weekly"; };  # keep Flatpaks fresh
  };
}
