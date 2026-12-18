# task_018: GoMono Nerd Font in Vesktop

**Status:** done
**Created:** 2026-12-18 | **Updated:** 2026-12-18 | **Owner:** claude
**TODO item:** none

## Current state
- Vesktop (Discord client) is installed in `modules/home/apps.nix` and has its own desktop entry in `modules/home/theme.nix`.
- Vesktop has no font setting. Discord draws its UI in its own font (gg sans), so the Plasma font does not reach it.
- The desktop font is GoMono Nerd Font (`modules/home/theme.nix`, `modules/nixos/plasma.nix`, see `tasks/task_015_gomono-font.md`). The font is installed system-wide, so Vesktop can use it by name.
- No Vesktop or Vencord config is in the repo yet.

## Task
Show GoMono Nerd Font in Vesktop. In scope: a Vencord Quick CSS file that sets the font family, declared in `modules/home/theme.nix` (look layer). Out of scope: a Vencord theme, the font size, other Electron apps.

## Options
1. **A:** Quick CSS file `~/.config/vesktop/settings/quickCss.css` with `font-family` for the whole UI, set with `xdg.configFile` in `theme.nix`. Pro: small, declarative, no extra theme. Con: the file is a read-only Nix store link, so the Quick CSS editor in Vesktop cannot save to it.
2. **B:** Use `programs.vesktop` from Home Manager (settings and Vencord settings in Nix). Pro: the official module. Con: bigger change, takes over the package install and settings.json.
3. **C:** Install a Vencord theme that sets the font. Pro: nothing to write. Con: a third-party file we do not control, and it needs a network fetch.
- **Decision:** A. Smallest change, no third-party theme, and the font is already installed system-wide.

## Progress
- 2026-12-18 [claude] Ticket created. Plan: option A.
- 2026-12-18 [claude] Added `xdg.configFile."vesktop/settings/quickCss.css"` with `* { font-family: "GoMono Nerd Font", sans-serif !important; }`. Files: `modules/home/theme.nix`, `tasks/task_018_vesktop-gomono-font.md`, `TODO.md`. `just check` passes; the generated CSS text was checked with `nix eval` on nebula. Not applied yet.
- 2026-12-18 [claude] `just switch` run by the user on nebula, succeeded. `~/.config/vesktop/settings/quickCss.css` is the Nix store link with the new CSS. Ticket set to `done` on the user's request; the on-screen check in Vesktop is not confirmed yet.

## Open follow-ups
- [ ] Restart Vesktop (it reads the Quick CSS at start) and check the font in chats, settings and menus on screen.
- [ ] If Discord ignores the font in some places, add more selectors in `modules/home/theme.nix`.
