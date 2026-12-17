# TODO

Rice work in stages. Each stage builds on the one before it.
Mark items with `[x]` when they are done and tested with `just check`.

## Stage 1: Look (modules/home/theme.nix)

- [ ] Change the color scheme (current one is not liked; decide which one)
- [ ] Change the font to GoMono Nerd Font (nixpkgs: `nerd-fonts.go-mono`, checked and available)
      Reference video: https://www.youtube.com/watch?v=bN-cnzQJBkY
- [ ] Optional, from the same setup: cursor from gnome-look 1503665, icon pack from KDE Store 1733286
      (check whether these match the current Fluent icons and breeze cursor)

## Stage 2: Apps (modules/home/apps.nix, dolphin.nix)

- [ ] Replace Dolphin with Luciole as file manager
      Luciole is a new file manager by the Noctalia devs (github.com/noctalia-dev/luciole).
      Not in nixpkgs (checked), so it needs a flake input or a custom package in `pkgs/`.
      Noctalia and Luciole are probably Wayland-focused; check that it runs under Plasma.
- [ ] Find a new text editor with tabs at the top (name still open)

## Stage 3: fastfetch (shell / home modules)

- [ ] Animated fastfetch with a rotating Nebula symbol
- [ ] Per-host logo in fastfetch:
  - [ ] nebula: Nebula symbol
  - [ ] Vital: heart
  - [ ] Zenith: weapon icon
  - [ ] other servers: to be decided

## Progress log

Newest entries at the top. Each entry: date, what changed, files, follow-ups.

- **2026-12-17**: Autostart apps start once again: the stale `vesktop.desktop.hm-backup` and `bitwarden.desktop.hm-backup` in `~/.config/autostart/` (left by home-manager's `backupFileExtension`) made Vesktop and Bitwarden start twice. KRDP is switched off until a TLS certificate and key exist (it was restarting every 5 seconds). Ticket: `tasks/task_007_autostart-dupes-krdp-loop.md`.
  Files: `modules/nixos/services.nix`, `TODO.md`. `just check` passes, `just switch` applied. Live autostart folder cleaned (not in the repo).
  Follow-ups: after re-login: check that Vesktop and Bitwarden each run once. RDP re-enable needs a cert source (see ticket).
- **2026-12-17**: Sonora replaces Spotify on nebula: autostart (Sonora on, Spotify off) and the fixed top-half spot on the portrait monitor. Ticket: `tasks/task_003_sonora-replaces-spotify.md`.
  Files: `modules/home/autostart.nix`, `hosts/nebula/default.nix`, `hosts/solar/default.nix`, `modules/home/plasma-layout.nix`, `modules/home/window-rules.nix`, `TODO.md`. `just check` passes, `just switch` applied.
  Follow-ups: check after next login (autostart and spot). Taskbar pin of Spotify still there, open question.
- **2026-12-17**: Taskbar: Sonora pinned instead of Spotify, one icon per program (windows and tabs do not add icons), manual sorting so the order stays. Ticket: `tasks/task_006_taskbar-sonora-and-stable-order.md`.
  Files: `modules/home/plasma-layout.nix`, `TODO.md`. `just check` passes, `just switch` applied. Takes effect after the next login.
  Follow-ups: check the bar after re-login.
- **2026-12-17**: Krohnkite removed (it was already off, KZones does the snapping). Ticket: `tasks/task_005_remove-krohnkite.md`.
  Files: `modules/home/plasma-layout.nix`, `modules/home/shortcuts.nix`, `TODO.md`. `just check` passes, `just switch` applied. Live `kwinrc` and `kglobalshortcutsrc` cleaned of Krohnkite keys.
  Follow-ups: after re-login, check Meta+R (rofi), Meta+H/L/./I/D (no Krohnkite).
- **2026-12-17**: Win+R (`Meta+R`) runs rofi again instead of Spectacle recording. Krohnkite and KZones shortcut clears moved from the `krohnkite` / `kzones` sections to `kwin`, where KWin registers them. Ticket: `tasks/task_004_win-r-rofi-conflict.md`.
  Files: `modules/home/shortcuts.nix`, `TODO.md`. `just check` passes. Not applied yet: `just switch`, then log out and back in.
  Follow-ups: verify Win+R after the switch and re-login.
- **2026-12-17**: Sonora is installed permanently via `flatpak.nix` (remote `sonora`, app `io.github.nolight132.sonora`, v0.54.0). Ticket: `tasks/task_002_sonora-temporary-install.md`.
  Files: `modules/home/flatpak.nix`, `TODO.md`. `just check` passes, `just switch` applied, a short start test ran without errors.
  Follow-ups: Spotify login needs Premium; not tested with an account.
- **2026-12-17**: Added Zed editor to the OTW list (reference only, nothing installed, no ticket because no config change).
  Files: `otw.md`, `TODO.md`.
  Follow-ups: decide whether Zed should replace the text editor in stage 2.
- **2026-12-17** (superseded by the entry above): first test install of Sonora as a user Flatpak from the GitHub bundle, v0.54.0, SHA256 checked. The bundle install was removed again.

- **2026-12-17**: Installed zapfast (WhatsApp client, nixpkgs 0.21.3) as a user app. Ticket: `tasks/task_001_install-zapfast.md`.
  Files: `modules/home/apps.nix`. `just check` passes, `just switch` applied, `zapfast --version` works.
  Follow-ups: first start needs a WhatsApp login with your phone.

- **2026-12-17**: Vesktop uses the official Discord logo as its icon (taskbar and launcher).
  Files: `modules/home/theme.nix` (icon copied from the nixpkgs `discord` package, own `xdg.desktopEntries.vesktop`).
  `just check` passes. Not applied yet: `just switch` stops because `modules/home/kzones/` is untracked
  (`git add -N modules/home/kzones` fixes it, but that is a change to the git index, so it was left to you).
  Follow-ups: after the switch, log out and in (or restart plasmashell) to refresh the icon cache; verify the icon in the taskbar.

## Open questions

- Which color scheme should replace the current one?
- Which text editor with tabs is meant?
- Which other servers get their own fastfetch logo?
