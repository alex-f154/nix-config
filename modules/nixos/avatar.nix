# Profile picture for lexo: shown on the SDDM login screen, the lock screen and in the start menu
{ pkgs, ... }:
let
  avatar = "${../../assets/avatar/lexo.jpg}";  # copy the image into its own store path
  # AccountsService entry that points SDDM / Plasma to the icon
  userFile = pkgs.writeText "accountsservice-lexo" ''
    [User]
    Icon=/var/lib/AccountsService/icons/lexo
    SystemAccount=false
  '';
in
{
  systemd.tmpfiles.rules = [
    "d  /var/lib/AccountsService/icons 0775 root root -"      # make sure the folders exist
    "d  /var/lib/AccountsService/users 0700 root root -"
    "C+ /var/lib/AccountsService/icons/lexo - - - - ${avatar}"   # re-copy the picture on every boot/switch
    "C+ /var/lib/AccountsService/users/lexo - - - - ${userFile}" # re-copy the user entry
  ];
}
