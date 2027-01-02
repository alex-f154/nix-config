# task_054: Kate opens an empty document at start

**Status:** done
**Created:** 2027-01-01 | **Updated:** 2027-01-02 | **Owner:** both
**TODO item:** none

## Current state
- Kate starts with the welcome page for new windows (Kate's default). No empty document opens on its own.
- Kate's settings are in `~/.config/katerc` (`[General]`), not managed by Nix. Nothing in the repo sets this yet.
- Kate's option for this (Settings > Configure Kate > Application > Startup/Shutdown): "Show welcome view for new windows". Its help text: "If disabled, an untitled document will be shown for new windows." Config key: `Show welcome view for new window` (`showWelcomeViewForNewWindow` is only the checkbox name).

## Task
- Kate opens a new untitled document when it starts, no welcome page.
- In scope: `modules/home/apps.nix` (Kate is already set up there), this ticket, `TODO.md` progress log.
- Out of scope: the session behaviour (restore last session), other Kate settings.

## Options
1. **A:** `programs.plasma.configFile.katerc.General."Show welcome view for new window" = false;` in `apps.nix`. Pro: declarative, same as the other Plasma config keys in the repo. Con: the key group (`General`) is taken from the binary, not checked against a running Kate.
2. **B:** Kate's "Start new session" radio button. Pro: no Nix change. Con: not the same thing; the welcome page still shows.

- **Decision:** A. The setting is the one Kate's own help names. Check the key in Kate's settings dialog after the next start (the checkbox must be off).

## Progress
- 2027-01-01 [claude] Ticket created, work started. Kate's config key and help text read from the installed Kate 26.08.3 binary.
- 2027-01-01 [claude] `programs.plasma.configFile.katerc.General.showWelcomeViewForNewWindow = false` added. `just check` passes, `just boot` done (new generation is the boot default, live at the next login). Files: `modules/home/apps.nix`, `tasks/task_054_kate-new-document-on-start.md`, `TODO.md`
- 2027-01-02 [user] After the reboot Kate still shows the welcome page. [claude] The key was wrong: `showWelcomeViewForNewWindow` is the name of the checkbox widget, Kate reads `Show welcome view for new window` (Kate 26.08.3 source, `kateviewmanager.cpp`). Tested in two isolated offscreen Kates: old key opens "Welcome", new key opens "Untitled". Also set live in `~/.config/katerc`. Files: `modules/home/apps.nix`, `tasks/task_054_kate-new-document-on-start.md`, `TODO.md`
- 2027-01-02 [user] Works: Kate opens an untitled document. Files: `tasks/task_054_kate-new-document-on-start.md`, `TODO.md`

## Open follow-ups
- [x] Start Kate (setting is live, no reboot needed): an untitled document opens, no welcome page.
- [ ] In Kate's settings, "Show welcome view for new windows" is unticked.
