# Mic chain like Voicemeeter: noise reduction, gate, compressor, limiter.
# The preset was built in the EasyEffects GUI and exported to easyeffects/mic.json.
{ pkgs, ... }:
{
  services.easyeffects = {
    enable = true;                 # runs in the background, tray icon
    preset = { input = "mic"; };   # load the input preset on start (output unchanged)
  };

  # The exported preset, installed where EasyEffects looks for input presets.
  xdg.dataFile."easyeffects/input/mic.json".source = ./easyeffects/mic.json;

  # Make the EasyEffects output the default microphone once EasyEffects is up.
  systemd.user.services.easyeffects-default-source = {
    Unit = {
      Description = "Set EasyEffects source as default microphone";
      After = [ "easyeffects.service" ];
      Wants = [ "easyeffects.service" ];
    };
    Service = {
      Type = "oneshot";            # run once per login
      RemainAfterExit = true;
      ExecStart = "${pkgs.pipewire}/bin/pw-metadata -n default 0 default.configured.audio.source '{\"name\":\"easyeffects_source\"}' Spa:String:JSON";
    };
    Install.WantedBy = [ "graphical-session.target" ];  # start with the desktop session
  };
}
