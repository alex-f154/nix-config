# Usage: just <recipe>   (run inside ~/nixos-desktop)

host := `hostname`   # current machine name

# list recipes
default:
    @just --list

# apply config to this machine
switch:
    sudo nixos-rebuild switch --flake .#{{host}}

# get the latest config from GitHub and apply it (pull fails -> nothing is applied)
sync:
    git pull --rebase --autostash   # local uncommitted edits are put aside and re-applied
    just switch

# apply on next boot only (safer for kernel / driver changes)
boot:
    sudo nixos-rebuild boot --flake .#{{host}}

# build without activating
build:
    nixos-rebuild build --flake .#{{host}}

# update all inputs ("Windows Update" for the whole system)
update:
    nix flake update

# check that every host evaluates
check:
    nix flake check --no-build

# edit secrets with sops
secrets:
    sops secrets/secrets.yaml

# remove old generations older than 14 days
clean:
    sudo nix-collect-garbage --delete-older-than 14d

# reboot once into Windows (next boot only, then NixOS is default again); works over SSH
reboot-windows:
    sudo efibootmgr --bootnext $(efibootmgr | grep -i "Windows Boot Manager" | head -1 | sed 's/^Boot\([0-9A-F]*\).*/\1/')
    sudo systemctl reboot
