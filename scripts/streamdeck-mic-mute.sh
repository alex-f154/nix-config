#!/usr/bin/env bash
# Stream Deck key: mute or unmute the default microphone (system-wide, so it
# works for Discord too, where the StreamController Discord plugin may not work).
# Used by the StreamController plugin dev_lexo_StateKeys on page 1, bottom right.
#   streamdeck-mic-mute.sh [toggle]  flip the mute state (default)
#   streamdeck-mic-mute.sh status    print "muted" or "on" (picks the key icon)
set -euo pipefail

is_muted() { wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; }

case "${1:-toggle}" in
  status)
    if is_muted; then echo muted; else echo on; fi
    ;;
  toggle)
    if is_muted; then
      # Unmuting while Discord is fully muted ends the full mute too (as in Discord)
      deafen="$(dirname "$(readlink -f "$0")")/streamdeck-discord-deafen.sh"
      if [[ "$("$deafen" status)" == deaf ]]; then
        "$deafen" off
      else
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0
      fi
    else
      wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 1
    fi
    ;;
  *)
    echo "usage: $0 [toggle|status]" >&2
    exit 2
    ;;
esac
