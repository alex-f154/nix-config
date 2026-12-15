# Programs from the Windows inventory (GUI first)
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # system tools (Task Manager, Event Viewer, Everything)
    mission-center
    kdePackages.ksystemlog
    fsearch
    qpwgraph
    # files and text (Explorer is Dolphin, already in Plasma)
    kdePackages.kate
    kdePackages.ark
    filezilla
    # internet and communication
    firefox
    vesktop #discord
    bitwarden-desktop
    nextcloud-client
    trayscale
    proton-vpn
    # office and notes
    obsidian
    # media and creative 
    obs-studio
    handbrake
    vlc
    spotify
    # devices and streaming
    streamcontroller #streamdeck
    uxplay #airplay
    rpi-imager
    # dev and CLI tools
    vscode
    termius
    git
    yt-dlp
    fastfetch
    qbittorrent
    # remote desktop client (connects to Sunshine on other machines)
    moonlight-qt
    # AI coding agent (rice and edit this repo with Claude)
    claude-code
  ];
}
