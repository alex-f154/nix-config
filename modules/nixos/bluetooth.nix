# Bluetooth for all hosts; KDE's Bluetooth applet (bluedevil) is the UI
{
  hardware.bluetooth = {
    enable = true;        # BlueZ daemon + firmware
    powerOnBoot = true;   # adapter is on after boot, like on Windows
  };

  # TP-Link UB500 (2357:0604): keep the USB power management off.
  # With "auto" the adapter sleeps after 2 s of idle and the headset audio cuts out.
  services.udev.extraRules = ''
    ACTION=="add|bind", SUBSYSTEM=="usb", ATTR{idVendor}=="2357", ATTR{idProduct}=="0604", ATTR{power/control}="on"
  '';
}
