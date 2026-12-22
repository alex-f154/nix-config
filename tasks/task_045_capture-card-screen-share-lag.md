# task_045: Capture card lags when OBS or Discord record the picture

**Status:** in progress
**Created:** 2026-12-22 | **Updated:** 2026-12-22 | **Owner:** claude
**TODO item:** none

## Current state
- mpv opens the card directly (`/dev/video0`, by-id `usb-MACROSILICON_C8_USB3.0_Video_20210623-video-index0`). The repo module `modules/home/capture-card.nix` (task_023) is not applied yet; the running mpv still uses MJPEG and the old `~/.local/bin/capture-card`.
- A Linux video device can be read by one program at a time. OBS log `~/.config/obs-studio/logs/2026-12-22 12-57-35.txt`: OBS's own "Video Capture Device" on `/dev/video0` fails at 12:57:37 with `Unable to set input 0`, `Device or resource busy`. The user then removed that source and added "Bildschirmaufnahme (PipeWire)" (Monitor source, 2560x1440, BGRA).
- So OBS records the mpv window through the screen-cast path: card, mpv, KWin compositor, PipeWire screen cast, OBS, x264. This path adds the lag seen in the video `/home/lexo/2026-12-22 12-58-07.mp4` (640x360, 60 s): the picture is late while the audio is on time. Discord screen share uses the same path.
- OBS encodes with x264 on the CPU: the log says `[NVENC] Test process failed: nvenc_lib` and `NVENC not supported`. `libnvidia-encode.so` exists in `/run/opengl-driver/lib`, so the cause is not yet known.
- The OBS log says `v4l2loopback not installed, virtual camera not registered`. No virtual camera exists on nebula.
- Audio cut-outs and green frames are task_023. Its fix is in the repo, not applied.

## Task
OBS and Discord should get the card picture without the screen-cast path, and mpv keeps its own window. One reader takes the card; mpv, OBS and Discord read a virtual camera copy.
- In scope: `modules/nixos/capture-card.nix` (new, v4l2loopback module with a `my.captureCard.enable` switch), `modules/nixos/default.nix` (import), `hosts/nebula/default.nix` (switch on), `modules/home/capture-card.nix` (reader and mpv read the loopback), this ticket, `TODO.md` progress log.
- Out of scope: the card's firmware, the Windows side, the OBS NVENC question (follow-up only), changes to the global PipeWire quantum.

## Options
1. **A: Tune the screen-cast path** (smaller window, lower fps, NVENC). Pro: no kernel module. Con: the compositor copy stays, so the lag stays.
2. **B: v4l2loopback copy.** One ffmpeg process reads the card and writes into `/dev/video10` ("Capture Card"). mpv, OBS ("Video Capture Device") and Discord (camera) read that copy. Pro: no compositor in the chain, mpv and OBS see the same picture. Con: a kernel module (reboot after `just switch`), one extra copy step.
3. **C: OBS only, no mpv while recording.** Pro: simplest, like the Windows setup. Con: no separate window while recording, a workflow change.
- **Decision:** B. It keeps the separate mpv window and removes the screen-cast path. Option C is the fallback if v4l2loopback causes trouble.

## Progress
- 2026-12-22 [claude] Ticket opened. Video and OBS log analysed (see Current state). Work starts with option B.
- 2026-12-22 [claude] Option B in the repo: v4l2loopback kernel module with `my.captureCard.enable` (on for nebula), ffmpeg copies the card to `/dev/video10`, mpv reads the copy, OBS and Discord can read it. Files: `modules/nixos/capture-card.nix` (new), `modules/nixos/default.nix`, `hosts/nebula/default.nix`, `modules/home/capture-card.nix`, `TODO.md`. `just check` passes; the Home Manager profile builds and shellcheck passes; the v4l2loopback 0.15.4 module is in the binary cache. Not applied, not tested with the card (the running mpv still holds `/dev/video0`).
- 2026-12-22 [claude] Applied after the user's `just switch` and a reboot: `v4l2loopback` is loaded and `/dev/video10` exists. The Start menu still ran the old script, which reads the card directly; fixed under task_023 (old files moved to `~/.local/share/capture-card-old/`). The copy to `/dev/video10` has not run yet. The user clarified: OBS and Discord record the whole screen (PipeWire screen capture), not the card. That path is the lag. The fix is an OBS source "Video Capture Device" on `/dev/video10` and Discord camera "Capture Card" (open follow-ups below). Files: none in the repo.
- 2026-12-22 [claude] Test results, audio resyncs in the user journal per 90 s (test copies in `~/.local/share/capture-card-test/`, not in the repo): YUYV from the card, 60 fps 120 ms: about 11 per minute; YUYV 30 fps 120 ms: 16; YUYV 30 fps 60 ms: 12; MJPEG direct 60 fps 60 ms: 1; MJPEG in, YUYV copy to `/dev/video10`, 120 ms: 1. Cause: uncompressed YUYV (about 125 MB/s at 30 fps, 250 MB/s at 60) on the card's USB controller starves its audio. Fix: the card is read as MJPEG, the copy stays YUYV. Files: `modules/home/capture-card.nix` (`-input_format mjpeg`). `just check` passes. Not applied; the user's manual test pipeline is running now.
- 2026-12-22 [user] After `just switch`: the picture is less direct than before the changes, the audio still cracks. [claude] Changed to pass-through: ffmpeg copies the card's MJPEG frames unchanged into `/dev/video10` (`-c:v copy`, no decode, no YUYV). Headless test (no mpv): 2 resyncs per 90 s at 120 ms, 3 at 60 ms, ffmpeg about 0.3 % CPU; a frame grabbed from `/dev/video10` has the same brightness as the card (mean 42). mpv and the reader now use `input_format=mjpeg`. Audio crackles are also xruns on the default output (`alsa_output.pci-0000_08_00.4`, ERR 6 in `pw-top`), not on the card (ERR 0). Kept at 120 ms. `just check` passes; not applied. Files: `modules/home/capture-card.nix`, `tasks/task_045_capture-card-screen-share-lag.md`

## Open follow-ups
- [ ] `just switch` (user, sudo), then reboot: the kernel module loads at boot. Check `/dev/video10` exists.
- [ ] Remove the old `~/.local/bin/capture-card` and launcher if Home Manager reports a clash (task_023 follow-up).
- [ ] OBS: remove "Bildschirmaufnahme (PipeWire)", add "Video Capture Device (V4L2)" with `/dev/video10`. Check the lag against mpv.
- [ ] Check that OBS and mpv can read `/dev/video10` at the same time (v4l2loopback should allow several readers, not tested yet).
- [ ] Discord: Settings > Voice & Video > Camera = "Capture Card" (camera, not screen share). Check lag and resolution.
- [ ] OBS NVENC: check why `obs-nvenc.so` fails (`nvenc_lib`), separate follow-up.
