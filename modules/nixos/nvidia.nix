# NVIDIA driver, switched on per host with my.nvidia.enable
{ config, lib, ... }:
{
  options.my.nvidia.enable = lib.mkEnableOption "NVIDIA GPU driver";

  config = lib.mkIf config.my.nvidia.enable {
    hardware.graphics.enable = true;               # OpenGL / Vulkan
    hardware.graphics.enable32Bit = true;          # needed by Steam / Proton
    services.xserver.videoDrivers = [ "nvidia" ];  # also selects the driver on Wayland
    hardware.nvidia = {
      open = true;                                 # open kernel modules, recommended for RTX 40xx
      modesetting.enable = true;                   # required for Wayland
      powerManagement.enable = true;               # clean suspend / resume
      nvidiaSettings = true;                       # GUI like the "NVIDIA Control Panel"
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
    # Off: the NVIDIA VA-API driver hung on hardware-decoded video in Dragon Player (picture frozen, then crash, task_055).
    # Video is decoded on the CPU instead. The GPU still does the rendering and Sunshine's encoding.
    hardware.nvidia.videoAcceleration = false;
  };
}
