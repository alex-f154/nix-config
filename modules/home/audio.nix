# Mic chain like Voicemeeter (brightness mid, echo low, comp 1.0, gate 7.0).
# EasyEffects is a GUI: build the input preset there once, export it to
# modules/home/easyeffects/mic.json and enable the preset line below.
{
  services.easyeffects = {
    enable = true;               # runs in the background, tray icon
    # preset = "mic";            # TODO: after the preset is exported
  };
  # xdg.configFile."easyeffects/input/mic.json".source = ./easyeffects/mic.json;  # TODO
}
