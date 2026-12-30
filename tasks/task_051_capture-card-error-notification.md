# task_051: Capture card start errors shown as a desktop notification

**Status:** done
**Created:** 2026-12-28 | **Updated:** 2026-12-28 | **Owner:** claude
**TODO item:** none

## Current state
- `modules/home/capture-card.nix` starts from the launcher with `terminal = false`. Every error goes to stderr only, so the user sees nothing.
- Example from the journal on 2026-12-28 19:05:54: the script exits with "Capture card not found. Is it plugged in?". The launcher shows its loading indicator for a moment and then nothing.
- Other exit paths with the same problem: virtual camera `/dev/video10` missing, mpv failing to open the copy.
- The card itself was not enumerated by USB (`device descriptor read ... error -110` on port 2-2), see task_023 and task_045.

## Task
Errors in the start script are shown as a desktop notification, so a failed start is visible.
- In scope: `modules/home/capture-card.nix` (notification on every failed exit path, `libnotify` in the runtime inputs), this ticket, `TODO.md` progress log.
- Out of scope: the USB problem of the card, the single-instance lock (offered separately), the card's audio and video settings.

## Options
1. **A: `notify-send` on each failed exit.** Pro: uses the same `libnotify` as `modules/home/dictation.nix`, one line per error. Con: none noticeable.
2. **B: Start the script in a terminal window.** Pro: full error text. Con: a terminal window on every start, a workflow change.
- **Decision:** A. Same pattern as the dictation module, no new window.

## Progress
- 2026-12-28 [claude] Ticket opened. Work starts with option A in `modules/home/capture-card.nix`.
- 2026-12-28 [claude] Option A in the repo: `fail()` shows the error with `notify-send` (critical, "Capture Card") and exits; all exit paths use it. The background processes are stopped by one `EXIT` trap set at the top, so it also runs on the early exits. `libnotify` added to the runtime inputs. Files: `modules/home/capture-card.nix`, `tasks/task_051_capture-card-error-notification.md`, `TODO.md`. `just check` passes; the Home Manager profile builds (shellcheck passes). Tested with the card unplugged: the not-found message is printed, exit 1, no leftover processes; `notify-send` with the script's libnotify returns 0. Not tested: the picture path with a working card, and the copy-failed path with a busy card.

## Open follow-ups
- [ ] `just switch` (user), then start the launcher with the card unplugged: a notification must appear on the desktop.
- [ ] Test with the card working: no notification on a normal start or on closing mpv.
- [ ] Test the copy-failed message: start a second instance while the first one runs (card busy).
