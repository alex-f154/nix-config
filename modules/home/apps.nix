# Programs from the Windows inventory (GUI first)
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Win+R run prompt (KRunner is off, see shortcuts.nix)
    rofi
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
    vesktop # discord
    zapfast # fast native WhatsApp client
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
    streamcontroller # streamdeck
    uxplay # airplay
    rpi-imager
    # dev and CLI tool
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
    # Claude Desktop app (chat, Cowork, Claude Code GUI); own package from the official .deb
    (callPackage ../../pkgs/claude-desktop.nix { })
  ];

  # second Claude Code account: own config dir, so its login stays separate
  # first start: run "claude-work" and use /login once
  programs.bash.shellAliases.claude-work = "CLAUDE_CONFIG_DIR=$HOME/.claude-work claude";
}
