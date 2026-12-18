# task_010: Customize the Stream Deck Mini keys

**Status:** blocked: waiting for the user to choose the 6 keys and their actions (see Open follow-ups)
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** both
**TODO item:** Stage 4: Stream Deck (Mini, StreamController)

## Current state
- Elgato Stream Deck Mini (`0fd9:0063`) is connected to nebula. Its device node `/dev/hidraw0` has a uaccess ACL for user `lexo`, so StreamController can reach it without a udev rule.
- StreamController 1.5.0 beta 14 is installed as a user app: `modules/home/apps.nix` (line 32, `streamcontroller # streamdeck`).
- No StreamController config exists yet (no `StreamController` folder under `~/.config` or `~/.local/share`), so the 6 keys are still at the app defaults.
- Helpers that keys could call: `dictate` (`modules/home/dictation.nix`, Meta+H), `wpctl` (PipeWire volume and mute). `playerctl` is not installed.

## Task
- Set the 6 keys of the Stream Deck Mini (icon and action per key) to the workflow the user wants.
- In scope: key layout and actions, and any package a key needs (for example `playerctl` in `modules/home/apps.nix`).
- Out of scope: other Stream Deck models, plugins that need an account.

## Options
1. **A: Configure in the StreamController GUI.** Pro: quick, the app checks the actions. Con: the layout is GUI state, not in the repo (same as task_009).
2. **B: Write the layout as Nix (home-manager `xdg.configFile`).** Pro: reproducible on every machine, lives in the repo. Con: the settings format of this beta app has to be worked out from its source first, and a format change can break it.
- **Decision:** _open_ (proposal: A now, B later only if the layout should follow the repo to other machines)

## Progress
- 2026-12-17 [claude] Ticket opened. Checked the device, permissions and the installed app (see Current state). No config changed yet. Files: `tasks/task_010_streamdeck-keys.md`, `TODO.md`

## Open follow-ups
- [ ] User: choose the 6 keys. Proposal: 1) `dictate`, 2) mic mute (`wpctl set-mute @DEFAULT_SOURCE@ toggle`), 3) output mute, 4) Sonora play/pause (needs `playerctl`), 5) Spectacle region screenshot, 6) lock screen (`loginctl lock-session`).
- [ ] Decide: GUI config (A) or Nix config (B).
- [ ] Configure the keys, test each key once, then run `just check`.
