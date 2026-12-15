# PipeWire audio; the mic chain (former Voicemeeter) lives in EasyEffects (home/audio.nix)
{
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;   # realtime priority for audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;     # old games
    pulse.enable = true;          # apps that speak PulseAudio

    # Do not switch the audio output when a device (Bluetooth headset, USB) connects.
    wireplumber.extraScripts."custom/sticky-default-sink.lua" =
      builtins.readFile ./sticky-default-sink.lua;  # pins the output in use as default
    wireplumber.extraConfig."52-sticky-default-sink" = {
      "wireplumber.components" = [{                 # register the script as a component
        name = "custom/sticky-default-sink.lua";
        type = "script/lua";
        provides = "custom.sticky-default-sink";
      }];
      "wireplumber.profiles".main."custom.sticky-default-sink" = "required";  # load it in the default profile
    };
  };
}
