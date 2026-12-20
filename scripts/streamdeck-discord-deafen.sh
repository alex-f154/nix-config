#!/usr/bin/env bash
# Stream Deck key: full mute for Discord (like "deafen"): mutes the default
# microphone and all audio output streams of Discord; "off" unmutes both.
# Other apps (music, games) keep playing. The state lives in a flag file, so the
# key does not depend on whether Discord is in a call right now.
# Used by the StreamController plugin dev_lexo_StateKeys on page 1, bottom middle.
#   streamdeck-discord-deafen.sh [toggle]  flip the state (default)
#   streamdeck-discord-deafen.sh on|off    set the state
#   streamdeck-discord-deafen.sh status    print "deaf" or "on" (picks the key icon);
#                                          while deaf it also mutes Discord streams
#                                          that appeared since (joining a call later)
set -euo pipefail

# PipeWire application.name of the client whose streams are muted (override for tests).
# Official Discord client: name not yet confirmed in a call (see tasks/task_029).
app="${DEAFEN_APP:-discord}"
# Flag file: exists while the full mute is on (runtime dir, so it resets on logout)
flag="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/streamdeck-deafened"

# Ids of the audio output streams that belong to $app
app_streams() {
  local id info
  # Stream lines in the Audio "Streams:" block of `wpctl status`. Ids are
  # right-aligned, so stream lines are told from their port lines
  # ("output_FL > sink") by the missing link arrow, not by the indent.
  for id in $(wpctl status | awk '
      /^Audio/ { audio = 1 } /^Video/ { audio = 0 }
      audio && /Streams:/ { insec = 1; next }
      insec && /^[^ ]/ { insec = 0 }
      insec && /^ +[0-9]+\. / && !/ [<>] / { sub(/^ +/, ""); sub(/\..*/, ""); print }'); do
    info=$(wpctl inspect "$id" 2>/dev/null) || continue
    grep -q 'media.class = "Stream/Output/Audio"' <<<"$info" || continue
    grep -qi "application.name = \"$app\"" <<<"$info" || continue
    echo "$id"
  done
}

# Mute (1) or unmute (0) the mic and all $app streams
set_all() {
  local id
  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ "$1"
  for id in $(app_streams); do wpctl set-mute "$id" "$1"; done
}

case "${1:-toggle}" in
  status)
    if [[ -e "$flag" ]]; then
      # Keep new streams muted (they start unmuted when a call begins)
      for id in $(app_streams); do
        wpctl get-volume "$id" | grep -q MUTED || wpctl set-mute "$id" 1
      done
      echo deaf
    else
      echo on
    fi
    ;;
  on)  touch "$flag"; set_all 1 ;;
  off) rm -f "$flag"; set_all 0 ;;
  toggle)
    if [[ -e "$flag" ]]; then "$0" off; else "$0" on; fi
    ;;
  *)
    echo "usage: $0 [toggle|on|off|status]" >&2
    exit 2
    ;;
esac
