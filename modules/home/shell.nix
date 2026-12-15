# Terminal basics
{
  programs.bash = {
    enable = true;
    initExtra = "fastfetch";   # system info in every new interactive terminal
  };

  # short fastfetch: small NixOS logo + only the essentials
  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        source = "nixos_small";   # built-in small logo; "nixos" = full size
        padding.right = 2;
      };
      display.separator = "  ";
      modules = [
        "title"     # user@host
        "os"
        "kernel"
        "uptime"
        "de"        # Plasma version
        "cpu"
        "gpu"
        "memory"
        "disk"
      ];
    };
  };
  programs.git = {
    enable = true;
    settings.user = {
      name = "alex-f154";
      email = "57093266+alex-f154@users.noreply.github.com";  # GitHub noreply, keeps the real address private
    };
    settings.pull.rebase = true;   # "git pull" never creates merge commits
  };
  programs.gh = {
    enable = true;                         # GitHub CLI, login once with "gh auth login"
    gitCredentialHelper.enable = true;     # git push/pull to GitHub uses the gh login
  };
  programs.micro.enable = true;

  # kitty as main terminal: GPU rendering, images (fastfetch logos), declarative ricing
  programs.kitty = {
    enable = true;
    themeFile = "everforest_dark_medium";   # forest green, fits the Evergreen accent
    font = { name = "JetBrains Mono"; size = 11; };
    settings = {
      background_opacity = "0.92";          # slight see-through
      window_padding_width = 8;
      tab_bar_style = "powerline";          # tabs like Windows Terminal
      confirm_os_window_close = 0;          # close without asking
      enable_audio_bell = false;
    };
    keybindings = {
      "ctrl+t" = "new_tab";                 # Windows Terminal style
      "ctrl+w" = "close_tab";
      "ctrl+c" = "copy_or_interrupt";       # copy if text is selected, else Ctrl+C
      "ctrl+v" = "paste_from_clipboard";
    };
  };

  # make kitty the default terminal in Plasma (Dolphin "Open Terminal", context menus)
  programs.plasma.configFile.kdeglobals.General = {
    TerminalApplication = "kitty";
    TerminalService = "kitty.desktop";
  };   # default editor in all guides
}
