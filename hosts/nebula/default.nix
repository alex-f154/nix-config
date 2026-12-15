# nebula: main PC (Ryzen 7 5700X, RTX 4070, 64 GB, ASRock B550M Pro4)
# NixOS on the Samsung 256 GB NVMe, Windows stays on the WD SN770.
{
  imports = [ ./hardware-configuration.nix ];

  my.nvidia.enable = true;
  my.gaming.enable = true;
  my.desktopServices.enable = true;
  my.autoLogin.enable = true;          # boot straight into the desktop
  my.virtualisation.enable = true;     # virt-manager instead of Hyper-V

  # Windows data disk (D:, NTFS HDD), read/write via the kernel ntfs3 driver
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-label/2TB\\x20Data";
    fsType = "ntfs3";
    options = [ "nofail" "uid=1000" "gid=100" "windows_names" ];  # no boot failure if missing
  };

  # Monitors: iiyama 1440p 240 Hz (main) + MSI 1080x1920 portrait.
  # Arrange them once in System Settings > Display; Plasma remembers it.

  # Friendly names for audio devices (shown in the Plasma volume applet).
  # Matched by PipeWire node name / card name, so they only apply on this PC.
  services.pipewire.wireplumber.extraConfig."51-nebula-audio-names" = {
    "monitor.alsa.rules" = [
      {
        # Onboard Realtek ALC1220 analog output (3.5 mm jack) -> Logitech speakers
        matches = [{ "node.name" = "alsa_output.pci-0000_08_00.4.analog-stereo"; }];
        actions.update-props."node.description" = "Z207";
      }
      {
        # C-Media USB sound card (output and input) -> IEM
        matches = [{ "alsa.card_name" = "USB Advanced Audio Device"; }];
        actions.update-props."node.description" = "IEM";
      }
      {
        # NVIDIA GPU audio (HDMI/DP to the monitors): hide the card and its outputs, we never use them.
        # Values must be strings: WirePlumber parses them as "true", not as a Nix boolean.
        matches = [{ "alsa.card_name" = "HDA NVidia"; }];
        actions.update-props = {
          "device.disabled" = "true";
          "node.disabled" = "true";
        };
      }
    ];
  };
}
