# task_005: Remove Krohnkite

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- Krohnkite (auto-tiling) is installed through `home.packages` in `modules/home/plasma-layout.nix` (`pkgs.kdePackages.krohnkite`).
- It is switched off: `configFile.kwinrc.Plugins.krohnkiteEnabled = false` (same file, comment "script stays installed, not running").
- Its window exclusion is still set: `configFile.kwinrc."Script-krohnkite".ignoreClass = "sonora,vesktop"`.
- `modules/home/shortcuts.nix` clears six Krohnkite keys (`KrohnkiteFocusLeft/Right/Next`, `KrohnkiteIncrease/Decrease/Rotate`) so they do not clash with Windows keys. `KrohnkiteRotate` is Meta+R, the Win+R clash of task_004.
- KZones does the snapping now (`kzonesEnabled = true`). It does not depend on Krohnkite.
- Live files on `nebula` still hold Krohnkite keys: `~/.config/kwinrc` (`krohnkiteEnabled`, `[Script-krohnkite]`) and `~/.config/kglobalshortcutsrc` (`[krohnkite]` and the `Krohnkite*` entries).

## Task
Remove everything about Krohnkite, keep KZones and the Win-key clears for KZones and the built-in tiles editor.
- In scope: the package, `krohnkiteEnabled`, `Script-krohnkite` ignoreClass and comments, the six Krohnkite clears in `shortcuts.nix`, and the leftover Krohnkite keys in the live config files.
- Out of scope: KZones and its shortcuts, `Edit Tiles`, the Win+R rofi change (task_004), the Spotify/Sonora window rules.

## Options
1. **A:** Remove the package and all declarations, and clean the live config keys by hand. Pro: no leftovers. Con: touches live files outside Nix.
2. **B:** Remove only the package and the declarations. Leftover keys stay in the live files. Pro: no live-file edits. Con: old keys stay around forever.
- **Decision:** A, because the user asked to remove everything about Krohnkite.

## Progress
- 2026-12-17 [claude] Ticket created. Krohnkite is no longer needed: it is off, KZones does the snapping, and its Meta+R key is part of the Win+R clash. Next: edit `plasma-layout.nix` and `shortcuts.nix`, then `just check`, `just switch`, and clean the live keys.
- 2026-12-17 [claude] Removed Krohnkite. Files: `modules/home/plasma-layout.nix` (package, `krohnkiteEnabled`, `Script-krohnkite` ignoreClass and comments; `home.packages = [ kzones ]`), `modules/home/shortcuts.nix` (six Krohnkite clears and their comment). `just check` passes, `just switch` applied.
- 2026-12-17 [claude] Live config cleaned with `kwriteconfig6`: `~/.config/kwinrc` (`Plugins.krohnkiteEnabled`, `Script-krohnkite.ignoreClass`) and `~/.config/kglobalshortcutsrc` (group `[krohnkite]`, 40 `Krohnkite*` keys in `[kwin]`). Checked: no Krohnkite left; `Meta+R` is now `rofi-run`. KZones untouched.

## Open follow-ups
- [x] `modules/home/plasma-layout.nix`: drop `krohnkiteEnabled`, the `Script-krohnkite` ignoreClass, the Krohnkite package (keep `kzones`)
- [x] `modules/home/shortcuts.nix`: drop the six Krohnkite clears, keep KZones and `Edit Tiles`
- [x] `just check` passes, `just switch` applied
- [x] Live files: leftover Krohnkite keys removed from `~/.config/kwinrc` and `~/.config/kglobalshortcutsrc`
- [ ] After the next login: Meta+R opens rofi, Meta+H/L/./I/D are free (kglobalaccel reads the shortcuts at login)
