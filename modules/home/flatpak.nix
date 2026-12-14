# Apps that only exist as Flatpak, installed declaratively by nix-flatpak
{
  services.flatpak = {
    remotes = [
      { name = "flathub"; location = "https://dl.flathub.org/repo/flathub.flatpakrepo"; }
      { name = "artcraft-oci"; location = "https://getartcraft.com/artcraft-oci.flatpakrepo"; }  # ArtCraft's own repo
    ];
    packages = [
      "org.vinegarhq.Sober"     # Roblox player (unofficial, runs the Android client)
      "org.vinegarhq.Vinegar"   # Roblox Studio via Wine
      { appId = "ai.storyteller.artcraft-launcher"; origin = "artcraft-oci"; }  # ArtCraft Launcher
    ];
    update.auto = { enable = true; onCalendar = "weekly"; };  # keep Flatpaks fresh
  };
}
