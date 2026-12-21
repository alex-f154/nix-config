# task_032: Snap Assist after half-tiling (Windows-like suggestion)

**Status:** in progress (blocker: the picker overlay is not drawn, see Current state)
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** none

## Current state
- KWin 6.8.4 (Plasma 6.8) has Quick Tiling (Meta+Arrow) but no Snap Assist: after a window takes one half, the other half gets no suggestion.
- KZones (`modules/home/plasma-layout.nix`, script in `modules/home/kzones/`) gives zone layouts through Meta+Space, but no suggestion for the free zone.
- The known Snap Assist script (github.com/emvaized/kde-snap-assist) only runs on Plasma 5; its Plasma 6 port is unfinished, the last release is from 2022, and it is not in nixpkgs.
- Our script exists and is installed: `modules/home/snap-assist.nix` (package, `kwinrc` `snapassistEnabled=true`), `modules/home/snap-assist/metadata.json`, `modules/home/snap-assist/contents/ui/main.qml`. `just switch` was run on nebula, so the Nix-store copy is the version from the first switch, before the fixes below.
- Known issues in the script:
  - **Blocker:** the picker overlay is not drawn. Not even a test panel that covers the whole screen (shown at start or after a 1 s timer) shows up in screenshots. Cause not found.
  - Fixed: the scripting API has no `quickTileMode` property. The half a window fills is now read from its geometry, listening to `frameGeometryChanged` (`main.qml`).
  - Fixed: the dialog size is set with `setWidth`/`setHeight`, and all items sit in one `Item` the size of the dialog (`main.qml`).
- Also fixed: our KZones patch (`modules/home/kzones/Selector.qml`) read `config.layouts.length` before the config was loaded. That gave a `TypeError` at every start.
- The script is not running in the session after the last debugging step (unloaded, see Progress).
- Git: the new files are marked `git add -N` (intent to add). Nothing is committed.

## Task
A small KWin script of our own: when a window is quick-tiled to one half (Meta+Left/Right, or dragged to the edge), show the other open windows on the free half. Click one, or press Enter, and it takes the free half. Escape, a click outside or 10 s without a choice closes the picker.
- In scope: KWin script in `modules/home/snap-assist/` (QML only, like KZones), Nix module `modules/home/snap-assist.nix` that installs it and enables it in `kwinrc`, import in `modules/home/default.nix`.
- Out of scope: window thumbnails (icons and titles only in v1), snapping into quarters, multi-monitor picking across screens (only windows on the same screen and desktop), keyboard shortcut to open the picker.
- Test: `just check` (evaluation). The picker itself needs a live Plasma session: `just switch`, then snap a window to one half and take a screenshot (`spectacle -b -n -f -o <file>`), because nothing else showed the picker.

## Options
1. **A:** Own KWin script (QML, `Workspace.windowAdded`, overlay like KZones). Pro: works on Plasma 6.8, only the behaviour we want, no unmaintained code. Con: we maintain it, and only a live test shows the UI works.
2. **B:** Port the emvaized script to Plasma 6. Pro: finished logic and thumbnails. Con: port unfinished, upstream unmaintained, crash after sleep reported.

- **Decision:** A. The Plasma 6 port is not ready and the script is small enough to write against the KWin 6.8 API we can read in the installed headers.

