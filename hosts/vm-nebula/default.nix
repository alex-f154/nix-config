# vm-nebula: Hyper-V test VM (Gen 2, Secure Boot off in the VM settings).
# Same desktop as nebula, without NVIDIA and gaming.
{
  imports = [ ./hardware-configuration.nix ];

  virtualisation.hypervGuest.enable = true;   # Hyper-V drivers, clipboard, resize
  my.nvidia.enable = false;
  my.gaming.enable = false;
  my.desktopServices.enable = false;
  services.openssh.enable = true;
}
