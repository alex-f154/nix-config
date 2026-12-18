# File manager like Explorer: Luciole (replaces Dolphin). Package and config from the Luciole flake
{ inputs, ... }:
{
  imports = [ inputs.luciole.homeModules.default ];

  programs.luciole = {
    enable = true;                   # installs Luciole (package from the flake)
    settings = {
      schema_version = 1;
      browser = {
        view_mode = "list";          # details list like Explorer
        show_hidden = true;          # hidden items on ("Hidden items" in Explorer)
        restore_last_window = false; # start fresh like Explorer
        remember_folder_views = false; # one view for every folder ("apply to all folders")
      };
    };
  };

  # folders open in Luciole (Plasma's Dolphin default is replaced here); needs mimeApps enabled
  xdg.mimeApps = {
    enable = true;                   # Home Manager owns ~/.config/mimeapps.list (old file kept as .hm-backup)
    defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
  };
}
