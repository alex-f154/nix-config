# OTW (ones to watch)

Rice setups I want to take inspiration from. Each entry lists what the creator uses.

## mokyu

- Source: https://www.youtube.com/watch?v=bN-cnzQJBkY (posted 26.11.2026, 70,232 views)
- Description: Luciole is a new file manager by the Noctalia devs

| Part | What | Link |
|---|---|---|
| Cursor | gnome-look 1503665 | https://www.gnome-look.org/p/1503665 |
| Icon pack | KDE Store 1733286 | https://store.kde.org/p/1733286 |
| Font | GoMono Nerd Font | nixpkgs: `nerd-fonts.go-mono` |
| Wallpaper | wallhaven pjx2e | https://wallhaven.cc/w/p9jx2e |
| WM | umbrel | https://github.com/noctalia-dev/umbrel |
| Shell | noctalia | https://github.com/noctalia-dev/noctalia |
| File manager | luciole | https://github.com/noctalia-dev/luciole |

Notes:
- The WM, shell and file manager are Noctalia-project tools and probably Wayland-focused. We use KDE Plasma, so only the look parts (font, cursor, icons, wallpaper) transfer directly.
- Luciole is not in nixpkgs. See TODO.md, stage 2.

## Zed editor

- Source: https://zed.dev (code: https://github.com/zed-industries/zed)
- Description: Fast code editor. Candidate for the "text editor with tabs at the top" question in TODO.md, stage 2 (not checked yet).
- nixpkgs: `zed-editor` (1.30.2 on nixos-26.11)
- Not installed. Adding it is a separate decision.
