# task_006: Taskbar: Sonora pin and stable icon order

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- The task manager in `modules/home/plasma-layout.nix` pins Spotify (`"spotify"` in `launchers`).
- `groupingStrategy = 0` ("never group"): every window is its own icon, so the bar grows with open windows and tabs.
- No `sortingStrategy` is set, so the Plasma default applies and the order can change.

## Task
- Pin Sonora instead of Spotify (`io.github.nolight132.sonora.desktop`, the exported Flatpak entry).
- Group windows by program: one icon per app, open windows and tabs do not add icons to the bar.
- Keep the order stable: manual sorting, pinned icons keep their place, new apps go to the end.
- Out of scope: the session restore setting, the click action of grouped icons.

## Options
1. **A:** `groupingStrategy = 1` (group by program name) and `sortingStrategy = 1` (manually). Pro: one icon per app, order kept. Con: windows of one app are only reachable through the icon's popup.
2. **B:** Keep "never combine" and only swap the pin. Pro: no change in behaviour. Con: tabs/windows stay as separate icons, which is what the user does not want.
- **Decision:** A, because it is what the user described.

## Progress
- 2026-12-17 [claude] Ticket created. Next: edit the launcher list and the two task manager settings in `modules/home/plasma-layout.nix`.
- 2026-12-17 [claude] Sonora (`io.github.nolight132.sonora`) pinned instead of Spotify; `groupingStrategy = 1` (by program), `sortingStrategy = 1` (manual). Files: `modules/home/plasma-layout.nix`. `just check` passes, `just switch` applied. plasma-manager writes the panel config through its login script, so it takes effect after the next login (`~/.config/plasma-org.kde.plasma.desktop-appletsrc` still shows the old state until then).

## Open follow-ups
- [x] `modules/home/plasma-layout.nix`: Sonora instead of Spotify in `launchers`
- [x] `modules/home/plasma-layout.nix`: `groupingStrategy = 1`, `sortingStrategy = 1`
- [x] `just check` passes, `just switch` applied
- [ ] After re-login: check the bar (Sonora pinned, one icon per app, order stable when new windows open)
