# Programs from the Windows inventory (GUI first)
{ pkgs, lib, inputs, ... }:
let
  # Claude Code from nixpkgs-unstable: the stable release is behind the npm version (flake.nix)
  # allowUnfree only for this package (Claude Code is unfree); the rest of the unstable set is not used
  # The version comes from pkgs/claude-code-manifest.json (official release manifest: version and checksums),
  # because nixpkgs-unstable lags behind the releases. Update:
  #   curl -fsSL https://downloads.claude.ai/claude-code-releases/$(curl -fsSL https://downloads.claude.ai/claude-code-releases/latest)/manifest.zst.json -o pkgs/claude-code-manifest.json
  claudeCode = (import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfreePredicate = p: lib.getName p == "claude-code";
  }).claude-code.override {
    # release manifest of the pinned version; replaces the one shipped in nixpkgs
    manifest = lib.importJSON ../../pkgs/claude-code-manifest.json;
  };
  # file types that opened with VLC / micro before Home Manager took over ~/.config/mimeapps.list (text now opens in Kate)
  # audio also goes to Dragon Player; VLC was removed
  audioTypes = [
    "audio/aac" "audio/mp4" "audio/mpeg" "audio/mpegurl" "audio/ogg" "audio/vnd.rn-realaudio"
    "audio/vorbis" "audio/x-flac" "audio/x-mp3" "audio/x-mpegurl" "audio/x-ms-wma" "audio/x-musepack"
    "audio/x-oggflac" "audio/x-pn-realaudio" "audio/x-scpls" "audio/x-speex" "audio/x-vorbis"
    "audio/x-vorbis+ogg" "audio/x-wav"
  ];
  # video goes to Dragon Player (KDE); VLC was removed because its window froze on this NVIDIA setup
  videoTypes = [
    "application/x-matroska"
    "video/3gp" "video/3gpp" "video/3gpp2" "video/avi" "video/divx" "video/dv" "video/fli" "video/flv"
    "video/mp2t" "video/mp4" "video/mp4v-es" "video/mpeg" "video/msvideo" "video/ogg" "video/quicktime"
    "video/vnd.divx" "video/vnd.mpegurl" "video/vnd.rn-realvideo" "video/webm" "video/x-avi"
    "video/x-flv" "video/x-m4v" "video/x-matroska" "video/x-mpeg2" "video/x-ms-asf" "video/x-ms-wmv"
    "video/x-ms-wmx" "video/x-msvideo" "video/x-ogm" "video/x-ogm+ogg" "video/x-theora" "video/x-theora+ogg"
  ];
  # text files open in Kate (GUI); micro stays the terminal $EDITOR
  textTypes = [
    "application/json" "application/x-docbook+xml" "application/x-yaml"
    "text/markdown" "text/plain" "text/x-cmake"
  ];
in
{
  home.packages = with pkgs; [
    # system tools (Task Manager, Event Viewer, Everything)
    mission-center
    kdePackages.ksystemlog
    fsearch
    qpwgraph
    # files and text (Explorer is Luciole, see luciole.nix)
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
    kdePackages.dragon # video and audio player (KDE), default for media files
    spotify
    # devices and streaming
    # StreamController is the Flatpak (modules/home/flatpak.nix): the nixpkgs build grabs the deck over libusb and crashes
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
    # RustDesk: remote desktop viewer and host (TeamViewer-like); nebula is reached over Tailscale (task_059)
    rustdesk-flutter
    # AI coding agent (rice and edit this repo with Claude)
    claudeCode
    # Claude Desktop app (chat, Cowork, Claude Code GUI); own package from the official .deb
    (callPackage ../../pkgs/claude-desktop.nix { })
  ];

  # default apps for file types and URL schemes, same as the old mimeapps.list.
  # The old file listed each one in [Added Associations] and [Default Applications]; both get the same set here
  xdg.mimeApps = let
    handlers =
      lib.genAttrs (videoTypes ++ audioTypes) (_: "org.kde.dragonplayer.desktop")
      // lib.genAttrs textTypes (_: "org.kde.kate.desktop")
      // {
        "x-scheme-handler/bitwarden" = "bitwarden.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
        "x-scheme-handler/discord" = "vesktop.desktop";
        "x-scheme-handler/ssh" = [ "kitty-open.desktop" "Termius.desktop" ];
        "x-scheme-handler/termius" = "Termius.desktop";
      };
  in {
    associations.added = handlers;
    defaultApplications = handlers;
  };
  # the old hand-written mimeapps.list is a plain file; overwrite it without a backup (its content is the same as the old backup)
  xdg.configFile."mimeapps.list".force = true;

  # Kate starts with an empty untitled document instead of the welcome page (task_054)
  programs.plasma.configFile.katerc.General."Show welcome view for new window" = false;   # key as in Kate's source, not the checkbox name

  # second Claude Code account: own config dir, so its login stays separate
  # first start: run "claude-work" and use /login once
  programs.bash.shellAliases.claude-work = "CLAUDE_CONFIG_DIR=$HOME/.claude-work claude";
}
