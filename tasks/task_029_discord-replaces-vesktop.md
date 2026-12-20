# task_029: Official Discord replaces Vesktop (test)

**Status:** done
**Created:** 2026-12-20 | **Updated:** 2026-12-20 | **Owner:** both
**TODO item:** none

## Current state
- Vesktop is the Discord client: `modules/home/apps.nix` (package, `x-scheme-handler/discord`).
- Vesktop has everything else that is Discord-specific in the repo:
  - login autostart `~/.config/autostart/vesktop.desktop`: `modules/home/autostart.nix` (option `my.autostart.vesktop`, off on solar in `hosts/solar/default.nix`);
  - fixed spot bottom half of the portrait monitor: `my.fixedWindows.Vesktop` in `hosts/nebula/default.nix` (WM class `vesktop`);
  - taskbar pin `vesktop`: `modules/home/plasma-layout.nix`;
  - own launcher entry with the Discord icon and Quick CSS font: `modules/home/theme.nix` (`xdg.desktopEntries.vesktop`, `vesktop/settings/quickCss.css`);
  - Stream Deck mute script uses PipeWire `application.name = "vesktop"`: `scripts/streamdeck-discord-deafen.sh` (default `DEAFEN_APP`).
- Vesktop's own settings are in `~/.config/vesktop/settings.json` (tray, minimize to tray, hardware acceleration, arRPC). They are not in the repo and stay on disk.
- Reason for the test: the StreamController Discord plugin does not work with Vesktop (see `tasks/task_010_streamdeck-keys.md`). The question is whether the plugin works with the official Discord client.

## Task
Swap Vesktop for the official Discord client (nixpkgs `discord`) on nebula, and carry over what the repo sets for Vesktop: login autostart, fixed window spot, taskbar pin, mime handler, Stream Deck mute script. In scope: all files above. Out of scope: the StreamController plugin itself, Discord's own settings (not in Nix), the Vesktop data in `~/.config/vesktop` (not deleted).

Known losses: the Vencord Quick CSS font (official Discord does not read custom CSS, so the font cannot be set without a client mod). The Discord logo needs no override: the nixpkgs desktop file already uses it.

## Options
1. **A:** Keep Vesktop installed next to Discord and switch between them. Pro: no loss. Con: two clients, the Stream Deck script and taskbar pin must pick one.
2. **B:** Replace Vesktop with Discord everywhere in the repo, delete the Vesktop-only look and CSS. Pro: one client, clear test. Con: the Vencord font is gone; going back means a `git revert`.
- **Decision:** B. The user asked for a swap for the test. The old state is in git history.

## Progress
- 2026-12-20 [claude] Ticket created, work started. Files: `tasks/task_029_discord-replaces-vesktop.md`
- 2026-12-20 [claude] Vesktop replaced by nixpkgs `discord` (1.0.171) in `modules/home/apps.nix`. Autostart renamed to `my.autostart.discord` (`modules/home/autostart.nix`, `hosts/solar/default.nix`). Fixed spot `my.fixedWindows.Discord` with WM class `^discord$` (`hosts/nebula/default.nix`); taskbar pin `discord` (`modules/home/plasma-layout.nix`); mime handler `discord.desktop` (`apps.nix`). Removed the Vesktop launcher entry and the Quick CSS font (`modules/home/theme.nix`). Stream Deck deafen script default app is now `discord` (`scripts/streamdeck-discord-deafen.sh`, `scripts/streamdeck-mic-mute.sh` comment). `just check` passes. `just switch` on nebula succeeded. Checked: `~/.config/autostart/discord.desktop` written, `vesktop.desktop` removed, KWin rule `fixed-discord` at 0,960 1080x960, `discord` on PATH. Not checked: taskbar pin (plasma reads it at the next login), the Stream Deck app name in a call. Stale: the old `[fixed-vesktop]` group stays in `~/.config/kwinrulesrc` (not used, harmless). Vesktop still ran at the time of the switch (PID 2573, from login).
- 2026-12-20 [claude] Reverted to Vesktop, the user dropped the test. The official client crashes at start: the nixpkgs build has no `localModulesRoot` in `build_info.json`, so `discord_desktop_core` is never registered (`registerLocalModulePaths` in `app.asar`). Tried: links in `~/.config/discord/module_data` (no effect, removed again) and `NODE_PATH` (no module error, but Discord quits after a few seconds). Files: `modules/home/apps.nix`, `modules/home/autostart.nix`, `modules/home/plasma-layout.nix`, `modules/home/theme.nix`, `hosts/nebula/default.nix`, `hosts/solar/default.nix`, `scripts/streamdeck-discord-deafen.sh`, `scripts/streamdeck-mic-mute.sh`, `tasks/task_029_discord-replaces-vesktop.md`. The follow-ups below are moot; the status stays `done`.

## Open follow-ups
- [ ] After `just switch`: quit Vesktop completely (tray: Quit), then start Discord and log in again (its settings start empty).
- [ ] Discord's own settings: "Open Discord on startup" and "Start minimized" are set in Discord, not in Nix. Vesktop had `autoStartMinimized: false`.
- [ ] Check the Stream Deck mute key during a Discord call: the stream name must be `discord` (`wpctl status`, `application.name`). If not, set `DEAFEN_APP` in `scripts/streamdeck-discord-deafen.sh`.
- [ ] Test the StreamController Discord plugin with the official client (user).
- [ ] Remove `~/.config/vesktop` by hand when Vesktop is no longer needed (not done by Claude, it holds the old login).
