# solar: ThinkPad E15 Gen 3 (AMD Ryzen, Radeon iGPU), 512 GB SSD shared with Windows.
# NixOS replaces the old Arch partitions; Windows stays untouched.
{ inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    # no E15 AMD module in nixos-hardware, so combine the generic ones
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad   # TrackPoint, thinkpad_acpi
    inputs.nixos-hardware.nixosModules.common-cpu-amd
    inputs.nixos-hardware.nixosModules.common-cpu-amd-pstate  # better battery life
    inputs.nixos-hardware.nixosModules.common-gpu-amd
    inputs.nixos-hardware.nixosModules.common-pc-laptop
    inputs.nixos-hardware.nixosModules.common-pc-laptop-ssd
  ];

  boot.kernelParams = [ "acpi_backlight=native" ];  # brightness keys via thinkpad_acpi (same as E15 Intel)

  my.nvidia.enable = false;          # AMD iGPU only
  my.gaming.enable = false;          # flip to true if Steam is wanted on the laptop
  my.desktopServices.enable = false; # no Sunshine/OpenRGB on the laptop
  my.autoLogin.enable = false;       # laptop can be stolen: login screen stays

  services.fwupd.enable = true;      # BIOS/firmware updates from Lenovo via LVFS
}
