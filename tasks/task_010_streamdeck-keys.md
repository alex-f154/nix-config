# task_010: Customize the Stream Deck Mini keys

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-20 | **Owner:** both
**TODO item:** Stage 4: Stream Deck (Mini, StreamController)

## Current state
- Elgato Stream Deck Mini (`0fd9:0063`) is connected to nebula. Its device node `/dev/hidraw0` has a uaccess ACL for user `lexo`, so StreamController can reach it without a udev rule.
- StreamController 1.5.0 beta 14 is installed as a user app: `modules/home/apps.nix` (line 53, `streamcontroller # streamdeck`). It is the Nix package, not the Flatpak `com.core447.StreamController`.
- No StreamController config exists on nebula (checked 2026-12-18: no `StreamController` folder under `~/.config`, `~/.local/share` or `~/.var/app`). The 2026-12-18 screenshots of the app's GUI (pages 1 and 2) are the only record of the layout, so they are copied into the Layout section below.
- Audio outputs connected now (`wpctl status`, 2026-12-18): `Edifier M60` (`alsa_output.pci-0000_08_00.4.analog-stereo`) and `soundcore Q20i` (`bluez_output.B0_38_E2_54_99_69.1`). No output named "Headset" or "IEM" is connected at the moment.
- Helpers that keys could call: `dictate` (`modules/home/dictation.nix`, Meta+H), `wpctl` (PipeWire volume and mute). `playerctl` is not installed (the media keys on page 2 need it or another MPRIS control).

## Task
- Set the 6 keys of the Stream Deck Mini (icon and action per key) to the layout below.
- In scope: key layout and actions, and any package a key needs (for example `playerctl` in `modules/home/apps.nix`).
- Out of scope: other Stream Deck models, plugins that need an account.

## Layout (from the user's screenshots, 2026-12-18)
The keys are a 3 x 2 grid. Rows are listed top to bottom.

**Page 1**
| Key | Action | Icon |
|---|---|---|
| 1 (top left) | Output switch, loops through the outputs: Edifier M60 → Headset → IEM → Edifier M60 | speakers |
| 2 (top middle) | Discord: start stream | monitor |
| 3 (top right) | LED switch: **dropped** by the user, leave empty | (LED icon) |
| 4 (bottom left) | Switch to page 2 | stacked windows with arrows |
| 5 (bottom middle) | Discord: full mute | headphones with slash |
| 6 (bottom right) | Discord: mic mute only | mic with slash |

**Page 2**
| Key | Action | Icon |
|---|---|---|
| 1 | Previous track | previous |
| 2 | Play / pause | play-pause |
| 3 | Next track | next |
| 4 (bottom left) | Switch back to page 1 | stacked windows with arrows |
| 5, 6 | empty | - |

Open detail: the screenshots do not show which tool sends the Discord and media actions (the StreamController Discord and media plugins, or shell commands). Discord keys: the Discord app or Vesktop (installed here, `modules/home/apps.nix`). Media keys: `playerctl` or a plugin.

## Options
1. **A: Configure in the StreamController GUI.** Pro: quick, the app checks the actions. Con: the layout is GUI state, not in the repo (same as task_009).
2. **B: Write the layout as Nix (home-manager `xdg.configFile`).** Pro: reproducible on every machine, lives in the repo. Con: the settings format of this beta app has to be worked out from its source first, and a format change can break it.
- **Decision:** A. The pages live in StreamController's data folder (GUI state); the parts worth versioning (scripts, icons, the `dev_lexo_StateKeys` plugin) are in the repo. B only if the layout should follow the repo to other machines.

