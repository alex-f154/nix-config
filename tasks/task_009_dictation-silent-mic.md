# task_009: Dictation (Meta+H) outputs only [MUSIK]

**Status:** in progress: the EasyEffects input is set to the USB condenser mic. Still open: `just switch` and a speech test of Meta+H.
**Created:** 2026-12-17 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** none

## Current state
- Meta+H runs `dictate` (`modules/home/dictation.nix`): it records with `pw-record` from the default source and transcribes with whisper.cpp (`-l de`).
- The default source is `easyeffects_source`, the EasyEffects mic chain (`modules/home/audio.nix`).
- Root cause (checked 2026-12-17): EasyEffects input device is `alsa_input.usb-MACROSILICON_C8_USB3.0_Video_20210623-02.analog-stereo` in `~/.config/easyeffects/db/easyeffectsrc` (`inputDevice=`, file changed 17:13). That is the C8 USB3.0 capture card, not the microphone. The chain has no input link, so `easyeffects_source` delivers digital silence (peak 0). Whisper turns silence into `[MUSIK]`.
- The real microphone is `alsa_input.usb-DCMT_Technology_USB_Condenser_Microphone_214b206000000178-00.mono-fallback`. It delivers signal (room noise peak about 170). It was the top entry in `~/.local/state/wireplumber/default-nodes`.
- `dictate` strips only `[BLANK_AUDIO]`, so any other whisper tag (`[MUSIK]`, `[Musik]`, ...) is pasted as text. It also does not notice a silent recording and pastes the hallucination anyway.

## Task
- Make `dictate` detect a dead input (recording with no signal) and tell the user with a notification, instead of pasting text.
- Strip all bracketed whisper tags (`[...]`), not only `[BLANK_AUDIO]`.
- Fix the runtime EasyEffects input device so the mic chain gets the USB condenser mic again.
- In scope: `modules/home/dictation.nix`, the EasyEffects runtime setting on this PC.
- Out of scope: making the EasyEffects input device declarative in Nix (it is GUI state today), changing the whisper model, changing the Plasma shortcut.

## Options
1. **A: Fix only the EasyEffects input device.** Pro: one setting, the mic chain works again. Con: the next wrong device gives the same silent `[MUSIK]`.
2. **B: Only harden `dictate`** (silence check, strip all tags). Pro: the failure becomes visible. Con: dictation still does not work.
3. **C: A + B.** Pro: works now and fails visibly in future. Con: two changes.
- **Decision:** C. Option B is in the repo (`dictate`). Option A is done on this PC (EasyEffects config, runtime state, not in the repo).

## Progress
- 2026-12-17 [claude] Ticket opened. Root cause found: EasyEffects input device is the C8 capture card (silent), not the USB condenser mic. Last recording `/run/user/1000/dictation.wav` has peak 0.
- 2026-12-17 [claude] Repo: `dictate` stops with a "No sound from the microphone" notification when the recording peak is below 64, and strips every bracketed whisper tag (`[...]`). Added `gawk` to its inputs. Files: `modules/home/dictation.nix`. `just check` passes. Unit-checked in bash: silent WAV -> stop, mic WAV (peak 174) -> whisper, `[MUSIK] Kombination` -> `Kombination`.
- 2026-12-17 [claude] Runtime, not in repo: set `inputDevice` in `~/.config/easyeffects/db/easyeffectsrc` to the USB condenser mic (backup `easyeffectsrc.bak-task009`) and restarted EasyEffects. After the restart the chain still links the webcam card (`pw-link -l`). The cause is not in any config file I found (checked EasyEffects ini, dconf, WirePlumber state). Manually relinking the chain was not possible because the chain nodes only exist while something records.
- 2026-12-17 [claude] `just switch` not run (needs sudo). Meta+H is therefore not verified end to end.
- 2026-12-17 [user] Fixed the input in EasyEffects: Menu > Preferences > PipeWire > General > Device Management: "Use default input" off, Name "USB Condenser Microphone Mono". [claude] Checked: `pw-link -l` shows the USB mic feeding `ee_sie_rnnoise`, and `easyeffects_source` now has signal (peak 29908, rms 1448). Ticket status changed to `in progress`.
- 2026-12-17 [user] Reports that EasyEffects applies to every mic input, also the capture card's. [claude] Checked with `pw-link -l`: only the C8 capture card feeds the chain. The USB condenser mic is not linked, in any state tested. No autoload presets exist (`~/.local/share/easyeffects/autoload` is empty).
- 2026-12-18 [claude] Meta+H "nothing happens" was Plasma's Do Not Disturb: the notification service reported `Inhibited = true`, so `dictate` notifications were hidden. Test notifications with the same `notify-send` binary were sent; a critical-urgency one showed, normal ones did not. [user] Turned off "Nicht stören" in the tray; notifications show now. Files: none (runtime state only). `dictate` was not changed.
- 2026-12-18 [user] Meta+H with speech works end to end ("geht, passt"). [claude] `just check` currently fails, not because of this ticket: `modules/home/umbriel.nix` is not tracked by git (needs `git add -N`). Status stays `in progress` until `just check` passes. Files: `tasks/task_009_dictation-silent-mic.md`.

## Open follow-ups
- [ ] Open EasyEffects, set the input device to "USB Condenser Microphone" in the GUI, and check that `pw-link -l` shows `alsa_input.usb-DCMT…` feeding `ee_sie_rnnoise`.
- [ ] Run `just switch` so the new `dictate` is applied (needs sudo password).
- [ ] Test Meta+H end to end with speech.
- [ ] If the GUI choice does not stick: find where EasyEffects takes its input device on start, or declare it in Nix.
- [ ] Optional: the default mic for everything is the EasyEffects source (`modules/home/audio.nix`). A dead chain silently mutes every app, so consider a warning if that happens.
