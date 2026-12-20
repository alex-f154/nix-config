# Capture card (MACROSILICON C8 USB3.0): picture in mpv, its audio on the default output.
# Replaces the hand-written ~/.local/bin/capture-card (task_023). Start it from the launcher.
{ pkgs, ... }:
let
  # Settings in one place, so a change can be tested in one rebuild
  fps = 60;             # 60 = uncompressed YUYV 1080p60 (the card lists it); set 30 if it stutters on the hubs
  loopMs = 120;         # audio buffer in ms: longer absorbs the clock drift between card and PC (audio is this much behind)
  device = "/dev/v4l/by-id/usb-MACROSILICON_C8_USB3.0_Video_20210623-video-index0";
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

      # stop the audio loop and the watcher when this script ends
      trap 'kill "$LOOP" "$WATCH" 2>/dev/null' EXIT

      # the picture: uncompressed YUYV, so no JPEG decoding can damage a frame (the green frames)
      # runs in the foreground, so closing mpv ends the script
      mpv --profile=low-latency --untimed \
        --demuxer-lavf-o=video_size=1920x1080,input_format=yuyv422,framerate=${toString fps} \
        "av://v4l2:${device}"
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
