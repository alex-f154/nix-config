# Voice dictation like Win+H: press Meta+H, speak, press Meta+H again -> text is pasted
# Speech recognition runs fully offline (whisper.cpp), nothing is sent to the internet
{ pkgs, ... }:
let
  # Whisper "small" multilingual model (~470 MB), downloaded once and kept in the Nix store
  model = pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin";
    hash = "sha256-G+OpsgY4Z7k35k4ux0gzZKeZF+FX+pjF2UtcH//qmHs=";
  };

  # Toggle script: first call starts recording, second call transcribes and pastes
  dictate = pkgs.writeShellApplication {
    name = "dictate";
    runtimeInputs = with pkgs; [
      coreutils
      gnused
      gawk          # awk: finds the loudest sample, to detect a dead microphone
      util-linux    # setsid: keeps the recorder alive after the shortcut returns
      pipewire      # pw-record: records from the default microphone
      whisper-cpp   # whisper-cli: offline speech-to-text
      wl-clipboard  # wl-copy: puts the text on the clipboard
      ydotool       # sends the Ctrl+Shift+V key press
      libnotify     # notify-send: short status messages
    ];
    text = ''
      # Runtime files live in the per-login runtime dir (cleared on logout)
      state="''${XDG_RUNTIME_DIR:-/tmp}/dictation"
      pidfile="$state.pid"
      wav="$state.wav"

      notify() {
        notify-send -a Dictation -t 2000 "Dictation" "$1"
      }

      if [ -f "$pidfile" ] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
        # Second press: stop recording; SIGINT lets pw-record finish the WAV header
        pid=$(cat "$pidfile")
        kill -INT "$pid"
        while kill -0 "$pid" 2>/dev/null; do sleep 0.1; done
        rm -f "$pidfile"

        # A dead input (e.g. an EasyEffects source with no microphone behind it) records all zeros.
        # Whisper turns silence into tags like [MUSIK], so stop here instead.
        # The first 44 bytes are the WAV header; the loudest 16-bit sample must reach 64 (of 32767).
        peak=$(od -A n -v -t d2 -j 44 -w2 "$wav" \
          | awk 'BEGIN { m = 0 } { v = ($1 < 0) ? -$1 : $1; if (v > m) m = v } END { print m + 0 }') || peak=0
        if [ "$peak" -lt 64 ]; then
          notify "No sound from the microphone. Check the input device in EasyEffects."
          exit 0
        fi

        notify "Transcribing..."
        # German forced: the user dictates German with English tech terms mixed in
        # Remove every bracketed tag whisper adds for non-speech ([BLANK_AUDIO], [MUSIK], ...)
        text=$(whisper-cli -m ${model} -l de -nt -np -f "$wav" 2>/dev/null \
          | tr '\n' ' ' \
          | sed -e 's/\[[^]]*\]//g' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//') || text=""

        if [ -z "$text" ]; then
          notify "Nothing recognised"
          exit 0
        fi

        # Clipboard + Ctrl+Shift+V: works for umlauts (ydotool type does not on QWERTZ)
        printf '%s' "$text" | wl-copy
        ydotool key 29:1 42:1 47:1 47:0 42:0 29:0   # LeftCtrl+LeftShift+V
      else
        # First press: start recording from the default input device
        rm -f "$pidfile"
        setsid pw-record --rate 16000 --channels 1 "$wav" >/dev/null 2>&1 &
        echo $! > "$pidfile"
        notify "Recording... press Meta+H again to stop"
      fi
    '';
  };
in
{
  home.packages = [ dictate ];

  # Global shortcut (Win+H is Windows' own voice-typing key)
  programs.plasma.hotkeys.commands.dictation = {
    name = "Dictation";
    comment = "Start or stop voice dictation";
    key = "Meta+H";
    command = "${dictate}/bin/dictate";
  };
}
