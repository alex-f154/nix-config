# Lexo's Home Manager entry: same desktop feel on every machine
{
  imports = [ ../../modules/home ];

  home.username = "lexo";
  home.homeDirectory = "/home/lexo";

  my.theme.accent = "#093824";   # Evergreen; change here, then `just switch`

  home.stateVersion = "26.11";   # never change after install
}
