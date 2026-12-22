# Capture card (MACROSILICON C8 USB3.0): picture in mpv, its audio on the default output.
# One ffmpeg reads the card and copies the picture to the virtual camera /dev/video10
# (modules/nixos/capture-card.nix, task_045); mpv, OBS and Discord read that copy.
# Replaces the hand-written ~/.local/bin/capture-card (task_023). Start it from the launcher.
{ pkgs, ... }:
let
  # Settings in one place, so a change can be tested in one rebuild
  fps = 60;             # 60 = MJPEG 1080p60 from the card (light on USB); uncompressed YUYV made the audio resync (task_045 test)
  loopMs = 120;         # audio buffer in ms: longer absorbs the clock drift between card and PC (audio is this much behind)
  device = "/dev/v4l/by-id/usb-MACROSILICON_C8_USB3.0_Video_20210623-video-index0";   # the card itself, read once
  virtualCam = "/dev/video10";   # the copy that mpv, OBS and Discord read ("Capture Card")
  cardName = "C8 USB3.0 Video Analog Stereo";   # name as shown by "wpctl status"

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
    ];
    text = ''
      # Capture card viewer and audio in one command (PS5, Switch, any console):
      # mpv shows the picture, the card's audio plays on the default output.
      # Close the mpv window (q) and both stop.

      # find the card's serial number (pw-loopback -C needs it, the name does not work)
      card_id=$(wpctl status | grep "${cardName}" | grep -o -E '[0-9]+\.' | head -1 | tr -d . || true)
      card_serial=$(wpctl inspect "$card_id" 2>/dev/null | grep -o -E 'object.serial = "[0-9]+"' | grep -o -E '[0-9]+' || true)
      if [ -z "$card_serial" ]; then
        echo "Capture card not found. Is it plugged in?" >&2
        exit 1
      fi

      # audio loop from the card; the buffer (-l) absorbs the drift between the card's clock and the PC's
      pw-loopback -C "$card_serial" -l ${toString loopMs} &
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
        echo "Virtual camera ${virtualCam} not found. Set my.captureCard.enable and reboot." >&2
        kill "$LOOP" "$WATCH" 2>/dev/null || true
        exit 1
      fi

      # the picture: one reader on the card, MJPEG (light on USB). The MJPEG frames are copied as they are
      # (-c:v copy): no decoding, no conversion, so the copy adds almost no delay and no CPU load.
      # Uncompressed YUYV from the card made the audio resync (task_045 test). mpv, OBS and Discord read the copy.
      # Stops when this script ends.
      ffmpeg -hide_banner -loglevel warning -nostdin \
        -fflags nobuffer -flags low_delay \
        -f v4l2 -input_format mjpeg -video_size 1920x1080 -framerate ${toString fps} -i "${device}" \
        -c:v copy -an -f v4l2 "${virtualCam}" &   # copy the MJPEG frames unchanged (the virtual camera then carries MJPEG too)
      COPY=$!
      sleep 1   # give ffmpeg time to set the format on the virtual camera before mpv opens it

      # stop the audio loop, the watcher and the copy when this script ends
      trap 'kill "$LOOP" "$WATCH" "$COPY" 2>/dev/null' EXIT

      # the picture window; runs in the foreground, so closing mpv ends the script
      mpv --profile=low-latency --untimed \
        --demuxer-lavf-o=video_size=1920x1080,input_format=mjpeg,framerate=${toString fps} \
        "av://v4l2:${virtualCam}"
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
