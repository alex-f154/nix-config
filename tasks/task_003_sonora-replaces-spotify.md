# task_003: Sonora replaces Spotify (autostart and screen spot)

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- Spotify starts at login on `nebula`: `my.autostart.spotify` defaults to `true` in `modules/home/autostart.nix`.
- On `solar` Spotify autostart is off: `hosts/solar/default.nix` sets `spotify = false`.
- Spotify has the fixed top-half spot on the portrait monitor: `hosts/nebula/default.nix` (`my.fixedWindows.Spotify`, class `(?i)spotify`, x 0, y 0, 1080x960).
- `modules/home/plasma-layout.nix` excludes Spotify from tiling: `ignoreClass = "spotify,vesktop"`.
- `modules/home/window-rules.nix` has a comment that refers to Spotify.
- Sonora is installed (`modules/home/flatpak.nix`), window class `io.github.nolight132.sonora`, Desktop file runs `flatpak run`.

## Task
Sonora takes Spotify's place on `nebula`:
- Autostart: Sonora starts at login, Spotify does not.
- Screen spot: Sonora gets the top-half spot on the portrait monitor.
- Tiling exclusion: Sonora instead of Spotify in `ignoreClass`.
- Out of scope: the taskbar pin of Spotify in `plasma-layout.nix` (the user did not ask for it, decide later), Spotify removal, Spotify on `solar`.

## Options
1. **A:** Swap the options in place: `my.autostart.spotify` default `false`, new `my.autostart.sonora` default `true`, `fixedWindows` entry renamed to Sonora with `(?i)sonora`. Pro: small, Spotify can still be turned on per host. Con: none.
2. **B:** Delete Spotify's autostart and spot entirely. Pro: less code. Con: no switch back without editing.
- **Decision:** A, because it keeps Spotify usable with one line.

## Progress
- 2026-12-17 [claude] Ticket created. Next: swap autostart option, fixed window and ignoreClass; `solar` gets `sonora = false` so its autostart stays as it is (no music autostart on the laptop).
- 2026-12-17 [claude] Swapped Spotify for Sonora. Files: `modules/home/autostart.nix` (Spotify default `false`, new option `sonora` default `true`, Exec `flatpak run io.github.nolight132.sonora`), `hosts/nebula/default.nix` (fixed spot `Sonora`, `(?i)sonora`), `hosts/solar/default.nix` (`sonora = false`), `modules/home/plasma-layout.nix` (ignoreClass `sonora,vesktop`, comments), `modules/home/window-rules.nix` (comment). `just check` passes, `just switch` applied. `~/.config/autostart/sonora.desktop` exists, `sonora.desktop` is the only Sonora autostart, `kwinrulesrc` has `fixed-sonora` active. Spotify autostart file removed by the switch.
- Note: `kwinrulesrc` still has an unused section `[fixed-spotify]` from before. KWin ignores it (not in `rules=`), so it stays until someone removes it by hand.

## Open follow-ups
- [x] `modules/home/autostart.nix`: Spotify default `false`, Sonora option default `true`
- [x] `hosts/nebula/default.nix`: fixed spot for Sonora instead of Spotify
- [x] `modules/home/plasma-layout.nix` and `modules/home/window-rules.nix`: Sonora instead of Spotify
- [x] `hosts/solar/default.nix`: `sonora = false`
- [x] `just check` passes, `just switch` applied
- [ ] After the next login: check that Sonora starts and sits at the top half of the portrait monitor (not tested visually by Claude)
- [ ] Open question: Spotify still has its pin in the taskbar (`plasma-layout.nix`). Replace it with Sonora? Not done.
