# vm-nebula: Hyper-V test VM (Gen 2, Secure Boot off in the VM settings).
# Same desktop as nebula, without NVIDIA and gaming.
{ ... }:
{
  imports = [ ./hardware-configuration.nix ];

  virtualisation.hypervGuest.enable = true;   # Hyper-V drivers, clipboard, resize
  my.nvidia.enable = false;
  my.gaming.enable = false;
  my.desktopServices.enable = false;
  my.autoLogin.enable = false;         # show the login screen, so "Umbriel" can be picked
  services.openssh.enable = true;
  # SPICE guest agent: copy & paste and window resize between host (virt-manager) and VM
  services.spice-vdagentd.enable = true;
  # umbriel as a login session (test): pick "Umbriel" at the login screen instead of Plasma
  programs.umbriel.enable = true;
  # Umbriel config and Noctalia shell (autostarted in the Umbriel session, see modules/home/umbriel.nix)
  home-manager.users.lexo.my.umbriel.enable = true;
  # test remote access with Sunshine (software encoding, no GPU in Hyper-V)
  services.sunshine = { enable = true; capSysAdmin = true; openFirewall = true; };
}
