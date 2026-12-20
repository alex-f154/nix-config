#!/usr/bin/env bash
# Stream Deck key: switch the default audio output to the next one in the cycle
# M60 -> Headset -> IEM -> M60. Only outputs that are connected now are used,
# so a missing one (for example the IEM) is skipped.
# Used by the StreamController plugin dev_lexo_StateKeys on page 1, top left.
#   streamdeck-output-cycle.sh [next]   switch to the next output (default)
#   streamdeck-output-cycle.sh status   print the key of the current output
#                                       ("m60", "headset", "iem" or "other"; picks the key icon)
set -euo pipefail

# Cycle order. Each entry is matched against the sink name in `wpctl status`
# (case-insensitive substring). "soundcore Q20i" as Headset is an assumption: check it.
patterns=("Edifier M60" "soundcore Q20i" "IEM")
# Status key per entry of $patterns (same order); also the icon names
keys=("m60" "headset" "iem")

# Parse the Sinks block of `wpctl status` into "id<TAB>name<TAB>default(0|1)" lines
sinks=$(wpctl status | awk -F'\t' '
  /Sinks:/ { insec = 1; next }
  insec && /(Sources|Filters|Streams|Devices|Clients):/ { insec = 0 }
  insec && match($0, /[0-9]+\. /) {
    isdef = ($0 ~ /\*/) ? 1 : 0
    id = substr($0, RSTART, RLENGTH - 2)
    name = substr($0, RSTART + RLENGTH)
    sub(/[[:space:]]+\[vol:.*$/, "", name)
    sub(/[[:space:]]+$/, "", name)
    printf "%s\t%s\t%d\n", id, name, isdef
  }')

# Sink id of the first connected sink whose name contains the pattern
find_id() {
  awk -F'\t' -v p="$1" 'index(tolower($2), tolower(p)) { print $1; exit }' <<<"$sinks"
}

n=${#patterns[@]}
default_id=$(awk -F'\t' '$3 == 1 { print $1; exit }' <<<"$sinks")

# Position of the current default in the cycle (-1 if it is not one of the patterns)
cur=-1
for i in "${!patterns[@]}"; do
  if [[ -n "$default_id" && "$(find_id "${patterns[$i]}")" == "$default_id" ]]; then
    cur=$i
    break
  fi
done
case "${1:-next}" in
  status)
    if (( cur >= 0 )); then echo "${keys[$cur]}"; else echo other; fi
    exit 0
    ;;
  next) ;;
  *)
    echo "usage: $0 [next|status]" >&2
    exit 2
    ;;
esac

(( cur >= 0 )) || cur=$((n - 1))   # start the cycle at the first entry

# Walk the cycle from the next entry and take the first connected output
for step in $(seq 1 "$n"); do
  idx=$(( (cur + step) % n ))
  id=$(find_id "${patterns[$idx]}")
  if [[ -n "$id" ]]; then
    wpctl set-default "$id"
    name=$(awk -F'\t' -v i="$id" '$1 == i { print $2 }' <<<"$sinks")
    command -v notify-send >/dev/null && notify-send -t 1500 "Audio output" "$name" || true
    exit 0
  fi
done

command -v notify-send >/dev/null && notify-send -t 2500 "Audio output" "No output from the cycle is connected" || true
exit 1
