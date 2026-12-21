# KDE Plasma 6 desktop (Wayland only since Plasma 6.8)
{ config, lib, pkgs, ... }:
{
  options.my.autoLogin.enable = lib.mkEnableOption "automatic login as lexo (no login screen)";

  config = {
    # skip the login screen; sudo still asks for the password
    services.displayManager.autoLogin = lib.mkIf config.my.autoLogin.enable {
      enable = true;
      user = "lexo";
    };

    services.desktopManager.plasma6.enable = true;
    # KWin draws the mouse pointer in software: avoids a small stutter when the pointer
    # crosses between monitors with different refresh rates (hardware cursor plane)
    environment.sessionVariables.KWIN_FORCE_SW_CURSOR = "1";
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;   # login screen runs on Wayland too
    };

    # Login screen (SDDM breeze theme) uses the same wallpaper as lexo's desktop.
    # theme.conf.user is merged into the breeze theme folder and overrides its default background.
    environment.systemPackages = [
      (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
        [General]
        background=${config.home-manager.users.lexo.my.theme.wallpaper}
      '')
    ];

    # Remove Plasma default apps that are not needed (add a package here to drop it)
    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      elisa              # music player (Spotify / Dragon instead)
      khelpcenter        # offline help
      discover           # app store; apps come from this repo
      qrca               # QR code scanner
      plasma-keyboard    # on-screen touch keyboard
      dolphin            # file manager (Luciole instead, see modules/home/luciole.nix)
    ];
    programs.kde-pim.enable = false;   # KMail, Kontact, Merkuro, Akonadi
    services.orca.enable = false;      # screen reader

    # Windows-like system tools that live outside Home Manager
    programs.partition-manager.enable = true;   # replaces Windows "Disk Management"
    programs.kdeconnect.enable = true;          # replaces Unified Remote, opens firewall ports

    # fonts: JetBrains Mono Nerd Font for code and the terminal; SF Pro Display (UI) is not in nixpkgs,
    # the Apple files are installed by hand into ~/.local/share/fonts (tasks/task_030_fonts-jetbrains-sf-pro.md).
    # inter and noto stay as fallbacks for scripts and other apps.
    fonts.packages = with pkgs; [ inter noto-fonts noto-fonts-color-emoji nerd-fonts.jetbrains-mono ];

    # Fallback while SF Pro Display is not installed: the family name maps to Inter, the nearest free sans.
    # "accept" adds Inter behind the real font, so once SF Pro is installed it is used first.
    fonts.fontconfig.localConf = ''
      <alias binding="same">
        <family>SF Pro Display</family>
        <accept><family>Inter</family></accept>
      </alias>
    '';
    # generic monospace (apps that ask for "monospace") uses the same code font as the terminal
    fonts.fontconfig.defaultFonts.monospace = [ "JetBrainsMono Nerd Font Mono" "DejaVu Sans Mono" ];
  };
}
