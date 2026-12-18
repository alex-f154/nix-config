# TODO

Rice work in stages. Each stage builds on the one before it.
Mark items with `[x]` when they are done and tested with `just check`.

## Stage 1: Look (modules/home/theme.nix)

- [ ] Change the color scheme (current one is not liked; decide which one). Kitty and fastfetch: Catppuccin Mocha, ticket `tasks/task_022_catppuccin-kitty-fastfetch.md` (in progress). Plasma still open.
- [ ] Change the font to GoMono Nerd Font (nixpkgs: `nerd-fonts.go-mono`, checked and available). Ticket: `tasks/task_015_gomono-font.md`
      Reference video: https://www.youtube.com/watch?v=bN-cnzQJBkY
- [ ] Optional, from the same setup: cursor from gnome-look 1503665, icon pack from KDE Store 1733286
      (check whether these match the current Fluent icons and breeze cursor)

## Stage 2: Apps (modules/home/apps.nix, luciole.nix)

- [x] Replace Dolphin with Luciole as file manager. Ticket: `tasks/task_013_luciole-replaces-dolphin.md`
      Luciole is a new file manager by the Noctalia devs (github.com/noctalia-dev/luciole).
      Not in nixpkgs, so it comes from its own flake input (`luciole`). Built on nebula, `just check` passes.
      Runtime check under Plasma is still open (needs `just switch` and a re-login, see the ticket).
- [ ] Find a new text editor with tabs at the top (name still open)

## Stage 3: fastfetch (shell / home modules)

- [ ] Animated fastfetch with a rotating Nebula symbol. Ticket: `tasks/task_021_animated-nebula-fastfetch.md` (in progress)
- [ ] Per-host logo in fastfetch:
  - [ ] nebula: Nebula symbol
  - [ ] Vital: heart
  - [ ] Zenith: weapon icon
  - [ ] other servers: to be decided

## Stage 4: Stream Deck (Mini, StreamController)

- [ ] Customize the 6 keys of the Stream Deck Mini (icon and action per key). Ticket: `tasks/task_010_streamdeck-keys.md` (blocked: waiting for the key choice)

## Progress log

Newest entries at the top. Each entry: date, what changed, files, follow-ups.

- **2026-12-18**: Kitty and fastfetch use Catppuccin Mocha (Plasma unchanged). Ticket: `tasks/task_022_catppuccin-kitty-fastfetch.md` (in progress). Files: `modules/home/theme.nix`, `modules/home/shell.nix`, `TODO.md`. `just check` passes; not applied yet. Follow-ups: `just switch`, open a new terminal, check the colours.

- **2026-12-18**: `nebula-fetch` replaces `fastfetch` in new Kitty terminals: a coloured ASCII planet with a ring turns on its own axis on the left of the info text. Kitty plays 60 PNG frames rendered at build time from `assets/nebula/render.awk`. The earlier background loop was dropped: it shared the save-cursor slot with ble.sh and moved the typing cursor. Ticket: `tasks/task_021_animated-nebula-fastfetch.md` (in progress). Files: `assets/nebula/render.awk`, `modules/home/nebula-fetch.nix`, `modules/home/shell.nix`, `modules/home/default.nix`. `just check` passes; `nix build` passes ShellCheck; not applied yet. Follow-ups: `just switch`, open a new terminal, check the planet and the text position.

