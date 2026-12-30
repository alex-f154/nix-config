# task_052: Capture card with Switch and PS5: picture stripes and audio resyncs

**Status:** in progress
**Created:** 2026-12-28 | **Updated:** 2026-12-28 | **Owner:** claude
**TODO item:** none

## Current state
- The card's picture was MJPEG 1920x1080 60 fps (`modules/home/capture-card.nix`). The card's JPEG frames were damaged: the log showed `mjpeg: error count: 66`, `overread` and `error y=.. x=..`. The copy to `/dev/video10` uses `-c:v copy`, so the damaged frames reached mpv, OBS and Discord as purple stripes about every 10 s.
- Uncompressed 1080p60 (YUYV) on the same USB link produced about 11 PipeWire resyncs per minute (task_023, task_045). Resyncs on the default output (`front:1p`, the Edifier M60) are the stutter and the wrong pitch.
- Cause of the resyncs: the card's audio node (`alsa_input.usb-MACROSILICON_C8_USB3.0_...`) had `priority.driver = 2109`, the onboard output `1009`. So the card drove the PipeWire graph and the output followed its clock.
- The card is on the chain `4-2` (ASM107x) → `4-2.4` now, after the replug at 19:37 (before 19:16 it was on `2-2`).

## Task
The Nintendo Switch and the PS5 both work through the UGREEN HDMI switch (3 in, 1 out) and the card. Picture and sound must be clean with both.
- In scope: `modules/home/capture-card.nix` (card read as YUYV 720p60, copy and mpv changed to match), `hosts/nebula/default.nix` (WirePlumber rule: lower driver priority for the card only), this ticket, `TODO.md` progress log.
- Out of scope: the card's firmware, global PipeWire quantum (affects every app), the Windows side, the USB cable.

## Options
1. **A: 1080p60 MJPEG and a filter for damaged frames.** Pro: keeps 1080p. Con: ffmpeg `-c:v copy` cannot drop bad frames; a re-encode costs CPU.
2. **B: 720p60 YUYV for the picture, card's clock lower than the output.** Pro: about half the USB load of 1080p60, no JPEG step, the output drives the graph. Con: picture is 720p (the card's 1080p is lost).
3. **C: 1080p30 YUYV.** Pro: same USB load as B at full size. Con: 30 fps, not smooth for PS5 and Switch games at 60 fps.
- **Decision:** B. 720p is the best trade-off for PS5 and Switch games at 60 fps. The audio fix is the driver priority of the card, which is a separate cause, so it goes into the same change.

## Progress
- 2026-12-28 [claude] Ticket opened. Diagnosis from the live logs: MJPEG errors and resyncs on `front:1p`; the card node has priority 2109 vs 1009 for the output. Files: none yet.
- 2026-12-28 [claude] Picture: `videoSize = "1280x720"`, ffmpeg reads `-input_format yuyv422`, mpv reads without a forced format. Files: `modules/home/capture-card.nix`. Tested with the new build: no MJPEG error lines in 3 min, picture window running.
- 2026-12-28 [claude] Audio: WirePlumber rule `52-nebula-capture-card-clock` sets `priority.driver = "500"` for the card only. Live test with a user-level copy (`~/.config/wireplumber/wireplumber.conf.d/52-capture-card-clock.conf`) and `systemctl --user restart wireplumber`: 0 resyncs in 90 s (was about 11 per minute). Files: `hosts/nebula/default.nix`. `just check` passes; `nixos-rebuild build` passes; the rule is in the built WirePlumber config.
- 2026-12-28 [claude] One burst of USB errors on the card (`uvcvideo ... -71`) at 19:49 and 32 empty frames (`Dequeued v4l2 buffer contains 0 bytes`) in the same minute, none in the following 90 s. Cause not known; to watch.
- 2026-12-28 [claude] Realtime was already on: PipeWire, WirePlumber and the loopback run their data threads at SCHED_RR priority 20 (rtkit). The sound problem is clock drift, not scheduling. After the priority change the resyncs moved to the card itself (`front:2c`, about 18 per 2 min). Added `api.alsa.headroom = "2048"` for the card (test copy: 0 resyncs in 2 min). Files: `hosts/nebula/default.nix`, `tasks/task_052_capture-card-720p-audio-clock.md`. `just check` and the nebula build pass.
- 2026-12-28 [claude] Hang: the card stopped delivering frames at about 19:51 (after the USB error at 19:49); ffmpeg and mpv waited, the window did not close. Processes stopped by hand. The script does not detect a stalled stream yet (see follow-ups).


## Open follow-ups
- [x] `just switch` (user, needs sudo), then `rm ~/.config/wireplumber/wireplumber.conf.d/52-capture-card-clock.conf` (done 2026-12-28, the active config carries the rule from the system) (the test copy of the rule; the switch replaces it).
- [ ] User: picture with PS5 and Switch at 720p (no stripes); sound from the Line In: check it with the picture on for 10 minutes. After `just switch`, stop the leftover test loop (`pw-loopback -C 4746`) or log out.
- [ ] If the empty-frame warnings come back: check `journalctl -k -b | grep uvcvideo` for the card; try another port directly on the board.
- 2026-12-28 [user] With the card's audio only (video copy stopped): still cracking and wrong pitch, unlistenable. Unplugging the Line In cable did not change it. [claude] Decision: the sound comes from the PC's Line In (the card's audio-out cable goes there), not from the card's USB audio. The picture stays on USB. Files: `modules/home/capture-card.nix` (audio source `audioIn`, `pw-loopback` from the Line In). `just check` and the nebula build pass. [user] Line In: no more cracking, volume ok after lowering the Line In source to 20 % and the Edifier to 10 %.
