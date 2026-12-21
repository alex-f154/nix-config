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
  # turn the script on; the plugin key is "<Id>Enabled" (Id = snapassist in metadata.json)
  programs.plasma.configFile.kwinrc.Plugins.snapassistEnabled = true;

  # the script package; KWin finds it in the user profile, like KZones
  home.packages = [ snapAssist ];
}