- **2026-12-18**: Kitty shows the Kitty logo (from the user's Downloads file) as its icon on all hosts: taskbar pin, launcher and Ctrl+Alt+T. Own desktop entry for kitty, same pattern as Vesktop. Ticket: `tasks/task_019_kitty-logo.md` (done). Files: `assets/icons/kitty.png`, `modules/home/theme.nix`, `tasks/task_019_kitty-logo.md`, `TODO.md`. `just check` passes. The logo is marked intent-to-add in git (`git add -N`), not committed. Not applied yet. Follow-ups: commit the logo, `just switch`, log out and in, check the icon on screen (taskbar, launcher, Ctrl+Alt+T).

- **2026-12-18**: Vesktop uses GoMono Nerd Font too: Vencord Quick CSS (`vesktop/settings/quickCss.css`) sets the font family for the whole Discord UI. Ticket: `tasks/task_018_vesktop-gomono-font.md` (done). Files: `modules/home/theme.nix`, `tasks/task_018_vesktop-gomono-font.md`, `TODO.md`. `just check` passes, `just switch` applied on nebula. Follow-ups: restart Vesktop and check the font on screen. The CSS is read-only (Nix store), so edit it in `theme.nix`, not in Vesktop's Quick CSS editor.
- **2026-12-18**: Taskbar pins System Settings, VS Code and OBS removed on purpose (the user removed them by hand). The repo list and the live taskbar now match: 9 pins. Found: an open VM Manager window does not sit on its pin (window id `.virt-manager-wrapped`, launcher `virt-manager`). Not fixed yet. Ticket: `tasks/task_017_taskbar-and-positions-recheck.md`.
  Files: `modules/home/plasma-layout.nix`, `TODO.md`, `tasks/task_017_taskbar-and-positions-recheck.md`. `just check` passes. Live taskbar config changed too (not in the repo), plasmashell restarted.
  Follow-ups: decide the virt-manager pin (fix or remove); check on screen that kitty, Discord and Steam sit on their pinned slots.

- **2026-12-18**: Added two colour themes to the OTW list as candidates for the colour scheme: Catppuccin Mocha and Gruvbox Dark (the rofi theme is already Gruvbox Dark). Reference only, nothing applied, no ticket because no config change.
  Files: `otw.md`, `TODO.md`.
  Follow-ups: pick one theme for the Stage 1 colour scheme item.

- **2026-12-17**: RGB off on nebula. OpenRGB (already enabled in `services.nix`) finds the ASRock B550M Pro4 and the four Corsair DRAM sticks. All five devices were set to black live, and a new boot-time unit `openrgb-off` does the same after each boot. Ticket: `tasks/task_014_rgb-off-openrgb.md`.
  Files: `modules/nixos/services.nix`, `tasks/task_014_rgb-off-openrgb.md`, `TODO.md`. `just check` passes. `just switch` not run (needs sudo).
  Follow-ups: run `just switch`, check `systemctl status openrgb-off`, and check the RGB after a reboot. The Stream Deck and other USB RGB are not covered.

- **2026-12-17**: Luciole replaces Dolphin as file manager. Luciole comes from its own flake (`luciole` input, not in nixpkgs) with its Home Manager module; the Explorer-like settings from `dolphin.nix` (details view, hidden files, one view for all folders) moved to `modules/home/luciole.nix`. Luciole is the taskbar icon, opens on Meta+E and is the default for folders (`inode/directory`). Dolphin is excluded from Plasma. Ticket: `tasks/task_013_luciole-replaces-dolphin.md`.
  Files: `flake.nix`, `flake.lock`, `modules/home/luciole.nix` (new), `modules/home/dolphin.nix` (deleted), `modules/home/default.nix`, `modules/home/plasma-layout.nix`, `modules/home/shortcuts.nix`, `modules/home/window-rules.nix`, `modules/home/apps.nix`, `modules/home/shell.nix`, `modules/nixos/plasma.nix`, `TODO.md`, `tasks/task_013_luciole-replaces-dolphin.md`. `just check` passes, the Luciole package builds and its generated `config.toml` validates. `just switch` not run (needs sudo).
  Applied with `just switch` on nebula. Also `modules/home/apps.nix`: the file type defaults that Home Manager now owns (`mimeapps.list`, old file kept as `.hm-backup`).
  Follow-ups: re-login, then check the taskbar icon, Meta+E, opening a folder, and that hidden files show.

- **2026-12-17**: Onboard audio output on nebula renamed from "Z207" to "Edifier M60" (the speakers now run on AUX). Ticket: `tasks/task_012_edifier-m60-output-name.md`.
  Files: `hosts/nebula/default.nix`, `TODO.md`, `tasks/task_012_edifier-m60-output-name.md`. `just check` passes. `just switch` not run (needs sudo).
  Follow-ups: run `just switch`, then check the Plasma volume applet shows "Edifier M60". The USB-C path of the M60 is not detected yet; it would need its own rule once it shows up.
- **2026-12-17**: Win+R works again (after login): Spectacle's region recording had Meta+R as its default and kept it, so kglobalaccel dropped rofi. Region recording is off now (`RecordRegion = [ ]`). Win+R starts rofi in combi mode (apps with icons and typed commands) with the gruvbox-dark theme, set in `programs.rofi`. Tickets: `tasks/task_004_win-r-rofi-conflict.md`, `tasks/task_011_rofi-look-and-suggestions.md`.
  Files: `modules/home/shortcuts.nix`, `modules/home/theme.nix`, `modules/home/apps.nix`, `TODO.md`. `just check` passes, `just switch` applied.
  Follow-ups: log out and back in, then check Win+R and the look. The old `~/.config/rofi/config.rasi` is kept as `config.rasi.hm-backup`.
- **2026-12-17**: Dictation (Meta+H) no longer pastes `[MUSIK]` for silence: `dictate` stops with a "No sound from the microphone" notification when the recording is silent, and strips all bracketed whisper tags. Root cause on nebula: EasyEffects read the webcam's capture card instead of the USB condenser mic (silent). Ticket: `tasks/task_009_dictation-silent-mic.md` (blocked).
  Files: `modules/home/dictation.nix`, `TODO.md`, `tasks/task_009_dictation-silent-mic.md`. Not in the repo: `~/.config/easyeffects/db/easyeffectsrc` input device set to the USB mic (backup `.bak-task009`). `just check` passes. `just switch` not run.
  Follow-ups: in the EasyEffects GUI, set the input device to "USB Condenser Microphone" (the ini change did not stick after a restart). Then `just switch` and test Meta+H with speech.
- **2026-12-17**: Edge barrier back to the KWin default: `kwin.edgeBarrier` goes from `0` (seamless crossing) to `100`. Ticket: `tasks/task_008_edge-barrier-default.md`.
  Files: `modules/home/plasma-layout.nix`, `TODO.md`. `just check` passes. `just switch` not applied yet (sudo password needed).
  Follow-ups: run `just switch`, then check that `kwinrc` has `EdgeBarrier=100`. Open question: keep or revert the software cursor (`modules/nixos/plasma.nix`).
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
- **2026-12-17**: Win+R still did not start rofi after the Spectacle fix. The journal showed the cause: the hotkey comment had a comma, so KDE rejected the `rofi-run` line ("expected a triplet"). The comma is removed in `modules/home/shortcuts.nix`. `just check` passes. Not applied yet: `just switch` needs the sudo password. Follow-ups: run `just switch`, log out and in, then check Win+R opens rofi (`journalctl --user -b | grep rofi-run` should show no "Not migrating" line). Ticket: `tasks/task_004_win-r-rofi-conflict.md`.
- **2026-12-17**: Rofi settings from a colleague merged into `programs.rofi` in `theme.nix`: fuzzy matching, fzf-style sorting, app search over name, generic name and keywords, cache under `~/.cache/rofi`. Not taken: their `Meta+P` hotkey for `rofi -show drun` (Win+P is display switching on Windows, and the workflow must stay Windows-like). Files: `modules/home/theme.nix`, `tasks/task_011_rofi-look-and-suggestions.md`, `TODO.md`. `just check` passes. Not applied yet: `just switch` needs the sudo password. Follow-ups: run `just switch`, then check the Win+R list (fuzzy search, sorting); decide whether a second launcher key is wanted.
- **2026-12-17**: Desktop font set to GoMono Nerd Font (from the mokyu setup in `otw.md`): Plasma general font in `theme.nix`, package `nerd-fonts.go-mono` in `modules/nixos/plasma.nix`. Kitty keeps JetBrains Mono. Ticket: `tasks/task_015_gomono-font.md`. Files: `modules/home/theme.nix`, `modules/nixos/plasma.nix`, `tasks/task_015_gomono-font.md`, `TODO.md`. `just check` passes. Not applied yet. Follow-ups: `just switch`, log out and in, check the font on screen; then tick the Stage 1 item.
- **2026-12-18**: Dragon Player (KDE) is the default app for all video and audio types, VLC removed. VLC froze its window on this NVIDIA setup (picture stuck, sound kept playing, cursor vanished, window could not be closed); KWin logged swapchain buffer errors from boot. Files: `modules/home/apps.nix`, `modules/home/window-rules.nix`, `modules/nixos/plasma.nix`, `tasks/task_016_dragon-video-player.md`. `just check` passes, `just switch` applied, `xdg-mime` shows Dragon for video and audio, playback tested by the user.
  Follow-ups: Mission Center showed an empty window at the same time, cause not confirmed; check it after the next restart. The KWin swapchain errors may come back; if they do, look at the NVIDIA and KWin setup.

## Open questions

- Which color scheme should replace the current one?
- Which text editor with tabs is meant?
- Which other servers get their own fastfetch logo?
- Which 6 keys and actions on the Stream Deck Mini? (proposal in `tasks/task_010_streamdeck-keys.md`)
