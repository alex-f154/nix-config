# Steam, Proton and gaming helpers, switched on per host with my.gaming.enable
{ config, lib, pkgs, ... }:
{
  options.my.gaming.enable = lib.mkEnableOption "gaming setup";

  config = lib.mkIf config.my.gaming.enable {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];  # extra Proton version selectable in Steam
    };
    programs.gamemode.enable = true;                 # performance mode while playing
    programs.gpu-screen-recorder.enable = true;      # replay buffer, replaces Medal / Instant Replay
    hardware.steam-hardware.enable = true;           # controller udev rules (DualSense etc.)

    environment.systemPackages = with pkgs; [
      mangohud      # FPS overlay (Afterburner)
      heroic        # Epic + GOG
      lutris        # EA app, other launchers
      pcsx2         # PS2 emulator
      chiaki-ng     # PS remote play
    ];
  };
}
