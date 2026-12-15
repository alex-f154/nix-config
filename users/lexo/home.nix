# Lexo's Home Manager entry: same desktop feel on every machine
{
  imports = [ ../../modules/home ];

  home.username = "lexo";
  home.homeDirectory = "/home/lexo";

  my.theme.accent = "#093824";   # Evergreen; change here, then `just switch`

  home.file.".face.icon".source = ../../assets/avatar/lexo.jpg;  # profile picture for KDE apps that read ~/.face.icon

  home.stateVersion = "26.11";   # never change after install
}
