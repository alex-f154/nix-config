# Stage 1: test VM `vm-nebula` on Hyper-V

Goal: test desktop, shortcuts, theme and apps without touching the real machine.
Limit: NVIDIA, gaming and performance cannot be tested in the VM.

## 1. Download the ISO

Get the NixOS 26.11 "Graphical ISO image" (Plasma) from https://nixos.org/download/ into `Downloads`.
Adjust the file name below if it differs.

## 2. Create the VM

Run in PowerShell as Administrator on Windows:

```powershell
# path to the downloaded ISO (adjust file name)
$iso = "$env:USERPROFILE\Downloads\nixos-graphical-26.11-x86_64-linux.iso"
# Gen 2 = UEFI like the real PC; 64 GB virtual disk on C:
New-VM -Name vm-nebula -Generation 2 -MemoryStartupBytes 8GB -NewVHDPath "C:\HyperV\vm-nebula.vhdx" -NewVHDSizeBytes 64GB -SwitchName "Default Switch"
Set-VMProcessor vm-nebula -Count 4                       # 4 of 16 threads
Set-VMMemory vm-nebula -DynamicMemoryEnabled $false      # fixed RAM, fewer surprises
Set-VMFirmware vm-nebula -EnableSecureBoot Off           # NixOS ISO is not signed
Add-VMDvdDrive vm-nebula -Path $iso                      # attach installer
Set-VMFirmware vm-nebula -FirstBootDevice (Get-VMDvdDrive vm-nebula)
Start-VM vm-nebula; vmconnect localhost vm-nebula        # start and open the window
```

Undo: `Remove-VM vm-nebula -Force`, then delete `C:\HyperV\vm-nebula.vhdx`.

## 3. Partition the virtual disk (VM disk only, harmless)

Open Konsole in the live system:

```bash
# GPT with 1 GiB EFI partition + rest for NixOS; labels match hardware-configuration.nix
sudo parted /dev/sda -- mklabel gpt
sudo parted /dev/sda -- mkpart ESP fat32 1MiB 1GiB
sudo parted /dev/sda -- set 1 esp on
sudo parted /dev/sda -- mkpart root ext4 1GiB 100%
sudo mkfs.fat -F 32 -n BOOT /dev/sda1
sudo mkfs.ext4 -L nixos /dev/sda2
# mount target
sudo mount /dev/disk/by-label/nixos /mnt
sudo mkdir -p /mnt/boot && sudo mount -o umask=077 /dev/disk/by-label/BOOT /mnt/boot
```

## 4. Clone and install

```bash
# log in to GitHub (private repo), then clone into the future home folder
nix --extra-experimental-features 'nix-command flakes' run nixpkgs#gh -- auth login
sudo mkdir -p /mnt/home/lexo && sudo chown nixos /mnt/home/lexo
nix --extra-experimental-features 'nix-command flakes' run nixpkgs#gh -- repo clone alex-f154/nixos-desktop /mnt/home/lexo/nixos-desktop
cd /mnt/home/lexo/nixos-desktop
# replace the placeholder with the real hardware scan of this VM
sudo nixos-generate-config --root /mnt --show-hardware-config > hosts/vm-nebula/hardware-configuration.nix
git add -A
# install (asks for the root password at the end)
sudo nixos-install --flake .#vm-nebula
# password for lexo, and give him his home folder
sudo nixos-enter --root /mnt -c 'passwd lexo'
sudo nixos-enter --root /mnt -c 'chown -R lexo:users /home/lexo'
```

Then remove the DVD drive in Hyper-V and reboot.

## 5. After the first login

```bash
just switch          # applies Home Manager + plasma-manager again
git add -A && git commit -m "vm-nebula: real hardware config, flake.lock" && git push
```

## Checklist

- [ ] Panel at the top, start menu on the Meta key, Evergreen accent
- [ ] Meta+E, Meta+L, Meta+R, Meta+I, Ctrl+Shift+Esc, Meta+Shift+S, Meta+V
- [ ] Window snapping with Meta+Arrow keys
- [ ] Flatpaks installed (Sober, Vinegar, ArtCraft)
- [ ] Note anything that does not feel like Windows
