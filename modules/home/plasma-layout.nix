# BEHAVIOUR layer: taskbar at the top (like StartAllBack before), Windows-like widgets
{
  programs.plasma = {
    enable = true;
    overrideConfig = false;   # keep manual tweaks for now; set true once the layout is final

    panels = [{
      location = "top";       # taskbar at the top
      height = 44;
      floating = false;       # true = "riced" floating panel
      screen = 0;             # main monitor only
      widgets = [
        "org.kde.plasma.kickoff"        # start menu, opens with the Meta key
        "org.kde.plasma.icontasks"      # icons-only taskbar
        "org.kde.plasma.panelspacer"    # push tray to the right
        "org.kde.plasma.systemtray"     # volume, network, clipboard, Tailscale
        {
          digitalClock = {                       # clock + date, e.g. 23:35 / 14.12.2026
            time.format = "24h";
            date.format.custom = "dd.MM.yyyy";
          };
        }
        "org.kde.plasma.showdesktop"    # "peek" button in the corner
      ];
    }];

    kwin.titlebarButtons = {
      left = [ ];
      right = [ "minimize" "maximize" "close" ];   # Windows button order
    };
  };
}
