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
  my.gaming.enable = true;           # Steam, Heroic, GameMode on the laptop too
  my.desktopServices.enable = false; # no Sunshine/OpenRGB on the laptop
  my.autoLogin.enable = false;       # laptop can be stolen: login screen stays

  # login autostart: Bitwarden and Trayscale stay on, Discord and Spotify are not started here
  home-manager.users.lexo.my.autostart = {
    vesktop = false;   # no Discord autostart on the laptop
    spotify = false;   # no Spotify autostart on the laptop
  };

  services.fwupd.enable = true;      # BIOS/firmware updates from Lenovo via LVFS

  # Touchpad scrolls like on Windows: content follows the fingers (two-finger swipe down = scroll up)
  home-manager.users.lexo.programs.plasma.input.touchpads = [{
    name = "ETPS/2 Elantech Touchpad";  # from /proc/bus/input/devices
    vendorId = "0002";                  # hex, as reported by the kernel
    productId = "000e";
    naturalScroll = true;
  }];
}
