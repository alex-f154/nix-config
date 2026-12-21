# TODO

Rice work in stages. Each stage builds on the one before it.
Mark items with `[x]` when they are done and tested with `just check`.

## Stage 1: Look (modules/home/theme.nix)

- [ ] Change the color scheme (current one is not liked; decide which one). Kitty and fastfetch: Catppuccin Mocha, ticket `tasks/task_022_catppuccin-kitty-fastfetch.md` (in progress). Plasma still open.
- [ ] Change the font to GoMono Nerd Font (nixpkgs: `nerd-fonts.go-mono`, checked and available). Ticket: `tasks/task_015_gomono-font.md`
      Superseded by `tasks/task_030_fonts-jetbrains-sf-pro.md`: UI in SF Pro Display, code in JetBrains Mono Nerd Font.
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

- [x] Customize the 6 keys of the Stream Deck Mini (icon and action per key). Ticket: `tasks/task_010_streamdeck-keys.md` (done)

## Progress log

Newest entries at the top. Each entry: date, what changed, files, follow-ups.

- **2026-12-21**: Logout and login on nebula: diagnosis only, no fix yet. Crashes at logout (Vesktop, StreamController, kdeconnectd, Bitwarden, Plasma fallback restore), the Wayland connection breaks, the session restore saves and restores no windows, KWin logs swapchain errors on the NVIDIA GPU. Ticket: `tasks/task_037_logout-login-reliability.md` (in progress, needs one real logout test). Snap Assist script (task_032): the QML error "Timer" at load is fixed (timers moved into the dialog's Item), and the script is switched off in `kwinrc` until the overlay works. Files: `tasks/task_037_logout-login-reliability.md`, `modules/home/snap-assist/contents/ui/main.qml`, `modules/home/snap-assist.nix`, `tasks/task_032_snap-assist.md`, `TODO.md`. `just check` passes; evaluated `kwinrc` Plugins `snapassistEnabled` = false for nebula. Not applied (no `just switch`, the running session is unchanged). Follow-ups: `just switch` when convenient (turns the Snap Assist plugin off at the next login), then one logout and login with the journal saved.
- **2026-12-21**: Window title bars back to Breeze (the default). The WhiteSur Aurorae theme (tasks 034/035) clipped the title bars on screen: kitty's bar cut off at the top, Sonora's missing, frame sides and bottom missing, no buttons on Firefox. Removed the WhiteSur package and its kwinrc entry; `library = org.kde.breeze`. Tickets: `tasks/task_036_back-to-breeze-decoration.md` (done); `tasks/task_034_macos-traffic-light-buttons.md` and `tasks/task_035_aurorae-frame-padding.md` closed as superseded. Files: `modules/home/theme.nix`, `tasks/task_036_back-to-breeze-decoration.md`, `tasks/task_034_macos-traffic-light-buttons.md`, `tasks/task_035_aurorae-frame-padding.md`, `TODO.md`. `just check` passes; the evaluated kwinrc for nebula has `library = org.kde.breeze` and no WhiteSur package. Follow-ups: `just switch`, log out and in, check that the title bars are Breeze again.

- **2026-12-21**: WhiteSur title bars no longer overlap neighbour windows: the copied Aurorae theme has its shadow frame removed (paddings 0, shadow off), in all scaled variants too. The frame used to reach 79 px below and 41 px to each side. Ticket: `tasks/task_035_aurorae-frame-padding.md` (done). Files: `modules/home/theme.nix`, `tasks/task_035_aurorae-frame-padding.md`, `TODO.md`. `just check` passes; a test build shows the patched configs. Follow-ups: `just switch`, check the title bars and the second monitor; if the bars look wrong, go back to Breeze.

- **2026-12-21**: Window title bars use the WhiteSur Aurorae theme (macOS red, yellow, green buttons): light variant in light mode, dark variant in dark mode. Button order unchanged (right side, Windows order). Ticket: `tasks/task_034_macos-traffic-light-buttons.md` (done). Files: `modules/home/theme.nix`, `tasks/task_034_macos-traffic-light-buttons.md`, `TODO.md`. `just check` passes; the evaluated kwinrc for nebula has the theme. Follow-ups: `just switch`, check the title bars (log out and in if the theme does not change); decide whether the buttons move to the left like macOS.

- **2026-12-21**: Taskbar settings from the live desktop copied into the config: pins System Settings (first), Luciole, kitty, Firefox, Sonora, Vesktop, Steam (nebula), termius-app; Sober and virt-manager no longer pinned; panel height 36 -> 40; task buttons `taskMaxWidth = "Narrow"`, `highlightWindows = true`. Ticket: `tasks/task_033_taskbar-live-settings.md` (done). Files: `modules/home/plasma-layout.nix`, `tasks/task_033_taskbar-live-settings.md`, `TODO.md`. `just check` passes; the evaluated launcher list for nebula matches the live bar. Follow-ups: `just switch`, check the bar; confirm that Sober and virt-manager are meant to be unpinned.

- **2026-12-21**: Snap Assist reopened: the picker did not show after the first `just switch`. Fixed the geometry detection (the scripting API has no `quickTileMode`) and the overlay setup, but the overlay still does not render in tests, so the feature does not work yet. Ticket: `tasks/task_032_snap-assist.md` (in progress). Files: `modules/home/snap-assist/contents/ui/main.qml`, `modules/home/kzones/Selector.qml` (fixed an error at start). Follow-ups: find why the overlay is not drawn; then `just switch`.

- **2026-12-21**: Snap Assist: after a window takes one half of the screen (Meta+Left/Right, or dragged to the edge), the other half lists the open windows; Enter or a click puts one there, Escape, a click outside or 10 s closes it. Own QML-only KWin script `snapassist` (KWin 6.8, no Snap Assist built in; the known script is Plasma 5 only). Ticket: `tasks/task_032_snap-assist.md` (in progress, parked: the picker overlay is not drawn, see the entry above). Files: `modules/home/snap-assist.nix`, `modules/home/snap-assist/metadata.json`, `modules/home/snap-assist/contents/ui/main.qml`, `modules/home/default.nix`, `tasks/task_032_snap-assist.md`, `TODO.md`. `just check` passes. `just switch` done (2026-12-21), before the fixes. The script is unloaded from the running session. Follow-ups: see the ticket.

- **2026-12-21**: Firefox opens minimized on the main monitor (DP-3, 1080,339) instead of the portrait monitor: fixed-spot rule with `minimized` for every Firefox window, new ones too. Ticket: `tasks/task_031_firefox-minimized-main-monitor.md` (done). Files: `modules/home/window-rules.nix`, `hosts/nebula/default.nix`, `tasks/task_031_firefox-minimized-main-monitor.md`, `TODO.md`. `just check` passes, `just switch` applied. Follow-ups: log out and in, check the Firefox window and Ctrl+N; update the spot if the monitors move.

- **2026-12-21**: Fonts split: UI (Plasma, Noctalia, Discord) in SF Pro Display, terminal and code in JetBrains Mono Nerd Font (Mono variant). GoMono is gone. Fallback to Inter while SF Pro Display is not installed. Ticket: `tasks/task_030_fonts-jetbrains-sf-pro.md` (done). Files: `modules/home/theme.nix`, `modules/home/shell.nix`, `modules/nixos/plasma.nix`, `modules/home/nebula-fetch.nix`, `assets/nebula/render.awk`, `tasks/task_030_fonts-jetbrains-sf-pro.md`, `tasks/task_015_gomono-font.md`, `TODO.md`. `just check` passes. `just switch` applied on nebula; SF Pro Display installed from the user's zip into `~/.local/share/fonts/SF-Pro/` (not in the repo). Follow-ups: log out and in, check Plasma, Kitty, Kate, Noctalia and Discord on screen.

- **2026-12-20**: Stream Deck done: user confirmed all keys work. StreamController pages moved to the renamed repo path `~/projects/nix-config` (scripts and icons). Ticket: `tasks/task_010_streamdeck-keys.md` (done). Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`. Follow-ups (later): name the Headset/IEM outputs, "Discord stream" key has no action, remove the unused Discord plugin.

- **2026-12-20**: Stream Deck: the Discord mute and full-mute keys now send global keybinds (`Ctrl+Alt+Shift+M` = Toggle Mute, `Ctrl+Alt+Shift+H` = Toggle Deafen) through the OS plugin's EasyHotkey, so Discord itself mutes and others see it. Fixed mic and headphones icons (no status). No KDE change needed: XWayland gets Ctrl/Alt/Meta combos by default. Ticket: `tasks/task_010_streamdeck-keys.md` (in progress). Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`. Follow-ups: user sets the two keybinds in Discord and tests them with Discord unfocused.

- **2026-12-20**: Discord is back to Vesktop. The official Discord client from nixpkgs (1.0.171) stops at start with "Cannot find module 'discord_desktop_core'": its `build_info.json` has no `localModulesRoot`, so the modules are never registered. Vesktop's autostart, fixed spot (bottom half of the portrait monitor), taskbar pin, link handler, Quick CSS font and Stream Deck mute script (`DEAFEN_APP` = `vesktop`) are restored. Ticket: `tasks/task_029_discord-replaces-vesktop.md` (done, reverted). Files: `modules/home/apps.nix`, `modules/home/autostart.nix`, `modules/home/plasma-layout.nix`, `modules/home/theme.nix`, `hosts/nebula/default.nix`, `hosts/solar/default.nix`, `scripts/streamdeck-discord-deafen.sh`, `scripts/streamdeck-mic-mute.sh`, `tasks/task_029_discord-replaces-vesktop.md`, `TODO.md`. Follow-ups: `just switch`, then start Vesktop from the launcher.

- **2026-12-20**: Stream Deck: Discord full-mute key back on the script with the headphones status icon (the Discord plugin action from the task_029 test stayed blank, not connected). Page 2: volume down (bottom middle) and volume up (bottom right), 5 % steps capped at 100 %, own speaker −/+ icons. Ticket: `tasks/task_010_streamdeck-keys.md` (in progress). Files: `streamdeck/icons/volume-down.svg`, `streamdeck/icons/volume-up.svg`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`. Follow-ups: user checks the keys on the deck.

- **2026-12-20**: Vesktop replaced by the official Discord client (test, to see whether the StreamController Discord plugin works with it). Login autostart, fixed window spot (bottom half of the portrait monitor), taskbar pin, Discord link handler and the Stream Deck mute script (`DEAFEN_APP` = `discord`) moved over. Vesktop's Quick CSS font is gone (the official client reads no CSS). Ticket: `tasks/task_029_discord-replaces-vesktop.md` (done). Files: `modules/home/apps.nix`, `modules/home/autostart.nix`, `modules/home/plasma-layout.nix`, `modules/home/theme.nix`, `hosts/nebula/default.nix`, `hosts/solar/default.nix`, `scripts/streamdeck-discord-deafen.sh`, `scripts/streamdeck-mic-mute.sh`, `tasks/task_029_discord-replaces-vesktop.md`, `TODO.md`. `just check` passes, `just switch` applied on nebula. Follow-ups: quit Vesktop and log in to Discord; the taskbar pin shows after re-login; check the mute key in a call (stream name `discord`); test the StreamController Discord plugin.

- **2026-12-20**: EasyEffects starts only through its systemd unit: its own "Autostart on login" is pinned off, because the extra `.desktop` autostart raced the unit at login and both exited, so the mic ran unfiltered. `easyeffects-default-source` is now pulled in by `easyeffects.service` (it was dropped at every login by an ordering cycle). Mic preset: gate opens at -42 dB instead of -47 dB (room noise peaks at about -45 dB), rnnoise VAD threshold 80 % instead of 70 %. Ticket: `tasks/task_028_easyeffects-autostart-noise.md` (in progress). Files: `modules/home/audio.nix`, `modules/home/easyeffects/mic.json`, `tasks/task_028_easyeffects-autostart-noise.md`, `TODO.md`. `just check` passes, `just switch` applied. Follow-ups: check after the next login, test background noise in a Discord call.

- **2026-12-20**: Stream Deck icons: black-and-white SVG icons instead of text labels (`streamdeck/icons/`), and status icons for Mic (mic / mic with slash), Discord full mute (headphones / with slash) and Output (monitor speaker / headset / IEM) through a small local StreamController plugin `streamdeck/plugin/dev_lexo_StateKeys` that polls a `status` mode of the scripts. Media keys keep the Media plugin's white icons, album art off. Ticket: `tasks/task_010_streamdeck-keys.md` (in progress). Files: `scripts/streamdeck-*.sh`, `streamdeck/`, `.gitignore`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`. Follow-ups: user checks the icons on the deck; plugin symlink and pages are outside the repo.

- **2026-12-20**: Stream Deck mute keys: the StreamController Discord plugin does not support Vesktop (and needs a Discord developer app), so the keys now run scripts: `streamdeck-mic-mute.sh` (default mic, system-wide) and `streamdeck-discord-deafen.sh` (mic plus Vesktop's call audio, like deafen). Tested with a round trip. Ticket: `tasks/task_010_streamdeck-keys.md` (in progress). Files: `scripts/streamdeck-mic-mute.sh`, `scripts/streamdeck-discord-deafen.sh`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`. Follow-ups: test the deafen key in a call; decide on the "Discord stream" key (not possible with Vesktop).

- **2026-12-20**: Stream Deck: "no decks available" and black keys after boot. Cause: the old nixpkgs StreamController still autostarted (`~/.config/autostart/StreamController.desktop`, written by the app itself) next to the Flatpak, claimed the Mini over libusb (kernel HID driver unbound, `/dev/hidraw0` gone) and then crashed. Stopped it, deleted that autostart file, removed `streamcontroller` from `apps.nix` and declared the Flatpak `com.core447.StreamController` in `flatpak.nix`. Ticket: `tasks/task_010_streamdeck-keys.md` (in progress). Files: `modules/home/apps.nix`, `modules/home/flatpak.nix`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`. `just check` passes. Follow-ups: replug the deck (or rebind usbhid), `just switch`, restart the Flatpak.

- **2026-12-20**: Text files (plain, Markdown, JSON, YAML, ...) open in Kate instead of micro; micro stays `$EDITOR`. The Default Applications dialog cannot save because Home Manager owns `~/.config/mimeapps.list`, so default apps are changed in `apps.nix`. Ticket: `tasks/task_027_kate-default-text-editor.md` (in progress). Files: `modules/home/apps.nix`, `tasks/task_027_kate-default-text-editor.md`, `TODO.md`. Follow-ups: `just switch`, test a `.txt` file.

- **2026-12-20**: Wake-on-LAN on nebula: `enp5s0` (Realtek r8169) had WoL off under Linux (Windows' driver turned it on). Added `networking.interfaces.enp5s0.wakeOnLan.enable` and the NetworkManager default `ethernet.wake-on-lan = magic`. Ticket: `tasks/task_026_wake-on-lan.md` (in progress). Files: `hosts/nebula/default.nix`, `tasks/task_026_wake-on-lan.md`, `TODO.md`. `just check` passes (after `git add -N modules/home/umbriel.nix`, which was untracked WIP). Follow-ups: `just switch`, check with ethtool, test a wake after a NixOS shutdown.

- **2026-12-18**: Stream Deck output key: `scripts/streamdeck-output-cycle.sh` cycles the default output M60 → soundcore Q20i → IEM (skips outputs that are not connected). Tested live, output restored. Ticket: `tasks/task_010_streamdeck-keys.md` (in progress). Files: `scripts/streamdeck-output-cycle.sh`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`. Not on the Stream Deck yet: the plugin install was refused by the auto-mode classifier, so no StreamController plugins or pages exist. Follow-ups: approve the plugin install (OS, Deck, Media), then the pages are written.

- **2026-12-18**: Stream Deck layout recorded from the user's StreamController screenshots (pages 1 and 2): output switch (Edifier M60 → Headset → IEM), Discord stream start, Discord full mute, Discord mic mute, page switch, and on page 2 previous, play/pause, next. The LED switch is dropped. Ticket: `tasks/task_010_streamdeck-keys.md` (in progress). Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`. No config changed yet: StreamController has no config file on nebula. Follow-ups: name the Headset and IEM outputs, say which app the Discord and media keys use, then decide GUI or Nix config.

- **2026-12-18**: Umbriel session on vm-nebula starts Noctalia by itself (`[general] autostart` in `~/.config/umbriel/config.toml`), with the desktop look: dark Catppuccin palette, GoMono font, madeira wallpaper, bar at the top. Ticket: `tasks/task_025_umbriel-noctalia-autostart.md` (in progress: not tested on the VM yet). Files: `modules/home/umbriel.nix` (new), `modules/home/theme.nix`, `modules/home/default.nix`, `hosts/vm-nebula/default.nix`, `tasks/task_025_umbriel-noctalia-autostart.md`, `TODO.md`. `just check` fails only because the new file is not in git yet; `nix flake check --no-build "path:$PWD"` passes, both generated configs validate. Not applied, not committed. Autologin is off on vm-nebula now, so the VM shows the login screen. Follow-ups: `git add -N modules/home/umbriel.nix`, then `just switch` on vm-nebula, log in, pick Umbriel, check the bar.
- **2026-12-18**: Bluetooth icon always shown in the tray (`systemTray.items.shown` in the panel). Ticket: `tasks/task_024_bluetooth-turns-off.md` (in progress: the cause of the adapter turning off is still open). Files: `modules/home/plasma-layout.nix`, `tasks/task_024_bluetooth-turns-off.md`, `TODO.md`. `just check` passes; not applied yet. Follow-ups: `just switch`, re-login, check the icon in the bar; watch `scratchpad/bt-powered.log` for the cause.
- **2026-12-18**: Capture card script and launcher moved from `~/.local/bin` into the repo: uncompressed YUYV 1080p60 instead of MJPEG (green frames), audio loop buffer 120 ms (cut-outs). Ticket: `tasks/task_023_capture-card-glitches.md` (in progress). Files: `modules/home/capture-card.nix` (new), `modules/home/default.nix`, `tasks/task_023_capture-card-glitches.md`. `just check` passes, the profile builds; not applied yet. Follow-ups: `just switch`, start Capture Card from the launcher, test 10 minutes for green frames and audio cut-outs.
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
- Stream Deck: what are the "Headset" and "IEM" outputs, and which app do the Discord and media keys use? (layout in `tasks/task_010_streamdeck-keys.md`)
