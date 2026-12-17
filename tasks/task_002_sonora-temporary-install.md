# task_002: Sonora install

**Status:** done
**Created:** 2026-12-17 | **Updated:** 2026-12-17 | **Owner:** claude
**TODO item:** none

## Current state
- Sonora (music player, Spotify/Subsonic/local files) is not in nixpkgs and not on Flathub.
- Official Linux builds: GitHub release v0.54.0 (`sonorahq/sonora`), including `sonora-v0.54.0-x86_64.flatpak` and a SHA256SUMS file.
- Installed permanently as Flatpak `io.github.nolight132.sonora` from remote `sonora`, declared in `modules/home/flatpak.nix`.

## Task
Install Sonora on `nebula` permanently, declared in the repo (the user asked for permanent after the test).
- In scope: Sonora as Flatpak in `modules/home/flatpak.nix` (remote `sonora`, app `io.github.nolight132.sonora`).
- Out of scope: `apps.nix` (Sonora is not in nixpkgs), changes to Spotify settings or accounts.

## Options
1. **A:** Flatpak bundle from the GitHub release, user-level install. Pro: sandboxed, one command to remove, no repo change. Con: a Flatpak from a third-party project, checked only by SHA256.
2. **B:** AppImage. Pro: no install. Con: no clean removal, runs unsandboxed.
3. **C:** Add to `flatpak.nix`. Pro: declarative. Con: permanent, and the user asked for temporary.
- **Decision:** A for the test install. Then the user asked for permanent, so it became option C (`flatpak.nix`), because Sonora is only a Flatpak and the repo puts such apps in `flatpak.nix`.

## Progress
- 2026-12-17 [claude] Ticket created. Official Flatpak bundle v0.54.0 found on GitHub. Next: download to scratchpad, verify SHA256, install with `flatpak install --user`.
- 2026-12-17 [claude] Downloaded `sonora-v0.54.0-x86_64.flatpak` and SHA256SUMS from release v0.54.0; checksum OK. Installed with `flatpak install --user --bundle`: app `io.github.nolight132.sonora` 0.54.0, remote `sonora-origin`, runtime `org.gnome.Platform` 50 from Flathub. Install printed a harmless `cp: ... index.theme: Permission denied` on the export step; the app itself installed. Test start ran without errors; process stopped again afterwards. Files: none in the repo.
- 2026-12-17 [claude] `just check` passes. Test install closed.
- 2026-12-17 [claude] Made permanent on user request. Files: `modules/home/flatpak.nix`. Added remote `sonora` from `https://sonorahq.github.io/sonora/sonora.flatpakrepo` (the .flatpakrepo carries the repo's GPG key; the plain repo URL failed the signature check) and app `io.github.nolight132.sonora` with origin `sonora`. Removed the test bundle install and its `sonora-origin` remote, and a keyless remote `sonora` left over from the first try. `just check` and `just switch` pass. The managed-install service installed Sonora 0.54.0 from `sonora`; a short start test ran without errors and was stopped again.

## Open follow-ups
- [x] Download and verify the bundle
- [x] Install and start Sonora
- [x] Permanent: declared in `modules/home/flatpak.nix`
- [ ] Spotify login needs Premium; not tested with an account (see the FAQ on sonorahq.org)
- [ ] Sonora updates come with the weekly Flatpak update in `flatpak.nix`
