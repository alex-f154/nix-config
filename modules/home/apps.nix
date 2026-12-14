# Programs from the Windows inventory (GUI first)
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # system tools (Task-Manager, Ereignisanzeige, Everything)
    mission-center kdePackages.ksystemlog fsearch qpwgraph
    # files and text (Explorer is Dolphin, already in Plasma)
    kdePackages.kate kdePackages.ark filezilla
    # internet and communication
    firefox microsoft-edge vesktop bitwarden-desktop nextcloud-client trayscale proton-vpn rustdesk
    # office and notes
    obsidian onlyoffice-desktopeditors
    # media and creative (Photoshop, Premiere, Paint)
    krita gimp kdePackages.kdenlive kdePackages.kolourpaint blender obs-studio handbrake vlc spotify
    # devices and streaming
    streamcontroller uxplay rpi-imager
    # dev and CLI tools
    vscode termius git nodejs deno yt-dlp ffmpeg fastfetch qbittorrent
  ];
}
