# task_062: Discord videos have no sound

**Status:** done
**Created:** 2027-01-02 | **Updated:** 2027-01-02 | **Owner:** both
**TODO item:** none

## Current state
- User report 2027-01-02: videos in Discord (Vesktop) play without sound, for about 5 days. So it is older than the video decoding change of task_055.
- WirePlumber stores volume and mute per app in `~/.local/state/wireplumber/stream-properties`. The entry `Output/Audio:application.name:vesktop` had `"mute":true` (volume 1.0), so every new Vesktop stream started muted. Firefox, Sonora and Chromium are not muted.
- Not known: what muted it. Possible: a click on the speaker icon of the Discord taskbar entry, or the volume applet.

## Task
Discord videos play with sound again. In scope: the saved mute of Vesktop. Out of scope: Go Live audio (task_049), the EasyEffects chain.

## Options
1. **A:** Clear the saved mute once. Pro: fixes the cause found, no config. Con: comes back if something mutes Vesktop again.
2. **B:** Reset the mute at every login from Nix. Pro: cannot stick. Con: hides the real trigger, and overrides a mute the user wants.
- **Decision:** A. B only if the mute comes back.

## Progress
- 2027-01-02 [claude] Ticket created, cause found. Saved mute cleared with a short silent stream named `vesktop` and `wpctl set-mute <id> 0`; the state file now has `"mute":false`. No repo config changed. Files: `tasks/task_062_discord-video-no-sound.md`, `TODO.md`
- 2027-01-02 [user] Works: Discord videos have sound again. Files: `tasks/task_062_discord-video-no-sound.md`, `TODO.md`

## Open follow-ups
- [x] Play a video in Discord and check the sound (user).
- [ ] If it is silent again later: look for the speaker icon on the Discord taskbar entry and check the state file for `"mute":true`.
