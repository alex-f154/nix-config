# Bluetooth for all hosts; KDE's Bluetooth applet (bluedevil) is the UI
{
  hardware.bluetooth = {
    enable = true;        # BlueZ daemon + firmware
    powerOnBoot = true;   # adapter is on after boot, like on Windows
  };
}
