# task_030: Fonts: JetBrains Mono Nerd Font for code, SF Pro Display for UI

**Status:** done
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** none (replaces the GoMono font item in Stage 1, see `tasks/task_015_gomono-font.md`)

## Current state
- Plasma UI font: GoMono Nerd Font (`programs.plasma.fonts.general` in `modules/home/theme.nix`).
- Plasma fixed-width font: not set, so Plasma's default is used (used by Kate and other editors).
- Kitty (terminal): JetBrains Mono, set in `modules/home/shell.nix` (not in `theme.nix`, which the rules put fonts in).
- Noctalia shell: GoMono Nerd Font (`shell.font_family` in `modules/home/theme.nix`).
- Vesktop Quick CSS: GoMono Nerd Font for all Discord text (`modules/home/theme.nix`).
- Planet in the fetch splash: `font-family="monospace"` in `assets/nebula/render.awk`, rendered with DejaVu (`modules/home/nebula-fetch.nix`).
- Installed fonts: `modules/nixos/plasma.nix` (`fonts.packages`): inter, noto-fonts, noto-fonts-color-emoji, jetbrains-mono, nerd-fonts.go-mono.
- SF Pro Display is not in nixpkgs (checked with `nix search`) and not installed on nebula.

## Task
- Terminal and code (everything that needs a monospace font): **JetBrains Mono Nerd Font**.
- Everything else, including all UI (Plasma, Noctalia, Discord): **SF Pro Display**.
- In scope: the font settings in `theme.nix`, `shell.nix`, `plasma.nix`, the planet SVG font, and a fallback so nothing breaks while SF Pro is missing.
- Out of scope: font sizes, colours, SF Pro files in the repo (Apple's licence, not redistributable; see Open follow-ups).

## Options
1. **A:** SF Pro Display from the user's own install (`~/.local/share/fonts`, not in Nix), fallback to Inter. Pro: no licensed file in git, works on every host that has the font. Con: manual install step on each machine.
2. **B:** Package SF Pro in Nix from a local file. Pro: declarative. Con: the file is Apple's, may not be committed or redistributed; Nix needs the file in the repo or an absolute path (impure).
- **Decision:** A. The font files stay out of the repo. A fontconfig alias maps `SF Pro Display` to Inter while SF Pro is not installed, so UI text is never a random default font.
- Mono variant: kitty and the other code fonts use the **Nerd Font Mono** family (`JetBrainsMono Nerd Font Mono`), not the plain `JetBrainsMono Nerd Font`. Nerd Font docs recommend the Mono variant for terminals: its icons take exactly one cell, so the grid stays aligned.

## Progress
- 2026-12-21 [claude] Ticket created, work started. Files: `tasks/task_030_fonts-jetbrains-sf-pro.md`
- 2026-12-21 [claude] Font split done in the config. Plasma: general, small, toolbar, menu, window title = SF Pro Display; fixed width = JetBrainsMono Nerd Font Mono (sizes kept at Plasma's defaults). Kitty: font moved from `shell.nix` to `theme.nix`, now JetBrainsMono Nerd Font Mono, size 11. Noctalia: SF Pro Display. Vesktop Quick CSS: SF Pro Display for all text, code and pre stay monospace. Fonts installed: nerd-fonts.jetbrains-mono added, nerd-fonts.go-mono and plain jetbrains-mono removed. Fallback: fontconfig alias SF Pro Display → Inter (`accept`, so an installed SF Pro wins); generic monospace → JetBrains. Planet SVG in the fetch splash: JetBrains Mono. Files: `modules/home/theme.nix`, `modules/home/shell.nix`, `modules/nixos/plasma.nix`, `modules/home/nebula-fetch.nix`, `assets/nebula/render.awk`, `tasks/task_030_fonts-jetbrains-sf-pro.md`, `TODO.md`, `tasks/task_015_gomono-font.md`.
- 2026-12-21 [claude] `just check` passes (all three hosts). Fallback alias tested with fc-match and a scratch fontconfig file: missing SF Pro → Inter; an installed font stays first. Not checked: the on-screen result and the planet render (needs `just switch`). `just switch` not run (needs sudo).

- 2026-12-21 [claude] SF Pro Display installed from the user's zip (`~/Downloads/sf-pro-display.zip`, 9 OTF files) to `~/.local/share/fonts/SF-Pro/`, `fc-cache -f`. Not in the repo. `just switch` on nebula done. Checked in the generated files: `kdeglobals` (font, menuFont, toolBarFont, activeFont = SF Pro Display 10; smallestReadableFont 8; fixed = JetBrainsMono Nerd Font Mono 10), `kitty.conf` (JetBrainsMono Nerd Font Mono 11), Vesktop Quick CSS (SF Pro Display, code/pre mono). `fc-match` gives SF Pro Display for the UI name and JetBrains for monospace.

## Open follow-ups
- [x] SF Pro Display installed to `~/.local/share/fonts/SF-Pro/` (Apple licence: user to check the terms, files not in the repo).
- [x] `just switch` on nebula.
- [ ] User: log out and in, check Plasma UI, Kitty, Kate, Noctalia and Discord on screen; check the planet in a new Kitty window.
- [ ] Check other Mono apps (Luciole, Dragon) after the re-login.