## Progress
- 2026-12-17 [claude] Ticket opened. Checked the device, permissions and the installed app (see Current state). No config changed yet. Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`
- 2026-12-18 [claude] Layout taken from the user's StreamController screenshots (pages 1 and 2), see Layout. The key choice blocker is gone. Checked: no StreamController config on disk, the Output names and the `wpctl` sinks. No config changed yet. Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`
- 2026-12-18 [claude] Output cycle script for the "Output" key: `scripts/streamdeck-output-cycle.sh` cycles M60 → soundcore Q20i → IEM and skips outputs that are not connected. Tested live: M60 → Q20i → M60, output restored to Q20i afterwards. Files: `scripts/streamdeck-output-cycle.sh`, `tasks/task_010_streamdeck-keys.md`.
- 2026-12-18 [claude] Attempt to install the StreamController plugins OS, Deck and Media (official repos, 1.5.0-beta commits from the store list) into `~/.var/app/com.core447.StreamController/data/plugins` and write the two pages. Blocked by the auto-mode classifier before anything ran; nothing was created. Pages not written.
- 2026-12-18 [claude] Started `streamcontroller -b` to see the keys. The keys stay dark because the app never opens the Mini: at startup `main.py` fails with `AttributeError: DeviceManager has no attribute USB_VID_ELGATO`, and the app process holds no `/dev/hidraw` handle. Cause: the Nix package (StreamController 1.5.0-beta.14) expects a newer StreamDeck library than `streamcontroller-streamdeck` 0.2.1 in nixpkgs (its constants are `USBVendorIDs`/`USBProductIDs`). The app created `~/.config/autostart/StreamController.desktop` on its own. Files: none in the repo. Log: `scratchpad/streamcontroller.log`.
- 2026-12-18 [claude] Switched to the Flathub build `com.core447.StreamController` (1.5.0-beta.16, user install, `flatpak install --user`). Its sandbox has `--device=all` and `org.freedesktop.Flatpak`, which the OS plugin needs (`flatpak-spawn --host`). The Nix package is no longer used; it is still listed in `modules/home/apps.nix`. The Stream Deck Mini opens now (serial `A00DA6041I3W`). Page 1 loads with the labels. Files outside the repo: `~/.var/app/com.core447.StreamController/data/pages/Page1.json`, `Page2.json`, `settings/pages.json`.
- 2026-12-18 [claude] The Mini was held by a Wine test from another Claude session (`winedevice.exe` on `/dev/hidraw3`, `notepad.exe` under `~/.claude-work`). I did not stop it. It can block the deck again while it runs.
- 2026-12-20 [claude] After boot the Flatpak said "no decks available" and the keys were black. Cause: two StreamControllers autostarted, the Flatpak and the old Nix package (`~/.config/autostart/StreamController.desktop`, `Exec=streamcontroller -b`, which the Nix app rewrites on every start). The Nix one opened the Mini over libusb (`/dev/bus/usb/001/004`, the interface driver became `usbfs`, `/dev/hidraw0` vanished), then crashed in `set_brightness` (TransportError) but kept the handle. Stopped `app-StreamController@autostart.service`, deleted that autostart file. The interface stays unbound until the deck is replugged or `usbhid` is rebound (needs root). Removed `streamcontroller` from `apps.nix`, declared the Flatpak in `flatpak.nix` (all hosts, like the Nix package before). `just check` passes. Files: `modules/home/apps.nix`, `modules/home/flatpak.nix`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`
- 2026-12-20 [claude] User replugged the deck (it sits on the USB-C dock, `1-1.4` behind hub `05e3:0610`). Started the Flatpak: it loads Page1 on deck `A00DA6041I3W`. Note: the Flatpak also claims the Mini over libusb (driver `usbfs`, `/dev/hidraw0` gone while it runs); that is normal for StreamController. The bug was the second instance holding it. Roblox Studio (Wine/Vinegar) had opened `/dev/hidraw0` right after the replug; StreamController's libusb claim pushes it off. No plugins are installed yet (log: `com_core447_DeckPlugin::ChangePage` and `com_core447_OSPlugin::RunCommand` not found). Files: `tasks/task_010_streamdeck-keys.md`
- 2026-12-20 [claude] Mute keys did nothing: they had only labels, and the installed Discord plugin (`com_grantabell_StreamControllerDiscordPlugin`) cannot work here. Its README says Vesktop is not supported (the user runs Vesktop 1.7.2), it needs a Discord developer app (client ID and secret), and it fails to start (`Cannot close a running event loop`). Instead: `scripts/streamdeck-mic-mute.sh` toggles the default microphone system-wide; `scripts/streamdeck-discord-deafen.sh` mutes or unmutes the mic plus all Vesktop output streams (`application.name = "vesktop"`, these only exist in a call) together. Tested both with a round trip (target stream set to Spotify via `DEAFEN_APP`, since no call was active); other streams were not touched. Keys bottom middle and bottom right of Page1 now run them (OS plugin RunCommand). Files: `scripts/streamdeck-mic-mute.sh`, `scripts/streamdeck-discord-deafen.sh`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`; outside the repo `~/.var/app/com.core447.StreamController/data/pages/Page1.json` (backup in the session scratchpad)
- 2026-12-20 [claude] Icons in black and white instead of text labels, and status icons. Own SVG icons (white round strokes, matching the Media plugin's white glyphs) in `streamdeck/icons/`. New local plugin `streamdeck/plugin/dev_lexo_StateKeys` (action "State Command": runs a host command on press, runs a status command once a second and shows the icon mapped to its first word), symlinked into `~/.var/app/com.core447.StreamController/data/plugins/`. The scripts got a `status` mode: mic `muted|on`, Discord `deaf|on`, output `m60|headset|iem|other`. The Discord full mute now keeps its state in `$XDG_RUNTIME_DIR/streamdeck-deafened` (so mic mute alone does not show it as muted), and while it is on, `status` also mutes Vesktop streams that start later. Unmuting the mic during a full mute ends it (as in Discord). The mic and Discord notifications are dropped (the icon shows the state); the output key still notifies. Page1: Output, Discord mute and Mic run on the plugin; Page key and "Discord stream" have static icons (page media). Page2: Media plugin with `show_thumbnail` and `show_label` off (no colored album art), page key icon. Tested the scripts with a round trip; the plugin loads without errors and polls the status. Bug fixed on the way: a field named `self.state` overwrote ActionCore's state index. Files: `scripts/streamdeck-mic-mute.sh`, `scripts/streamdeck-discord-deafen.sh`, `scripts/streamdeck-output-cycle.sh`, `streamdeck/icons/*.svg`, `streamdeck/plugin/dev_lexo_StateKeys/`, `.gitignore`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`; outside the repo `Page1.json`, `Page2.json`, plugin symlink
- 2026-12-20 [claude] User saw only the two static icons. Cause: `set_media` from an action is silently ignored unless the key state has `"image-control-action": 0` (the GUI adds it with the action; the hand-written pages did not). Added it to every key with an action on both pages (also fixes the Media keys on page 2). The plugin now only caches a state after the icon was really set (otherwise it retries next tick) and logs `StateKeys: key <key> -> <state>`. Verified in the log: Output `m60`, Discord `on`, Mic `on`; a live mic toggle showed `muted` then `on` within a second. Files: `streamdeck/plugin/dev_lexo_StateKeys/actions/StateCommand.py`, `tasks/task_010_streamdeck-keys.md`; outside the repo `Page1.json`, `Page2.json`
- 2026-12-20 [claude] Discord mute key now targets the official Discord client (`DEAFEN_APP` default `discord`), see `tasks/task_029_discord-replaces-vesktop.md`. Files: `scripts/streamdeck-discord-deafen.sh`, `scripts/streamdeck-mic-mute.sh`, `tasks/task_010_streamdeck-keys.md`.
- 2026-12-20 [claude] The Discord key (page 1, bottom middle) had been switched to the Discord plugin action `Deafen` during the task_029 test and stayed blank (plugin not connected: Discord not running, no developer-app client ID/secret). User chose the script: the key is back on `dev_lexo_StateKeys` with `streamdeck-discord-deafen.sh`, icon shows `on`. Page 2 got volume keys: bottom middle volume down, bottom right volume up (OS plugin RunCommand `wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-` / `5%+`, capped at 100 %), icons `streamdeck/icons/volume-down.svg`, `volume-up.svg`. Tested the command up and down (0.40 → 0.45 → 0.40). Files: `streamdeck/icons/volume-down.svg`, `streamdeck/icons/volume-up.svg`, `tasks/task_010_streamdeck-keys.md`, `TODO.md`; outside the repo `Page1.json`, `Page2.json`
- 2026-12-20 [claude] User decision: both Discord keys send global keybinds, so people in Discord see mute and full mute (the scripts only made the user silent, Discord showed nothing). Page 1 bottom middle sends `Ctrl+Alt+Shift+H` (Discord: Toggle Deafen, headphones icon), bottom right `Ctrl+Alt+Shift+M` (Discord: Toggle Mute, mic icon), via OS plugin `EasyHotkey` (virtual keyboard `stream-controller-os-plugin`, works in the Flatpak: user has an ACL on `/dev/uinput`). Both combos are free in `~/.config/kglobalshortcutsrc` (`Ctrl+Alt+Shift+D` is taken by KZones). KDE passes key combinations with Ctrl/Alt/Meta to XWayland apps by default (`kwinrc [Xwayland] XwaylandEavesdrops`, default `Combinations` per `kwin.kcfg`), and nixpkgs Discord runs on XWayland (no `NIXOS_OZONE_WL` in the repo), so no KDE change is needed. Trade-off accepted: the two keys show fixed icons, no status (a keybind cannot read Discord's state). The scripts `streamdeck-mic-mute.sh` and `streamdeck-discord-deafen.sh` stay in the repo as a fallback but no key uses them now. Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`; outside the repo `Page1.json` (previous version in the session scratchpad)
- 2026-12-20 [claude] The repo folder was renamed to `~/projects/nix-config` (remote `alex-f154/nix-config`). Rewrote the absolute paths in `Page1.json` and `Page2.json` (scripts, icons) from `nixos-desktop` to `nix-config`; the plugin symlink already pointed to the new path. All referenced paths exist, the Output key shows `m60` again. User confirmed the keys work ("hat gepasst"); ticket closed. `just check` passes. Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`; outside the repo `Page1.json`, `Page2.json`

## Open follow-ups
- [x] User: set "Toggle Mute" = `Ctrl+Alt+Shift+M` and "Toggle Deafen" = `Ctrl+Alt+Shift+H` in Discord and test them (2026-12-20, works).
- [x] User: check the icons on the deck and press each key once (2026-12-20, works).
- [x] User: replug the Stream Deck, restart the Flatpak and check that the Mini shows up (2026-12-20, detected).
- [x] User: `just switch`, so the Nix StreamController leaves the app menu (2026-12-20, `streamcontroller` is no longer on PATH).
- [x] User: install the plugins OS, Deck and Media in StreamController's Store (2026-12-20, done).
- [x] Declare the Flatpak in `modules/home/flatpak.nix` and remove `streamcontroller` from `modules/home/apps.nix` (2026-12-20).
- [x] Start on login: the Flatpak starts itself through `~/.config/autostart/com.core447.StreamController.desktop` (daemon mode); the Nix entry is gone (2026-12-20).
- [x] Which app the Discord keys use: official Discord via keybinds (2026-12-20).
- [x] Decide: GUI config (A) or Nix config (B): A (2026-12-20).
- [x] Configure the keys, test each key once, then run `just check` (2026-12-20).
- [ ] Later, not part of this ticket: name the "Headset" and "IEM" outputs. "soundcore Q20i" is the assumed Headset in `scripts/streamdeck-output-cycle.sh`; the IEM is not connected.
- [ ] Later, not part of this ticket: "Discord stream" key has an icon but no action (Go Live has no keybind in Discord).
- [ ] Later, not part of this ticket: remove the StreamController Discord plugin from the Store if it is not used (it errors at every start).
- Note: when adding a key by hand in the page JSON, give its state `"image-control-action": 0`, or action icons stay blank.
- Note: the plugin symlink and the pages live outside the repo. A new machine needs `ln -s <repo>/streamdeck/plugin/dev_lexo_StateKeys ~/.var/app/com.core447.StreamController/data/plugins/` and the pages.
