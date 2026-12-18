# task_004: Win+R opens rofi, not Spectacle recording

**Status:** in progress
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
Win+R (`Meta+R`) still started Spectacle region recording after the rofi change. The live `~/.config/kglobalshortcutsrc` had `KrohnkiteRotate=Meta+R` in section `[kwin]`. The `shortcuts.nix` clear entries for Krohnkite and KZones were written to section `[krohnkite]` and `[kzones]`, so they never reached the live `[kwin]` section where KWin scripts register their shortcuts.

## Task
Make Win+R open rofi's run prompt. In scope: `modules/home/shortcuts.nix`. Out of scope: the Spectacle and rofi configuration themselves.

## Options
1. **A:** Keep the `krohnkite` / `kzones` section names and clear the conflicting keys another way. Pro: no change to the existing lines. Con: plasma-manager keeps writing the wrong section, so the conflict stays.
2. **B:** Move the Krohnkite and KZones entries to the `kwin` section. Pro: matches where KWin registers the shortcuts. Con: none found.
- **Decision:** B. The KWin scripts' actions are stored under `[kwin]`, so clearing them there removes the `Meta+R` conflict and the other Windows-key clashes they cause.

## Progress
- 2026-12-17 [claude] Moved the Krohnkite and KZones shortcut clears from sections `krohnkite` / `kzones` to `kwin`. `just check` passes. Not applied yet: run `just switch`, then log out and back in so kglobalaccel reloads the shortcuts. Files: `modules/home/shortcuts.nix`
- 2026-12-17 [claude] Krohnkite is removed (task_005). Its `KrohnkiteRotate` was the Meta+R in `[kwin]`, so the conflict is gone at the source. The live `kglobalshortcutsrc` no longer has it. Still to verify after re-login.

- 2026-12-17 [claude] `just switch` applied. Live `kglobalshortcutsrc` now has only `rofi-run=Meta+R` (no Meta+R on KWin scripts or Spectacle). Win+R still does not open rofi: the KWin session (started 11:46) predates the config change, so kglobalaccel inside kwin has not registered `rofi-run`. The user also removed the alternate Meta+R binding by hand in System Settings. Fix: log out and back in. Files: none
- 2026-12-17 [user] Removed the alternate Meta+R binding manually in System Settings (kglobalshortcutsrc changed at 16:45).

- 2026-12-17 [claude] Root cause of the second failure: Spectacle's default for `RecordRegion` is `Meta+Shift+R,Meta+R` (its `.desktop` file). plasma-manager only wrote `Meta+Shift+R`, so kglobalaccel kept Meta+R active on Spectacle and dropped `rofi-run` (registered with no key). Live check: `qdbus` showed `org_kde_spectacle_desktop` holding `Meta+R`. Fix: `RecordRegion = [ ]` in `shortcuts.nix` (the action id, not the display name) writes `RecordRegion=none`, so Spectacle region recording is off. Win+R now maps to `rofi -show combi` (see task_011). `just check` passes, `just switch` applied. Live `kglobalshortcutsrc` shows `rofi-run=Meta+R` and `RecordRegion=none`. Files: `modules/home/shortcuts.nix`, `modules/home/theme.nix`, `modules/home/apps.nix`, `tasks/task_011_rofi-look-and-suggestions.md`

- 2026-12-17 [claude] Real cause of "Win+R does nothing": the `rofi-run` comment in `shortcuts.nix` contained a comma. plasma-manager writes `Meta+R,,comment`, so KWin logged "Not migrating rofi-run ... expected a triplet" (`journalctl --user -b`) and kept no key for it. The comma is removed. `just check` passes. Not applied: `just switch` failed on the sudo password (run it yourself). Files: `modules/home/shortcuts.nix`, `TODO.md`

## Open follow-ups
- [ ] Run `just switch`, then log out and back in. Check that Win+R opens rofi and that `journalctl --user -b | grep rofi-run` shows no "Not migrating" line.
- [ ] Spectacle region recording (Meta+Shift+R) is off now. Rebind it in System Settings if you want it back (it cannot use Meta+R).
