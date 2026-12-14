# Etappe 1: Test-VM `vm-nebula` unter Hyper-V

Ziel: Desktop, Kürzel, Theme und Programme testen, ohne den echten Rechner anzufassen.
Grenze: NVIDIA, Gaming und Leistung lassen sich in der VM nicht testen.

## 1. ISO laden

NixOS 26.11 „Graphical ISO image“ (Plasma) von https://nixos.org/download/ nach `Downloads` laden.
Dateiname unten anpassen (ZU PRÜFEN).

## 2. VM anlegen

[PowerShell (Admin) auf LEXO-PV (Windows)]

```powershell
# path to the downloaded ISO (adjust file name)
$iso = "$env:USERPROFILE\Downloads\nixos-graphical-26.11-x86_64-linux.iso"
# Gen 2 = UEFI, like the real PC; 64 GB virtual disk on C:
New-VM -Name vm-nebula -Generation 2 -MemoryStartupBytes 8GB -NewVHDPath "C:\HyperV\vm-nebula.vhdx" -NewVHDSizeBytes 64GB -SwitchName "Default Switch"
Set-VMProcessor vm-nebula -Count 4                       # 4 of 16 threads
Set-VMMemory vm-nebula -DynamicMemoryEnabled $false      # fixed RAM, fewer surprises
Set-VMFirmware vm-nebula -EnableSecureBoot Off           # NixOS ISO is not signed
Add-VMDvdDrive vm-nebula -Path $iso                      # attach installer
Set-VMFirmware vm-nebula -FirstBootDevice (Get-VMDvdDrive vm-nebula)
Start-VM vm-nebula; vmconnect localhost vm-nebula        # start and open the window
```

Rückweg: `Remove-VM vm-nebula -Force` und `C:\HyperV\vm-nebula.vhdx` löschen.

## 3. Virtuelle Platte einrichten (nur die VM-Platte, ungefährlich)

Im Live-System Konsole öffnen.

[nixos@nixos:~]$

```bash
# GPT with 1 GiB EFI partition + rest for NixOS, labels match hardware-configuration.nix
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

## 4. Repo holen und installieren

[nixos@nixos:~]$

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
# password for lexo
sudo nixos-enter --root /mnt -c 'passwd lexo'
sudo nixos-enter --root /mnt -c 'chown -R lexo:users /home/lexo'
```

Danach in Hyper-V das DVD-Laufwerk entfernen und neu starten.

## 5. Nach dem ersten Login

[lexo@vm-nebula:~/nixos-desktop]$

```bash
just switch          # applies Home Manager + plasma-manager again
git add -A && git commit -m "vm-nebula: real hardware config, flake.lock" && git push
```

## Testliste

- [ ] Panel oben, Startmenü mit Win-Taste, Akzent Evergreen
- [ ] Win+E, Win+L, Win+R, Win+I, Strg+Umschalt+Esc, Win+Umschalt+S, Win+V
- [ ] Fenster einrasten mit Win+Pfeiltasten
- [ ] Flatpaks da (Sober, Vinegar, ArtCraft)
- [ ] Was fühlt sich nicht wie Windows an? Notieren.
