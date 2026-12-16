# Start menu entry "Restart into Windows": one-time boot into the Windows Boot Manager.
# Only the next boot goes to Windows; after that the default is NixOS again.
{ pkgs, lib, ... }:
let
  restartIntoWindows = pkgs.writeShellApplication {
    name = "restart-into-windows";
    # no runtimeInputs: sudo comes from the system PATH and efibootmgr is called by its store path
    text = ''
      # the entry number differs per machine, so look up "Windows Boot Manager" in the firmware list
      num=$(${lib.getExe pkgs.efibootmgr} | grep -m1 'Windows Boot Manager' | sed -E 's/^Boot([0-9A-Fa-f]{4}).*/\1/' || true)

      if [ -z "$num" ]; then
        echo "No Windows Boot Manager entry found in the firmware."
        read -r -p "Press Enter to close"
        exit 1
      fi

      read -r -p "Restart into Windows now? [y/N] " answer
      [[ $answer == [yY] ]] || exit 0

      # -n = BootNext: boots Windows once, the next restart goes back to NixOS
      sudo ${lib.getExe pkgs.efibootmgr} -n "$num"
      sudo systemctl reboot
    '';
  };
in
{
  # start menu entry; Terminal=true opens kitty so the sudo password prompt and the question work
  xdg.desktopEntries.restart-into-windows = {
    name = "Restart into Windows";
    comment = "Boot Windows once, then NixOS again on the next restart";
    exec = lib.getExe restartIntoWindows;
    icon = "system-reboot";
    terminal = true;   # Terminal=true: runs in the default terminal (kitty)
    categories = [ "System" ];
  };
}
