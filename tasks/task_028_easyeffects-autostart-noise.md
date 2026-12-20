# task_028: EasyEffects autostart and background noise on the mic

**Status:** in progress
**Created:** 2026-12-20 | **Updated:** 2026-12-20 | **Owner:** claude
**TODO item:** none

## Current state
- EasyEffects is started twice at login: by the Home Manager unit `easyeffects.service` (`modules/home/audio.nix`) and by `~/.config/autostart/com.github.wwmm.easyeffects.desktop`. EasyEffects writes that file itself through the Background portal because `autostartOnLogin=true` in `~/.config/easyeffects/db/easyeffectsrc`.
- On 2026-12-20 at 08:56:43 both started at the same time and both exited within about 1 s with exit code 0. `Restart=on-failure` does not restart an exit 0, so no EasyEffects ran until the user started it at 18:10. During that time Vesktop got the raw mic: no noise reduction, no gate.
- `easyeffects-default-source.service` is dropped at every login: "ordering cycle" (it is `WantedBy=graphical-session.target` and `After=easyeffects.service`, which is itself `After=graphical-session.target`). The default source is only right because WirePlumber remembers it.
- With the chain running (USB mic → rnnoise → gate → compressor → limiter → `easyeffects_source` → Vesktop), silence comes out as digital silence. Room noise on the raw mic: about -59 dB RMS, peaks about -45 dB. The gate opens at -47 dB (`modules/home/easyeffects/mic.json`), below those peaks. While speaking, rnnoise with VAD threshold 70 % lets non-stationary noise (music, keyboard, voices) through.

## Task
- In: one autostart path only; fix the ordering cycle; tune gate and rnnoise VAD in the preset.
- Out: mic input gain, switching to the Deep Noise Remover (follow-up if tuning is not enough).

## Options
1. **A: Keep the systemd unit, disable EasyEffects' own autostart.** Pro: Home Manager unit also loads the `mic` preset (ExecStartPost) and is restarted on failure. Con: `autostartOnLogin` is EasyEffects runtime state, so it is set through plasma-manager's `configFile`.
2. **B: Keep the `.desktop` autostart, disable the systemd unit.** Pro: no ini change. Con: preset is not loaded on start, no restart, not declarative.
- **Decision:** A. The unit is declarative and loads the preset; `programs.plasma.configFile` pins `autostartOnLogin=false`, and EasyEffects then asks the portal to remove its `.desktop` file.

## Progress
- 2026-12-20 [claude] Ticket opened. Found the double autostart race, the ordering cycle and the gate threshold below the room noise peaks (see Current state).
- 2026-12-20 [claude] `autostartOnLogin=false` through `programs.plasma.configFile`; `easyeffects-default-source` is `WantedBy`/`PartOf` `easyeffects.service` instead of `graphical-session.target`. Preset: gate `curve-threshold` -47 → -42 dB, rnnoise `vad-thres` 70 → 80 %. Files: `modules/home/audio.nix`, `modules/home/easyeffects/mic.json`
- 2026-12-20 [claude] `just check` passes, `just switch` applied, EasyEffects restarted through the unit. Checked: one `easyeffects --service-mode` process, both units active, `autostartOnLogin=false`, gate -42 / VAD 80 live, USB mic feeds the chain. EasyEffects did not remove its old `.desktop` file, so I deleted `~/.config/autostart/com.github.wwmm.easyeffects.desktop` by hand (runtime, not in the repo).
- 2026-12-20 [user] Ran `just switch`. Login and call tests postponed; will come back to this ticket if problems show up.

## Open follow-ups
- [ ] Log out and in: check that exactly one `easyeffects` process runs and `easyeffects-default-source.service` is active.
- [ ] Test in a Discord call: background while speaking, and that quiet speech is not cut off.
- [ ] If background is still audible while speaking: try the Deep Noise Remover instead of rnnoise.
