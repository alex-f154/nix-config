# task_023: Capture card audio cuts out and green frames

**Status:** in progress
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** none

## Current state
- The capture card (MACROSILICON C8 USB3.0 Video, USB 3, `4-2.4`) is started by a hand-written script `~/.local/bin/capture-card` (not in the repo) and the launcher `~/.local/share/applications/capture-card.desktop` (not in the repo).
- The script runs `mpv --profile=low-latency` with `input_format=mjpeg` at 1920x1080 60 fps. The card's MJPEG frames are sometimes damaged: mpv logs `mjpeg: EOI missing`, `overread` and `error y=.. x=..` (2026-12-18 15:11, 15:14, 15:16). A damaged JPEG shows as a green block or a green frame.
- The card lists uncompressed `YUYV` at 1920x1080 60 fps as well (`v4l2-ctl --list-formats-ext`), so MJPEG is not needed. Uncompressed YUYV has no JPEG decode step that can fail.
- Audio: the script bridges the card's audio to the default output with `pw-loopback -C <serial> -l 60`. The card has its own clock. In `pw-top` the card's node is its own driver (quantum 2048 at 48 kHz), and the loopback (quantum 2880) connects it to the onboard output. While the loopback runs, PipeWire logs 38 `spa.alsa: front:1p: follower ... resync` lines (15:11 to 15:20). Without the loopback there were none this boot. These resyncs match the cut-outs.
- Realtime: `security.rtkit.enable = true` (`modules/nixos/audio.nix`). `ps -L` shows PipeWire's `data-loop.0` at `RR` priority 20, and rtkit logs the threads of PipeWire, WirePlumber and `pw-loopback` as RT. So PipeWire runs with realtime. mpv runs with normal priority.
- USB: the card sits behind two hubs (`ASM107x` at `4-2`, then `GenesysLogic` at `4-2.1`, the card on port `4-2.4`). Link power management is off for the card (`LPM exit latency is zeroed`). No USB reset or disconnect errors in the kernel log this boot.

## Task
Make the capture card's picture and audio run reliably: no green frames, no audio cut-outs. The script goes into the repo so it is declarative.
- In scope: `modules/home/capture-card.nix` (new, the script and the launcher), `modules/home/default.nix` (import), this ticket, `TODO.md` progress log.
- Out of scope: the Windows-side setup, the card's firmware, changes to the global PipeWire quantum (that affects every app).
- Physical test on the hub chain (move the card to a port directly on the board) is a follow-up for the user.

## Options
1. **A: Keep MJPEG, add a retry or filter.** Pro: nothing else changes. Con: the damaged frames still reach the picture.
2. **B: Switch to uncompressed YUYV 1080p60** (what the card lists) and keep the pw-loopback audio path. Pro: removes the JPEG step where the green frames appear. Con: about 250 MB/s over USB, so more bandwidth load on the hub chain.
3. **C: B + a longer loopback buffer (60 ms to 120 ms)** plus the script in the repo. Pro: addresses both symptoms. Con: audio arrives about 60 ms later than before, relative to the picture.
- **Decision:** C. The video change targets the green frames directly. The longer buffer targets the audio resyncs, which come from two clock domains. If YUYV at 60 fps stutters on the hub chain, set `fps` to 30 in the module. The buffer length is one value in the module, so it can be tested and changed quickly.

## Progress
- 2026-12-18 [claude] Ticket opened. Diagnosis: green frames are MJPEG decode errors from the card (mpv log); audio resyncs appear only while the `pw-loopback` bridge runs; PipeWire already runs with RT via rtkit. Files: none yet.
- 2026-12-18 [claude] New module with the script and launcher moved from the home directory into the repo: YUYV 1080p60 (no JPEG), loopback 120 ms, values as `fps` and `loopMs` at the top. Files: `modules/home/capture-card.nix` (new), `modules/home/default.nix` (import). `git add -N` for the new file so Nix sees it. `just check` passes; the Home Manager profile builds, so shellcheck passed on the script. Not applied yet, not tested with the card: the running `~/.local/bin/capture-card` still uses the old settings.

## Open follow-ups
- [ ] `just switch` (user, needs sudo). Remove the old `~/.local/bin/capture-card` and `~/.local/share/applications/capture-card.desktop` if Home Manager reports a clash.
- [ ] Test by ear and eye: no green frames over 10 minutes; `journalctl --user -b -u pipewire | grep -c resync` stays near zero.
- [ ] If the picture stutters at 60 fps: set `fps = 30`.
- [ ] If the cut-outs stay: try the card on a rear port directly on the board, not via the hubs.
