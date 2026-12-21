# task_037: Logout and login are unreliable (crashes, no windows come back)

**Status:** in progress (blocker: a real logout and login test on nebula is needed to confirm any fix; the user does not want to log out right now)
**Created:** 2026-12-21 | **Updated:** 2026-12-21 | **Owner:** claude
**TODO item:** none

## Current state
- Logout/login on nebula is unreliable: many crash reports (DrKonqi), no window of the old session comes back. A reboot works reliably.
- Journal of the logout at 2026-12-21 22:52 (user journal, `journalctl --user -b -1`):
  - The Wayland connection breaks at logout: kdeconnectd and ksecretd log "The Wayland connection broke", plasmashell logs "Failed to reconnect". kwin_wayland itself keeps running (no core dump of kwin).
  - Programs that crash or end at logout: Vesktop (electron, SIGTRAP, PID 2582), StreamController (GTK, SIGSEGV), kdeconnectd (SIGABRT), `plasma-fallback-session-restore` (SIGABRT), Bitwarden (killed with status 4/ILL, `app-bitwarden@autostart.service`). Earlier logout at 19:34 also crashed `xdg-desktop-portal-kde` several times.
  - The Plasma fallback save (`plasma-fallback-session-save`) logs "time out polling for icon of window" three times, so it probably saves nothing usable. `~/.config/ksmserverrc` has `count=0` in its last saved session.
  - At login, `app-org.kde.plasma-fallback-session-restore@autostart.service` starts and logs nothing. No window comes back.
  - A restore run during the logout (22:52:54) fails with "Failed to create wl_display": the Wayland display is already gone.
- GPU: the running session (since 22:53) logs `kwin_wayland: Failed to allocate a graphics buffer for a swapchain` every few seconds. The logout logs `Atomic commit failed: EACCESS`. The driver is NVIDIA 620.73.04 with the open kernel module (`modules/nixos/nvidia.nix`: `open = true`, `modesetting.enable = true`, `powerManagement.enable = true`). Suspected, not proven: the logout leaves the driver state inconsistent, a reboot resets it.
- Snap Assist script (`modules/home/snap-assist/contents/ui/main.qml`, task_032) fails to load at every KWin start: `Cannot assign object of type "Timer" to property of type "QQuickItem*"` (line 34). Not the cause of the logout problem, but it is in the same journal. Fixed separately, see task_032.
- kitty (0.51.1) can restore its own windows after logout (`restore_session_after_logout`), but on Linux it needs the Inhibit portal with session-state signals (`StateChanged`, `QueryEnd`). Kitty has these signals; the KDE portal binary (xdg-desktop-portal-kde 6.8.4) does not contain them (string search, not tested live).

## Task
Make logout and login reliable on nebula, so that a logout no longer crashes programs and the windows of the old session come back (at least the apps that can be restored). Out of scope for now: kitty session restore (see Options), the desktop placement of windows (window to desktop 2), and vm-nebula.

## Options
1. **A: Diagnose first, no config change yet.** Read the journal and the coredumps of each logout, reproduce with one real logout test, and write the causes into this ticket. Pro: no risk to the running session, the next logout test is useful. Con: no fix yet.
2. **B: Disable the Plasma fallback session save/restore** (if the NixOS/plasma-manager config has a switch for it). Pro: fewer fallback crashes at logout. Con: the restore of apps stops completely; unknown whether the switch exists in Plasma 6.8.
3. **C: NVIDIA settings** (for example other kernel parameters or the closed module). Pro: may remove the swapchain errors. Con: a driver change needs a reboot to test and can break the display; not safe to do untested.
4. **D: kitty `restore_session_after_logout yes`** (`modules/home/shell.nix`). Pro: one line, kitty windows and scrollback come back if the portal supports it. Con: unverified on KDE; only kitty.

- **Decision:** _open_. For now option A: this ticket collects the facts. The next step is one logout test by the user, then a choice between B, C and D with the new journal.

## Progress
- 2026-12-21 [claude] Ticket created. Read-only check of the journal, coredumps and configs (no change to the running system). Files: `tasks/task_037_logout-login-reliability.md`
- 2026-12-21 [claude] Part of the logout noise is the Snap Assist script's load error. Fixed in task_032 (timers moved, plugin off in the config). No change to the logout path itself yet: options B, C and D are not safe to try without a logout test. `just check` passes. Files: `tasks/task_037_logout-login-reliability.md`, `TODO.md`

## Open follow-ups
- [ ] `just switch`, then one logout and login with the journal saved afterwards (`journalctl --user -b -1`), to see whether the Snap Assist fix and the next steps change anything
- [ ] Choose option B, C or D from the new journal
- [ ] Check the Vesktop and StreamController crashes at logout (separate causes?)
- [ ] Decide whether kitty session restore (option D) is wanted
