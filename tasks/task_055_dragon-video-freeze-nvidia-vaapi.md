# task_055: Dragon Player freezes and crashes on video (NVIDIA VA-API)

**Status:** done
**Created:** 2027-01-01 | **Updated:** 2027-01-02 | **Owner:** both
**TODO item:** none

## Current state
- Dragon Player (`kdePackages.dragon`, `modules/home/apps.nix`) is the player for all video and audio. Task_016 (2026-12-18) was tested OK by the user.
- Now: sound plays, the picture freezes, then Dragon crashes. User report 2027-01-01, "every kind of video".
- Coredumps in the journal: 4 `SIGABRT` crashes of `.dragon-wrapped` today (2026-12-31 16:14 to 16:37, `coredumpctl list`).
- Stack of the main thread (`coredumpctl info 592558`): Qt Quick render loop `QSGThreadedRenderLoop::polishAndSync` waits, and another thread sits in `nvidia_drv_video.so` (`resolveSurfaces`, `waitSurfaceResolved`, `nvSyncSurface`). That is the NVIDIA VA-API driver (`nvidia-vaapi-driver` 0.0.18) waiting on a hardware-decoded video surface that never resolves.
- The driver is in the system because `hardware.nvidia.videoAcceleration` defaults to `true` (`hardware.graphics.extraPackages`, checked with `nix eval` on nebula). Nothing in the repo sets it.
- Separate, not fixed here: KWin logs `Failed to allocate a graphics buffer for a swapchain` again today (14:10, 14:25). Task_016 had the same log.

## Task
- Stop Dragon from decoding video with the NVIDIA VA-API driver, so playback uses the software decoder.
- In scope: `modules/nixos/nvidia.nix` (NVIDIA module, per-host switch `my.nvidia.enable`), this ticket, `TODO.md`.
- Out of scope: the KWin swapchain errors, Mission Center, other apps.

## Options
1. **A:** `hardware.nvidia.videoAcceleration = false;` in `modules/nixos/nvidia.nix`. Removes the VA-API driver for every app. Pro: one line, no app settings, the cause is removed. Con: Firefox, Discord and other apps lose hardware video decoding and use the CPU (a Ryzen 5700X handles this).
2. **B:** mpv/Dragon setting `hwdec=no` for Dragon only. Pro: other apps keep hardware decoding. Con: Dragon's own config file is not known; the setting could not be checked in the repo without testing it first.
3. **C:** Haruna or mpv instead of Dragon. Pro: different code path. Con: a new app, and the same driver would still be used.

- **Decision:** A. It fixes the one known cause and is declarative. If Firefox or Discord get worse, option B can be tried. Needs `just boot` (driver setting, the user asked for boot).

## Progress
- 2027-01-01 [claude] Ticket created. Journal, `coredumpctl` and the backtrace read. Work started on option A.
- 2027-01-01 [claude] `hardware.nvidia.videoAcceleration = false` in `modules/nixos/nvidia.nix`. `nix eval` on nebula: the VA-API driver is gone from `hardware.graphics.extraPackages`. `just check` passes, `just boot` done. Not tested yet: needs a reboot and a video. Files: `modules/nixos/nvidia.nix`, `tasks/task_055_dragon-video-freeze-nvidia-vaapi.md`, `TODO.md`
- 2027-01-02 [user] After the reboot: Dragon plays without freezing so far, Firefox and Discord video play. Done for now. (No sound in Discord video is a separate, older problem: task_062.) Files: `tasks/task_055_dragon-video-freeze-nvidia-vaapi.md`, `TODO.md`

## Open follow-ups
- [x] `just boot`, reboot, play one MP4 and one MKV in Dragon (play, seek, close). Must not freeze.
- [x] Check Firefox and Discord video still play (software decoding now).
- [ ] KWin `Failed to allocate a graphics buffer for a swapchain` still appears: separate cause, see task_016. Check after the reboot with `journalctl -b -g swapchain`.
