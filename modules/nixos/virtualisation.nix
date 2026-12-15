# Virtual machines like Hyper-V: KVM/QEMU + libvirt, managed with virt-manager (GUI)
{ config, lib, ... }:
{
  options.my.virtualisation.enable = lib.mkEnableOption "KVM/libvirt virtual machines";

  config = lib.mkIf config.my.virtualisation.enable {
    virtualisation.libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;                   # virtual TPM, needed for Windows 11 guests
    };
    virtualisation.spiceUSBRedirection.enable = true;  # pass USB sticks into VMs
    programs.virt-manager.enable = true;          # "Hyper-V Manager"
    users.users.lexo.extraGroups = [ "libvirtd" ]; # manage VMs without sudo
  };
}
