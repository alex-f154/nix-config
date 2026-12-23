# Mic chain like Voicemeeter: noise reduction, gate, compressor, limiter.
# The preset was built in the EasyEffects GUI and exported to easyeffects/mic.json.
{ lib, pkgs, ... }:
{
  services.easyeffects = {
    enable = true;                 # runs in the background, tray icon
    preset = { input = "mic"; };   # load the input preset on start (output unchanged)
  };

  # The exported preset, installed where EasyEffects looks for input presets.
  xdg.dataFile."easyeffects/input/mic.json".source = ./easyeffects/mic.json;

  # Only the systemd unit above starts EasyEffects. Its own "Autostart on login"
  # adds a second .desktop autostart that races the unit at login (both exit, task_028).
  programs.plasma.configFile."easyeffects/db/easyeffectsrc".Window.autostartOnLogin = false;

  # Make the EasyEffects output the default microphone once EasyEffects is up.
  systemd.user.services.easyeffects-default-source = {
    Unit = {
      Description = "Set EasyEffects source as default microphone";
      After = [ "easyeffects.service" ];   # run after EasyEffects has started
      PartOf = [ "easyeffects.service" ];  # re-run when EasyEffects restarts
    };
    Service = {
      Type = "oneshot";            # run once per EasyEffects start
      RemainAfterExit = true;
      ExecStart = "${pkgs.pipewire}/bin/pw-metadata -n default 0 default.configured.audio.source '{\"name\":\"easyeffects_source\"}' Spa:String:JSON";
    };
    # Pulled in by EasyEffects, not by graphical-session.target: that caused an ordering cycle.
    Install.WantedBy = [ "easyeffects.service" ];
  };

  # Discord's Go Live audio (Vesktop, venmic) must skip virtual PipeWire nodes. Otherwise the
  # processed mic (easyeffects_source) goes into the stream and listeners hear the mic twice (task_049).
  # Vesktop keeps its other settings in settings.json, so only audio.ignoreVirtual is set here.
  # Skipped when the file does not exist yet: Vesktop creates it on its first start, the next switch sets the key.
  home.activation.vesktopIgnoreVirtual = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    vesktopSettings="$HOME/.config/vesktop/settings.json"
    if [ -f "$vesktopSettings" ] && ! ${pkgs.jq}/bin/jq -e '.audio.ignoreVirtual == true' "$vesktopSettings" >/dev/null 2>&1; then
      ${pkgs.jq}/bin/jq '.audio.ignoreVirtual = true' "$vesktopSettings" > "$vesktopSettings.tmp" \
        && mv "$vesktopSettings.tmp" "$vesktopSettings"
    fi
  '';
}
