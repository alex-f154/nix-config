# task_016: Dragon Player replaces VLC for video

**Status:** done
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** both
**TODO item:** none

## Current state
- VLC is the default for all video types and for audio types in `modules/home/apps.nix` (`vlcTypes`, `vlc` in `home.packages`).
- On `nebula` the VLC window freezes: the picture stops, the sound keeps playing, the mouse disappears inside the window and the window cannot be closed (2026-12-18). Mission Center showed an empty window at the same time, cause not confirmed.
- KWin logged `Failed to allocate a graphics buffer for a swapchain` from boot (00:23) until VLC was killed (08:57). The cause is not confirmed.

## Task
- Make Dragon Player (KDE) the default app for all video file types.
- Audio stays on VLC for now.
- In scope: `modules/home/apps.nix`, this ticket, `TODO.md` progress log.
- Out of scope: fixing the NVIDIA/KWin buffer problem, Mission Center, removing VLC.

## Options
1. **A: Dragon Player (`kdePackages.dragon`)**: KDE's own simple video player, Windows-Media-Player-like. Pro: fits KDE, simple. Con: may show the same GPU problem if the cause is in the NVIDIA rendering path.
2. **B: mpv**: very robust, widely used. Con: no GUI menus, a different style.
3. **C: Haruna**: KDE front end for mpv. Con: extra layer, less common.

- **Decision:** _open_ (write the chosen option and why)

## Progress
- 2026-12-18 [claude] created ticket, started work on option A.
- 2026-12-18 [claude] split `vlcTypes` into `audioTypes` (stay VLC) and `videoTypes` (now Dragon Player, `org.kde.dragonplayer.desktop`); added `dragon` to `home.packages`, VLC kept for audio. `just check` passed. `just switch` needs sudo password, waiting for the user to run it. Files: `modules/home/apps.nix`, `tasks/task_016_dragon-video-player.md`
- 2026-12-18 [claude] first `just switch` failed: `dragon` is not a top-level attribute, fixed to `kdePackages.dragon` in `modules/home/apps.nix`. `just check` passes again. Switch still pending.
- 2026-12-18 [claude] `just build` passes. Built `mimeapps.list` maps `video/mp4`, `video/x-matroska` to `org.kde.dragonplayer.desktop`, audio stays `vlc.desktop`. Not yet switched (needs sudo).
- 2026-12-18 [user] `just switch` activated the NixOS part, but `home-manager-lexo.service` failed: `~/.config/mimeapps.list` is a plain file and the old `mimeapps.list.hm-backup` already exists (both identical, same 3620 bytes). Claude added `xdg.configFile."mimeapps.list".force = true;` in `modules/home/apps.nix`. `just check` and `just build` pass. Switch needs to run again. Files: `modules/home/apps.nix`
- 2026-12-18 [user] asked to remove VLC. Claude removed `vlc` from `home.packages`, sent audio types to Dragon too (`videoTypes ++ audioTypes`), removed the `"VLC"` window rule in `modules/home/window-rules.nix` and updated the Elisa comment in `modules/nixos/plasma.nix`. `just check` and `just build` pass. The new build maps all video and audio types to `org.kde.dragonplayer.desktop`, no VLC left. Files: `modules/home/apps.nix`, `modules/home/window-rules.nix`, `modules/nixos/plasma.nix`
- 2026-12-18 [user] `just switch` succeeded. `xdg-mime` reports `org.kde.dragonplayer.desktop` for `video/mp4` and `audio/mpeg`. `vlc` is no longer on PATH, `dragon` is in the profile. Ticket stays `in progress` until the user tests playback.
- 2026-12-18 [user] tested playback in Dragon Player: "alles passt". Status set to `done`. Progress log entry added to `TODO.md`.

## Open follow-ups
- [x] Verify the video works in Dragon Player on `nebula` (play, seek, close). Tested by the user 2026-12-18.
- [ ] Mission Center showed an empty window at the same time; not part of this ticket, cause not confirmed. Logged in `TODO.md`.
