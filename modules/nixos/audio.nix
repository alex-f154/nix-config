# PipeWire audio; the mic chain (former Voicemeeter) lives in EasyEffects (home/audio.nix)
{
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;   # realtime priority for audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;     # old games
    pulse.enable = true;          # apps that speak PulseAudio
  };
}
