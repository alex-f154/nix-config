# task_025: Umbriel session starts Noctalia and uses the desktop look (vm-nebula)

**Status:** in progress
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** none

## Current state
- `hosts/vm-nebula/default.nix` (commit `386f440`): `programs.umbriel.enable = true` adds the "Umbriel" entry to the login screen. `environment.systemPackages = [ pkgs.noctalia ]` installs the shell. Nothing starts Noctalia, so a terminal is needed by hand.
- No Umbriel config exists yet (`~/.config/umbriel/` and `~/.config/noctalia/` are missing on the VM and on nebula).
- Look settings that exist in the repo: dark mode, Catppuccin (Kitty and fastfetch, `tasks/task_022`), GoMono Nerd Font (`modules/home/theme.nix`, `modules/nixos/plasma.nix`), wallpaper `assets/wallpapers/madeira-02.jpg` (`modules/home/theme.nix`).
- Shared Home Manager modules (`modules/home/`) apply to every host, and `users/lexo/home.nix` is the single user entry.

## Task
When "Umbriel" is picked at the login screen, Noctalia starts by itself. The look of `theme.nix` (dark, Catppuccin, GoMono font, wallpaper) applies to Noctalia too.
- In scope: `vm-nebula` only. Umbriel config autostart, Noctalia config (theme, font, wallpaper, top bar like the Plasma taskbar).
- Out of scope: nebula (no Noctalia there), Plasma look and behaviour (unchanged), Umbriel keybinds and Windows-key shortcuts, Umbriel window look (blur, borders), accent colour (Noctalia takes its colours from the builtin palette), cursor and icon theme.

## Options
1. **A:** Umbriel config `[general] autostart = ["noctalia"]` (Noctalia docs, Umbriel compositor settings). Pro: one line, runs only inside the Umbriel session, no systemd wiring. Con: Noctalia is not restarted by systemd if it crashes.
2. **B:** Noctalia as a systemd user service bound to `umbriel-session.target` (`programs.noctalia.systemd`, the Noctalia systemd page). Pro: restarts on failure, cgroup. Con: more wiring, and the Noctalia docs call it experimental.
- **Decision:** A. The previous commit already planned the autostart. B can follow if Noctalia crashes in practice.

## Progress
- 2026-12-18 [claude] Ticket created. Checked the nixpkgs module `programs.umbriel` and the umbriel session unit (`umbriel-session.target`, `graphical-session.target`), the Noctalia Home Manager module (`programs.noctalia.settings`, config in `~/.config/noctalia/config.toml`) and the Noctalia/Umbriel docs (autostart, `[shell] font_family`, `[theme]`, `[bar.default] position`, `[wallpaper.default] path`). Files: `tasks/task_025_umbriel-noctalia-autostart.md`.
- 2026-12-18 [claude] Implemented. New `modules/home/umbriel.nix` (option `my.umbriel.enable`, Noctalia enabled, `~/.config/umbriel/config.toml` with `[general] autostart = ["noctalia"]`, bar at the top). `modules/home/theme.nix`: `programs.noctalia.settings` for theme (dark, builtin Catppuccin), `shell.font_family` GoMono Nerd Font, wallpaper madeira-02. `modules/home/default.nix`: import. `hosts/vm-nebula/default.nix`: `home-manager.users.lexo.my.umbriel.enable = true`; the old `environment.systemPackages = [ pkgs.noctalia ]` is gone, Home Manager installs the package now. Files: `modules/home/umbriel.nix` (new), `modules/home/theme.nix`, `modules/home/default.nix`, `hosts/vm-nebula/default.nix`, `tasks/task_025_umbriel-noctalia-autostart.md`, `TODO.md`.
- 2026-12-18 [claude] Checks: `just check` stops because the new file is not tracked by git (flakes only see tracked files). The same check with `nix flake check --no-build "path:$PWD"` passes for all three hosts. Noctalia config builds (`noctalia config validate` in the build) and the Umbriel config validates with `umbriel config validate`. nebula gets no Noctalia or Umbriel config. Index not touched.

- 2026-12-18 [claude] vm-nebula: `my.autoLogin.enable = false` (was `true`), so the VM shows the login screen and "Umbriel" can be picked. `nix flake check` passes, `displayManager.autoLogin.enable` evaluates to false. Files: `hosts/vm-nebula/default.nix`, `tasks/task_025_umbriel-noctalia-autostart.md`.

## Open follow-ups
- [ ] `git add -N modules/home/umbriel.nix` (or commit) so `just check` and `just switch` see the new file.
- [ ] On vm-nebula: `just switch`, log out (autologin only runs at boot), pick "Umbriel" at the login screen, check that the Noctalia bar shows up without a terminal.
- [ ] Check that Plasma still starts Noctalia-free (no second bar).
- [ ] Decide the Umbriel window look (blur, borders) and keybinds, if the session is to be used daily.
