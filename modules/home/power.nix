# Power settings from Windows: screen never off, never sleep, power button = shut down.
# Also keeps the PC reachable for unattended remote access.
{
  programs.plasma.powerdevil.AC = {
    autoSuspend.action = "nothing";        # never sleep
    turnOffDisplay.idleTimeout = "never";  # screen never off
    dimDisplay.enable = false;             # no dimming
    powerButtonAction = "shutDown";        # power button shuts down
  };
  programs.plasma.kscreenlocker = {
    autoLock = false;                      # no lock after idle (Win+L still locks)
    lockOnResume = true;                   # lock after waking from sleep
  };
}
