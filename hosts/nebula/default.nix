# nebula: main PC (Ryzen 7 5700X, RTX 4070, 64 GB, ASRock B550M Pro4)
# NixOS on the Samsung 256 GB NVMe, Windows stays on the WD SN770.
{ inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    inputs.prism.nixosModules.default  # adds services.prism-link; imported here, so the other hosts do not need Prism
  ];

  my.nvidia.enable = true;
  my.gaming.enable = true;
  my.desktopServices.enable = true;
  my.autoLogin.enable = true;          # boot straight into the desktop
  my.virtualisation.enable = true;     # virt-manager instead of Hyper-V
  my.captureCard.enable = true;        # virtual camera /dev/video10 for the capture card (OBS, Discord, mpv) (task_045)

  # Shows this PC's Claude sessions in Prism on zenith (task_053). User service: runs from login to logout.
  # The token is not in this repo: it is read from ~/.config/prism/token.
  services.prism-link = {
    enable = true;
    url = "https://zenith.tail637436.ts.net:8446";            # Prism on zenith, reachable over Tailscale only
    claudeHomes = "main=~/.claude,work=~/.claude-work";       # both Claude accounts; "main" must match the name on zenith
  };

  # Wake-on-LAN on the onboard Realtek NIC (r8169). Linux leaves WoL off by default,
  # Windows' Realtek driver turned it on, so WoL only worked after a Windows shutdown.
  networking.interfaces.enp5s0.wakeOnLan.enable = true;  # udev .link: WakeOnLan=magic on every boot
  networking.networkmanager.settings.connection."ethernet.wake-on-lan" = "magic";  # NM must not reset it

  # Windows data disk (D:, NTFS HDD), read/write via the kernel ntfs3 driver
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-label/2TB\\x20Data";
    fsType = "ntfs3";
    options = [ "nofail" "uid=1000" "gid=100" "windows_names" ];  # no boot failure if missing
  };

  # Monitors: iiyama 1440p 240 Hz (main, DP-3) + MSI 1080x1920 portrait (DP-2, left of the main).
  # Arrange them once in System Settings > Display; Plasma remembers it.
  # The fixed spots below assume this layout: portrait monitor at 0,0, split into halves.
  # animated Nebula planet in every new Kitty terminal (other hosts get plain fastfetch)
  home-manager.users.lexo.my.nebulaFetch.enable = true;

  # RustDesk runs at login, so nebula can be reached for remote access (task_059)
  home-manager.users.lexo.my.autostart.rustdesk = true;

  home-manager.users.lexo.my.fixedWindows = {
    # portrait monitor: 1920 px high, the second taskbar (plasma-layout.nix, height 32) takes the top 32 px,
    # so the two halves are 944 px each: top one from y 32, bottom one from y 976 (task_056)
    Sonora = { wmclass = "(?i)sonora"; x = 0; y = 32;  width = 1080; height = 944; };   # top half under the taskbar (Sonora replaces Spotify)
    Vesktop = { wmclass = "(?i)vesktop"; x = 0; y = 976; width = 1080; height = 944; };   # bottom half, down to the bottom edge
    # Firefox: minimized on the main monitor (DP-3, top-left corner at 1080,339). Every Firefox window opens
    # there minimized, also new ones; no size, so the remembered size stays. Re-check the spot if the monitors move.
    Firefox = { wmclass = "(?i)firefox"; x = 1080; y = 339; minimized = true; };
  };

  # Capture card's audio clock must not drive the graph: it had priority 2109 vs the onboard output's 1009,
  # so the output followed the card and got resyncs (stutter, wrong pitch; task_023). Lower priority for the card
  # (500): the output drives and the card's stream is resampled into it. Only the capture card (MACROSILICON C8) is matched.
  services.pipewire.wireplumber.extraConfig."52-nebula-capture-card-clock" = {
    "monitor.alsa.rules" = [
      {
        matches = [{ "node.name" = "~alsa_input.usb-MACROSILICON_C8.*"; }];
        actions.update-props = {
          "priority.driver" = "500";     # string, like the other rules here
          # more buffer on the card: its clock drifts against the PC, and the small default headroom made it resync
          # about 10 times per minute (clicks, wrong pitch). 2048 frames = about 43 ms more latency; 0 resyncs in 2 min test.
          "api.alsa.headroom" = "2048";
        };
      }
    ];
  };

  # Friendly names for audio devices (shown in the Plasma volume applet).
  # Matched by PipeWire node name / card name, so they only apply on this PC.
  services.pipewire.wireplumber.extraConfig."51-nebula-audio-names" = {
    "monitor.alsa.rules" = [
      {
        # Onboard Realtek ALC1220 analog output (3.5 mm jack, AUX) -> Edifier M60 speakers
        matches = [{ "node.name" = "alsa_output.pci-0000_08_00.4.analog-stereo"; }];
        actions.update-props."node.description" = "Edifier M60";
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
