# Virtual camera for the capture card (v4l2loopback), switched on per host with my.captureCard.enable (task_045).
# One reader takes the card; mpv, OBS and Discord read the copy at /dev/video10.
{ config, lib, ... }:
{
  options.my.captureCard.enable = lib.mkEnableOption "virtual camera copy of the capture card (v4l2loopback)";

  config = lib.mkIf config.my.captureCard.enable {
    # kernel module that creates the virtual camera; built for the running kernel
    boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
    boot.kernelModules = [ "v4l2loopback" ];   # load at boot, so the device exists before the first login

    # one device, number 10 (/dev/video10), named "Capture Card" in every app
    # exclusive_caps=1: Discord and other Chromium apps list it as a camera only when it is set
    boot.extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=10 card_label="Capture Card" exclusive_caps=1
    '';
  };
}