## Progress
- 2026-12-21 [claude] Ticket created. Checked KWin 6.8.4 headers: `QuickTileFlag` Left=1, Right=2; `Window::quickTileModeChanged`; `Workspace::clientArea(MaximizeArea, window)`. KZones (0.9.2) is the pattern: QML main script with `PlasmaCore.Dialog`. Plan: option A.
- 2026-12-21 [claude] Script written: QML-only KWin script `snapassist`. On a single-half quick tile it lists the other windows on the same screen and desktop in the free half; Enter/click moves one there, Escape/click outside/10 s closes it. Skips quarters, maximised windows and a taken half. Files: `modules/home/snap-assist/metadata.json`, `modules/home/snap-assist/contents/ui/main.qml`, `modules/home/snap-assist.nix`, `modules/home/default.nix`.
- 2026-12-21 [user] `just switch` on nebula: build and activation succeeded. `kwinrc` has `snapassistEnabled=true`.
- 2026-12-21 [claude] Loaded the script into the running KWin via D-Bus (`loadDeclarativeScript`), `isScriptLoaded` = true, no QML errors in the journal. Behaviour (snap, picker, keys) not yet tested by hand.
- 2026-12-21 [user] Test on nebula: the picker did not show. Status set back to in progress.
- 2026-12-21 [claude] Cause 1: the scripting API has no `quickTileMode` property (only the `quickTileModeChanged` signal, and that signal did not reach the script). The script now reads the half from the window geometry (full height, half width, at the left or right edge), listening to `frameGeometryChanged`. Files: `modules/home/snap-assist/contents/ui/main.qml`.
- 2026-12-21 [claude] Cause 2: the overlay size was a width/height binding on the dialog; KZones sets it with `setWidth`/`setHeight` before showing. Everything now sits in one `Item` the size of the dialog, because `anchors.fill: parent` needs an Item parent. Files: `modules/home/snap-assist/contents/ui/main.qml`.
- 2026-12-21 [claude] Fixed a bug in our KZones patch: `Selector.qml` read `config.layouts.length` before the config was loaded ("Cannot read property 'length' of undefined" at every start). Files: `modules/home/kzones/Selector.qml`.
- 2026-12-21 [claude] OPEN: even a plain test panel (full screen, shown at start or after a 1 s timer) is not drawn. The window is created and the script is loaded, but no overlay appears in screenshots. Not yet found why. Ruled out: the quick-tile signal, the geometry check, the popup flag (`Qt.Popup` and `hideOnWindowDeactivate` removed in the test).
- 2026-12-21 [claude] Debugging notes, so nobody repeats them:
  - KWin does not show `console.log` or `console.warn` from the script in the journal. Uncaught exceptions do not show there either.
  - `callDBus` to a service that does not exist does not reach `dbus-monitor`. A call to `org.kde.KWin` did not show up either.
  - `qdbus org.kde.KWin /KWin showDebugConsole` opens KWin's debug console. Its tabs (Windows, Input Events, Input Devices, OpenGL, Keyboard, Clipboard, Effects) show no script output.
  - Screenshots with `spectacle -b -n -f -o <file>` and `Read` on the PNG were the only channel that showed the overlay state.
- 2026-12-21 [claude] Side effect of the tests: the active windows were quick-tiled left/right through KGlobalAccel (`Window Quick Tile Left/Right`) several times. Window positions were changed on nebula.
- 2026-12-21 [claude] Parked on the user's request ("vorerst liegen lassen"). The script is unloaded from the running KWin, so it cannot grab input while the overlay state is unknown. `just check` passes; no test code is left in the files.
- 2026-12-21 [claude] Journal of the logouts shows `kwin_wayland: ... "Timer" to property of type "QQuickItem*"` at every KWin start (`main.qml:34`). Cause: the two `Timer`s and the `Connections` sat directly in the `PlasmaCore.Dialog`, whose default child property takes only Items. Moved them into `mainItem` (the Item inside the dialog). Checked by reading only: no QML linter is installed, so the load itself is not tested. Files: `modules/home/snap-assist/contents/ui/main.qml`
- 2026-12-21 [claude] Script switched off in the config: `snapassistEnabled = false` in `modules/home/snap-assist.nix`, so the unfinished picker does not load at the next login. The package stays installed. Evaluated: `kwinrc` Plugins `snapassistEnabled` = false for nebula. Not applied yet (needs `just switch`). Files: `modules/home/snap-assist.nix`, `tasks/task_032_snap-assist.md`. Logout problems in `tasks/task_037_logout-login-reliability.md`.

## Open follow-ups
- [x] `just check` passes
- [x] `just switch` on nebula (done 2026-12-21, builds and activates; this was before the fixes)
- [ ] Overlay renders (blocker): find why a `PlasmaCore.Dialog` from a KWin QML script is not drawn here. Next steps: compare the dialog setup with KZones line by line (its `show()` and `hide()` at `modules/home/kzones/main.qml` in the store copy), try `PlasmaCore.Dialog.Normal` instead of `OnScreenDisplay`, and check whether the KZones overlay itself draws when its shortcut is pressed.
- [x] Decide whether `snapassistEnabled` stays on: decided off while parked (2026-12-21, `modules/home/snap-assist.nix`). Takes effect at the next `just switch`.
- [ ] After the fix: `just switch`, re-login, snap a window to one half and take a screenshot to check the picker
- [ ] Escape, click outside and the 10 s timeout close the picker without moving anything
- [ ] No picker when the other half is already taken or no other window is open
</content>
