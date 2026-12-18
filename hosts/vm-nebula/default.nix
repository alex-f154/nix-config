# vm-nebula: Hyper-V test VM (Gen 2, Secure Boot off in the VM settings).
# Same desktop as nebula, without NVIDIA and gaming.
{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  virtualisation.hypervGuest.enable = true;   # Hyper-V drivers, clipboard, resize
  my.nvidia.enable = false;
  my.gaming.enable = false;
  my.desktopServices.enable = false;
  my.autoLogin.enable = true;          # boot straight into the desktop
  services.openssh.enable = true;
  # SPICE guest agent: copy & paste and window resize between host (virt-manager) and VM
  services.spice-vdagentd.enable = true;
  # umbriel as a login session (test): pick "Umbriel" at the login screen instead of Plasma
  programs.umbriel.enable = true;
  # Noctalia shell (panel, launcher) for umbriel; the umbriel config still has to autostart it
  environment.systemPackages = [ pkgs.noctalia ];
  # test remote access with Sunshine (software encoding, no GPU in Hyper-V)
  services.sunshine = { enable = true; capSysAdmin = true; openFirewall = true; };
}
