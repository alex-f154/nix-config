# task_013: Replace Dolphin with Luciole as file manager

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** Stage 2, "Replace Dolphin with Luciole as file manager" (`TODO.md`)

## Current state
- Dolphin is the file manager. Plasma ships it; it is not excluded in `modules/nixos/plasma.nix`.
- `modules/home/dolphin.nix` sets its look (details view, hidden files, compact rows) through `dolphinrc` and `dataFile`. It is imported in `modules/home/default.nix`.
- `modules/home/plasma-layout.nix:80` pins `org.kde.dolphin` in the taskbar.
- `modules/home/window-rules.nix:19` has a "Dolphin" window rule (class regex `(?i)dolphin`).
- Meta+E is Plasma's default for the file manager, so it still starts Dolphin.
- No `xdg.mimeApps` setting exists. `inode/directory` still points to Dolphin.
- Luciole is not in nixpkgs. Its repo (`github.com/noctalia-dev/luciole`, MIT, v1.2.0) has a `flake.nix` with `packages.<system>.default` and `homeModules.default`. `programs.luciole.settings` writes `~/.config/luciole/config.toml` (TOML, `[browser]` keys).

## Task
Use Luciole instead of Dolphin on all hosts.
- In scope: flake input for Luciole, Home Manager module with the Explorer-like settings from `dolphin.nix`, remove Dolphin's config and package, taskbar pin, Meta+E, default folder app (`inode/directory`), window rule.
- Out of scope: Luciole's own Explorer-like features not listed in `dolphin.nix` (e.g. checkboxes on hover, which Luciole does not have as a key), Luciole as xdg-desktop-portal file picker (`portals.conf` is not touched), GVfs (network shares, trash) beyond what Luciole needs by default.
- Test: `just check` (evaluation of all hosts). `just switch` needs sudo and a re-login, so it is a follow-up.

## Options
1. **A:** Flake input `luciole.url = "github:noctalia-dev/luciole"`, use its `homeModules.default` for the package and `programs.luciole.settings` for the config. Pro: upstream module, config validated at build time, package updates with `just update`. Con: builds with its own nixpkgs (unstable, not `follows`), so the closure is bigger. Its `nix/package.nix` has a pinned gdk-pixbuf, so `follows` could break it.
2. **B:** Custom package in `pkgs/luciole.nix` (like `claude-desktop.nix`) and write `config.toml` by hand. Pro: no new flake input. Con: we maintain the build, the module's config validation is lost, and the portal and D-Bus files are our job.

- **Decision:** A. The upstream flake has a Home Manager module, so the package and the validated `config.toml` come from upstream, and updates come with `just update`. Option B would mean maintaining the build ourselves.

## Progress
- 2026-12-17 [claude] Ticket created. Checked the Luciole repo: flake with `packages`, `homeModules.default`, MIT, v1.2.0, `nix/package.nix` uses its own unstable nixpkgs. Plan: option A, Dolphin config moves to `modules/home/luciole.nix`.
- 2026-12-17 [claude] Added flake input `luciole` (own nixpkgs, no `follows`). New `modules/home/luciole.nix` with `programs.luciole` (list view, hidden files on, no per-folder views, same as `dolphin.nix`) and `inode/directory` default. Deleted `modules/home/dolphin.nix` and its import. Taskbar pin, Meta+E (`shortcuts.nix`), "Dolphin" window rule now matches the exact app id `dev.noctalia.luciole`, Dolphin excluded in `modules/nixos/plasma.nix`. Files: `flake.nix`, `flake.lock`, `modules/home/luciole.nix`, `modules/home/default.nix`, `modules/home/plasma-layout.nix`, `modules/home/shortcuts.nix`, `modules/home/window-rules.nix`, `modules/home/apps.nix`, `modules/home/shell.nix`, `modules/nixos/plasma.nix`.
- 2026-12-17 [claude] Checks: `nix flake check` passes for nebula, vm-nebula and solar (run with `path:` so the untracked new file is seen; `git add -N` was not used). Luciole 1.2.0 builds for nebula; its generated `config.toml` passes `luciole config validate`. `flake.lock` also moved `nixos-hardware` to its own nixpkgs copy (`nixpkgs_2`), no effect on the hosts.
- 2026-12-17 [claude] Applied with `just switch` on nebula. Found that `xdg.mimeApps` is off by default, so the folder default was not written. Fixed in `modules/home/luciole.nix` (`enable = true`) and `modules/home/apps.nix` (declares the VLC, micro, Bitwarden, Discord, SSH, Termius and claude-cli handlers that the old `mimeapps.list` had, in both sections). Result: `inode/directory=dev.noctalia.luciole.desktop`; old file kept as `~/.config/mimeapps.list.hm-backup`, all its associations are in the new file. Taskbar: the Luciole pin is in the config, but it shows after a re-login.

## Open follow-ups
- [x] `just check` passes
- [x] `git add -N modules/home/luciole.nix` done (user asked for it)
- [x] `just switch` applied on nebula (sudo works without password here)
- [ ] After re-login: Luciole opens from the taskbar and Meta+E, and a folder opens in it
- [ ] After re-login: the taskbar shows Luciole instead of Dolphin (plasma-manager writes the launcher list at login)
- [ ] Check the settings look like Dolphin's (details view, hidden files on)
- [ ] Decide later: remember folder views and the file picker (portal) setting
