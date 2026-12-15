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
  programs.micro.enable = true;   # default editor in all guides
}
