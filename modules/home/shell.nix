# Terminal basics
{
  programs.bash.enable = true;
  programs.git = {
    enable = true;
    settings.user = {
      name = "alex-f154";
      email = "57093266+alex-f154@users.noreply.github.com";  # GitHub noreply, keeps the real address private
    };
    settings.pull.rebase = true;   # "git pull" never creates merge commits
  };
  programs.micro.enable = true;   # default editor in all guides
}
