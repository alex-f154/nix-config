# Terminal basics
{ config, pkgs, ... }:
{
  programs.bash = {
    enable = true;
    # ble.sh must be sourced at the top of .bashrc (--noattach), attached at the very end
    bashrcExtra = ''
      source -- ${pkgs.blesh}/share/blesh/ble.sh --noattach   # fish-style inline autosuggestions for bash
    '';
    initExtra = ''
      ${if config.my.nebulaFetch.enable then "nebula-fetch" else "fastfetch"}   # system info in every new interactive terminal (Nebula planet only on nebula)
      # suggestion text: plain grey, no box (ble.sh default is a light box with dark text)
      # keep kitty on legacy key codes while editing: with the kitty keyboard protocol ble.sh mis-decodes Ctrl+Backspace
      # (it wipes the whole line) and Alt+Backspace; legacy codes are bound below
      [[ ''${BLE_VERSION-} ]] && bleopt term_modifyOtherKeys_internal=disabled
      # word deletion: Ctrl+Backspace sends ^H (ble.sh default: one char); Alt+Backspace sends ESC DEL (ble.sh name M-C-?)
      # and Alt+Delete only copied the word by default, so they are bound to kill (delete + copy) instead
      [[ ''${BLE_VERSION-} ]] && { ble-bind -f 'C-h' 'delete-backward-cword'; ble-bind -f 'M-C-?' 'kill-backward-cword'; ble-bind -f 'M-delete' 'kill-forward-cword'; }
      eval "$(starship init bash)"          # Starship prompt (programs.starship in this file); must run before ble-attach
      [[ ''${BLE_VERSION-} ]] && { ble-face -s auto_complete fg=242; ble-attach; }   # activate ble.sh (grey history suggestions while typing)
    '';
  };

  # compact fastfetch: small NixOS logo, short values, one line per item, a section line per group
  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        source = "nixos_small";   # built-in small logo; "nixos" = full size
        padding.right = 2;
      };
      display = {
        separator = "  ";
        key.type = "both-1";   # icon and label, one space between them
        # Catppuccin Mocha, the same palette as the Kitty theme in theme.nix
        color = {
          title = "#f5c2e7";     # user@host: pink
          keys = "#cba6f7";      # labels (OS, CPU, ...): mauve
          output = "#cdd6f4";    # values: text colour
        };
      };
      # section lines: a custom line with a fixed width (38 columns), lavender (#b4befe)
      # no battery, no packages line: this is a desktop and the package count is long
      modules = [
        "title"
        { type = "custom"; format = "{#38;2;180;190;254}── System ────────────────────────────"; }   # 38 columns
        { type = "os"; key = "OS"; format = "{name} {version}"; }   # e.g. NixOS 26.11 (Zokor)
        { type = "kernel"; key = "Kernel"; format = "{release}"; }
        { type = "uptime"; key = "Uptime"; }
        { type = "custom"; format = "{#38;2;180;190;254}── Desktop ───────────────────────────"; }   # 38 columns
        { type = "de"; key = "DE"; }           # KDE Plasma version
        { type = "wm"; key = "WM"; }
        { type = "shell"; key = "Shell"; }
        # fixed to kitty: this repo uses kitty everywhere, and nebula-fetch runs as a wrapper,
        # so fastfetch would otherwise report the wrapper as the terminal
        { type = "terminal"; key = "Term"; format = "kitty"; }
        { type = "custom"; format = "{#38;2;180;190;254}── Hardware ──────────────────────────"; }   # 38 columns
        { type = "cpu"; key = "CPU"; format = "{name}"; }
        { type = "gpu"; key = "GPU"; format = "{name}"; }
        { type = "memory"; key = "RAM"; format = "{used} / {total} ({percentage})"; }
        { type = "disk"; key = "Disk"; folders = "/"; format = "{size-used} / {size-total} ({size-percentage})"; }
        { type = "disk"; key = "Data"; folders = "/mnt/data"; format = "{size-used} / {size-total} ({size-percentage})"; }   # Windows data disk
        { type = "colors"; symbol = "circle"; }   # the 16 terminal colours as dots
      ];
    };
  };
  programs.git = {
    enable = true;
    settings.user = {
      name = "alex-f154";
      email = "57093266+alex-f154@users.noreply.github.com";  # GitHub noreply, keeps the real address private
    };
    settings.pull.rebase = true;   # "git pull" never creates merge commits
  };
  programs.gh = {
    enable = true;                         # GitHub CLI, login once with "gh auth login"
    gitCredentialHelper.enable = true;     # git push/pull to GitHub uses the gh login
  };
  programs.micro.enable = true;

  # kitty as main terminal: GPU rendering, images (fastfetch logos), declarative ricing
  programs.kitty = {
    enable = true;                          # font is set in theme.nix (look layer)
    settings = {
      background_opacity = "0.92";          # slight see-through
      window_padding_width = 8;             # inner padding of each window (px)
      scrollback_lines = 5000;              # lines of history per window (kitty default: 2000)
      tab_title_max_length = 12;            # tab titles cut at 12 characters (task_057); rename a tab with ctrl+shift+alt+t
      # remote control through a local socket only: Claude and scripts can open tabs and splits with "kitten @" (task_058)
      allow_remote_control = "socket-only";
      listen_on = "unix:/tmp/kitty-{kitty_pid}";   # kitty sets KITTY_LISTEN_ON in every window
      # desktop notice when a command that ran longer than 5 s finishes, only while the window is hidden
      notify_on_cmd_finish = "invisible 5.0 notify";
      confirm_os_window_close = 0;          # close without asking
      enable_audio_bell = false;
      # only the Splits layout: panes snap side by side or stacked, like Termius
      # equalize_on_window_close: remaining panes share the space again after a close
      enabled_layouts = "splits:split_axis=horizontal;equalize_on_window_close=true";
    };
    keybindings = {
      "ctrl+t" = "new_tab";                 # Windows Terminal style
      "ctrl+w" = "close_tab";
      "ctrl+c" = "copy_or_interrupt";       # copy if text is selected, else Ctrl+C
      # "ctrl+v" = "paste_from_clipboard";  # disabled: kitty ate Ctrl+V, so Claude Code never got image pastes
      # splits: Alt+Shift+minus (below) and Alt+Shift+numbersign (right); numbersign = the # key on the German layout
      "alt+shift+minus"     = "launch --location=hsplit --cwd=current";  # new pane below
      "alt+shift+numbersign" = "launch --location=vsplit --cwd=current";  # new pane to the right
      "ctrl+shift+w"    = "close_window";   # close only the active pane
      # move focus between panes (Ctrl+Shift+arrows, bash word jump stays on Ctrl+Left/Right)
      "ctrl+shift+left"  = "neighboring_window left";
      "ctrl+shift+right" = "neighboring_window right";
      "ctrl+shift+up"    = "neighboring_window up";
      "ctrl+shift+down"  = "neighboring_window down";
      # move the active pane around (Alt+Shift+arrows)
      "alt+shift+left"   = "move_window left";
      "alt+shift+right"  = "move_window right";
      "alt+shift+up"     = "move_window up";
      "alt+shift+down"   = "move_window down";
      "ctrl+shift+e"     = "layout_action equalize";  # split sizes evenly again
    };
  };

  # Starship prompt: one clean line with powerline-style segments in Catppuccin Mocha
  programs.starship = {
    enable = true;
    enableBashIntegration = false;          # off: the init line is in programs.bash.initExtra, before ble-attach
    settings = {
      add_newline = false;                  # prompt on one line
      palette = "mocha";
      palettes.mocha = {
        base = "#1e1e2e";
        text = "#cdd6f4";
        mauve = "#cba6f7";
        surface0 = "#313244";
        green = "#a6e3a1";
        red = "#f38ba8";
      };
      # directory in a mauve pill, git branch in a dark pill, then the prompt character
      format = "[](mauve)$directory[](mauve bg:surface0)$git_branch[](surface0) $character";
      directory = {
        style = "bg:mauve fg:base";
        format = "[ $path ]($style)";
        truncation_length = 3;              # show the last three folders
      };
      git_branch = {
        symbol = "";                       # Nerd Font git branch icon
        style = "bg:surface0 fg:text";
        format = "[ $symbol$branch ]($style)";
      };
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
    };
  };

  # make kitty the default terminal in Plasma (Luciole "Open Terminal", context menus)
  programs.plasma.configFile.kdeglobals.General = {
    TerminalApplication = "kitty";
    TerminalService = "kitty.desktop";
  };   # default editor in all guides
}
