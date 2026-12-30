# Capture card (MACROSILICON C8 USB3.0): picture in mpv, its audio on the default output.
# One ffmpeg reads the card and copies the picture to the virtual camera /dev/video10
# (modules/nixos/capture-card.nix, task_045); mpv, OBS and Discord read that copy.
# Replaces the hand-written ~/.local/bin/capture-card (task_023). Start it from the launcher.
# Errors show as a desktop notification, because the launcher has no terminal (task_051).
{ pkgs, ... }:
let
  # Settings in one place, so a change can be tested in one rebuild
  fps = 60;             # frames per second from the card
  # 720p, not 1080p: uncompressed 1080p60 saturates the card's USB link (audio resyncs), and MJPEG from the card arrives damaged
  # (purple stripes). 720p60 YUYV is less than half the USB load of 1080p60 and has no JPEG step. Switch and PS5 both fit.
  videoSize = "1280x720";   # the size read from the card and copied to the virtual camera
  loopMs = 120;         # audio buffer in ms: longer absorbs the clock drift between card and PC (audio is this much behind)
  device = "/dev/v4l/by-id/usb-MACROSILICON_C8_USB3.0_Video_20210623-video-index0";   # the card itself, read once
  virtualCam = "/dev/video10";   # the copy that mpv, OBS and Discord read ("Capture Card")
  # The sound comes from the PC's Line In: the card's audio-out cable goes into it (task_052). The card's own USB audio
  # sounded dead and cracked, so only its picture uses USB. Name as shown by "wpctl status" (Sources).
  audioIn = "Starship/Matisse HD Audio Controller Analog Stereo";

  capture = pkgs.writeShellApplication {
    name = "capture-card";
    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      gnused
      pipewire      # pw-loopback, pw-link
      wireplumber   # wpctl: finds the card and the default output
      mpv           # the picture window
      ffmpeg-headless   # copies the card's picture to the virtual camera
      libnotify     # notify-send: error messages on the desktop
    ];
    text = ''
      # Capture card viewer and audio in one command (PS5, Switch, any console):
      # mpv shows the picture (USB), the sound comes from the PC's Line In and plays on the default output.
      # Close the mpv window (q) and both stop.

      # Background processes of this script; empty until they start
      LOOP=""
      WATCH=""
      COPY=""

      # stop the audio loop, the watcher and the copy whenever this script ends, also on errors
      stop_all() {
        for p in "$LOOP" "$WATCH" "$COPY"; do
          [ -n "$p" ] && kill "$p" 2>/dev/null || true
        done
      }
      trap stop_all EXIT

      # show the error on the desktop (the launcher has no terminal), print it to the log, and stop
      fail() {
        echo "$1" >&2
        notify-send -u critical -a "Capture Card" "Capture Card" "$1" 2>/dev/null || true
        exit 1
      }

      # find the Line In's serial number (pw-loopback -C needs it, the name does not work)
      input_id=$(wpctl status | grep "${audioIn}" | grep -o -E '[0-9]+\.' | head -1 | tr -d . || true)
      input_serial=$(wpctl inspect "$input_id" 2>/dev/null | grep -o -E 'object.serial = "[0-9]+"' | grep -o -E '[0-9]+' || true)
      if [ -z "$input_serial" ]; then
        fail "Line In not found. Check that the card's audio cable is in the PC's Line In."
      fi

      # audio loop from the Line In to the default output; the buffer (-l) absorbs the clock drift between the card and the PC
      pw-loopback -C "$input_serial" -l ${toString loopMs} &
      LOOP=$!

      # moves the loop to the default output whenever the default output changes
      follow_default() {
        local lid="" target current="" ch
        for _ in $(seq 30); do
          lid=$(pw-link -o | grep -o -E 'output.pw-loopback-[0-9]+' | head -1 || true)
          [ -n "$lid" ] && break
          sleep 1
        done
        [ -z "$lid" ] && return
        while kill -0 "$LOOP" 2>/dev/null; do
          target=$(wpctl inspect @DEFAULT_AUDIO_SINK@ 2>/dev/null | grep -o -E 'node.name = "[^"]+"' | cut -d'"' -f2 || true)
          if [ -n "$target" ] && [ "$target" != "$current" ]; then
            for ch in FL FR; do
              [ -n "$current" ] && pw-link -d "$lid:output_$ch" "$current:playback_$ch" 2>/dev/null || true
              pw-link -d "$lid:output_$ch" "easyeffects_sink:playback_$ch" 2>/dev/null || true
              pw-link "$lid:output_$ch" "$target:playback_$ch" 2>/dev/null || true
            done
            current="$target"
          fi
          sleep 3
        done
      }
      follow_default &
      WATCH=$!

      # the virtual camera comes from modules/nixos/capture-card.nix; without it there is no copy to read
      if [ ! -e "${virtualCam}" ]; then
        fail "Virtual camera ${virtualCam} not found. Reboot once after switching the system."
      fi

      # the picture: one reader on the card, uncompressed YUYV at 720p60. The frames are copied as they are
      # (-c:v copy): no decoding, no conversion, so the copy adds almost no delay and no CPU load.
      # mpv, OBS and Discord read the copy.
      # Stops when this script ends.
      ffmpeg -hide_banner -loglevel warning -nostdin \
        -fflags nobuffer -flags low_delay \
        -f v4l2 -input_format yuyv422 -video_size ${videoSize} -framerate ${toString fps} -i "${device}" \
        -c:v copy -an -f v4l2 "${virtualCam}" &   # copy the raw frames unchanged
      COPY=$!
      sleep 1   # give ffmpeg time to set the format on the virtual camera before mpv opens it

      # the copy stops early when the card is busy or lost on USB: no picture, so say so
      if ! kill -0 "$COPY" 2>/dev/null; then
        fail "Capture card could not be read. It may be busy or disconnected: unplug it, wait 10 seconds, plug it back in."
      fi

      # the picture window; runs in the foreground, so closing mpv ends the script
      if ! mpv --profile=low-latency --untimed \
        --demuxer-lavf-o=video_size=${videoSize},framerate=${toString fps} \
        "av://v4l2:${virtualCam}"; then
        fail "The picture window could not show the capture card. See: journalctl --user -b | grep capture-card"
      fi
    '';
  };
in
{
  home.packages = [ capture ];

  # Launcher in the start menu and the taskbar search
  xdg.desktopEntries.capture-card = {
    name = "Capture Card";
    comment = "Capture card picture (mpv) and audio on the default output";  # shown under the name
    exec = "${capture}/bin/capture-card";
    icon = "camera-video";    # standard icon name from the icon theme
    terminal = false;         # no terminal window
    categories = [ "AudioVideo" "Video" ];
  };
}
