# Snap Assist: after a window fills one half of the screen, the other half offers the open windows
{ pkgs, ... }:
let
  # the KWin script (metadata.json + contents/ui/main.qml), copied into the share path KWin searches
  snapAssist = pkgs.runCommand "kwin-script-snapassist" { } ''
    mkdir -p $out/share/kwin/scripts/snapassist
    cp -r ${./snap-assist}/. $out/share/kwin/scripts/snapassist/
  '';
in
{
  # turn the script off while parked (task_032: the overlay is not drawn yet); the package stays installed,
  # so it can be switched on again once the overlay works. The plugin key is "<Id>Enabled" (Id = snapassist)
  programs.plasma.configFile.kwinrc.Plugins.snapassistEnabled = false;

  # the script package; KWin finds it in the user profile, like KZones
  home.packages = [ snapAssist ];
}
