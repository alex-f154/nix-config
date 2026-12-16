# Guest account for visitors: own home folder and settings, no sudo, no access to lexo's files
{ ... }:
{
  users.users.gast = {
    isNormalUser = true;      # regular login account with its own home folder (/home/gast)
    description = "Gast";     # name shown on the login screen
    # no extraGroups: not in "wheel", so no sudo and no admin rights
    # no password here (secrets stay out of the repo): set it on the machine with `sudo passwd gast`
  };
}
