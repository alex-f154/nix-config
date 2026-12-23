# task_049: Discord stream carries the mic twice

**Status:** done
**Created:** 2026-12-23 | **Updated:** 2026-12-23 | **Owner:** claude
**TODO item:** none

## Current state
- Vesktop is the Discord client on nebula (`modules/home/apps.nix`). Its Go Live audio comes from Vencord's venmic, which reads the PipeWire graph.
- Live graph (checked with `pw-link -l`): `easyeffects_source:capture_FL/FR` (the processed mic, output of `modules/home/audio.nix`) is linked into `venmic-loopback-capture-68-338`, which feeds `vencord-sink` and so the stream. The mic is in the stream and in the voice call, so listeners hear it twice.
- Cause: Vesktop's `~/.config/vesktop/settings.json` has `audio.ignoreVirtual: false`. The venmic exclude list only drops nodes with `node.virtual = true` when that flag is set (Vesktop bundle: `c.exclude.push({"node.virtual":"true"})`). `easyeffects_source` is virtual (`node.virtual: true`), so it is captured.
- Same path also carries `easyeffects_sink` (virtual sink, the desktop mix). That mix includes Vesktop's own output (the other people's voices in the call), so they also go into the stream.
- `ignoreDevices` and `ignoreInputMedia` are `true` and do not stop the virtual source.
- Not in the repo: `~/.config/vesktop/settings.json` (Vesktop writes it itself).

## Task
Keep the processed mic (and other virtual PipeWire nodes: the EasyEffects chain, the Vesktop-internal sink) out of the Go Live audio. Desktop app audio (games, Spotify, Sonora, Firefox) stays in the stream. In scope: the setting, applied from the repo. Out of scope: Vencord source changes, changing the Discord input device, the Bluetooth headset mic (see follow-ups).

## Options
1. **A:** Tick "ignore virtual devices" in the Vesktop screen share picker by hand. Pro: no code. Con: a manual setting, lost when the config is reset, and the user has to remember it.
2. **B:** Merge `audio.ignoreVirtual = true` into `~/.config/vesktop/settings.json` with a Home Manager activation step (`jq`, keeps the other keys). Pro: declared in the repo, idempotent, same on every switch. Con: Vesktop must be restarted to re-read it; the file is written by Vesktop too, so the activation only sets that one key.
3. **C:** A user service that unlinks `easyeffects_source` from venmic links. Pro: works without Vesktop's setting. Con: a polling hack that fights venmic, which re-links on its own events.
4. **D:** Share only single apps in Go Live. Pro: no change. Con: changes the stream workflow and does not fix the other people's voices.
- **Decision:** B. It is the smallest repo-side change and fixes the cause (the flag venmic uses), and it keeps the Vesktop UI free for the user.

## Progress
- 2026-12-23 [claude] Ticket created, work started. Cause found in the live PipeWire graph and in the Vesktop bundle (`ignoreVirtual`). Files: `tasks/task_049_discord-stream-mic-echo.md`
- 2026-12-23 [claude] Option B: Home Manager activation `vesktopIgnoreVirtual` merges `audio.ignoreVirtual = true` into `~/.config/vesktop/settings.json` (jq, tested on a copy: only that key changes). `just check` passes. Files: `modules/home/audio.nix`, `tasks/task_049_discord-stream-mic-echo.md`
- 2026-12-23 [user] Test with Discord Go Live confirmed: the mic is no longer in the stream. Ticket set to done.
- 2026-12-23 [claude] Live: the same key set in `~/.config/vesktop/settings.json` on nebula (so the fix works before `just switch`). Not yet tested with a real Go Live.

## Open follow-ups
- [ ] Restart Vesktop (quit from the tray, start again), start a Go Live with "Entire system" audio, and check on a second device or with `pw-link -l` that `easyeffects_source` is no longer linked to `venmic-loopback-capture-*`.
- [x] `just switch` on nebula, exit 0 (2026-12-23). It also applied the uncommitted capture-card, second-monitor and Claude Code changes. After it, `settings.json` has `audio.ignoreVirtual: true`, and `claude --version` shows 2.1.356. The venmic link to node 68 was still there because the running Vesktop had not been restarted.
- [ ] Residual: the Bluetooth headset mic (`bluez_capture_internal`, Stream/Input/Audio/Internal) is still captured by venmic. It only matters if the Q20i headset mic is in use; not changed here.
- [ ] Residual: the other people's voices in the call go into the stream through `easyeffects_sink`. `ignoreVirtual` also removes that path; check whether it is wanted.
