# `nebula-fetch`: fastfetch with a spinning ASCII planet on the left (task_021).
# The planet turns around its own axis and keeps turning while the shell is in use. The frames are
# rendered at build time by assets/nebula/render.awk. Works in any terminal that understands the
# usual cursor codes; without a terminal it prints plain fastfetch.
{ pkgs, ... }:
let
  frameCount = 60;   # frames per full turn; at 0.1 s per frame one turn takes 6 s
  width = 40;        # planet area in columns
  height = 12;       # planet area in rows
  textIndent = 42;   # columns skipped so the info text starts right of the planet

  frames = pkgs.runCommand "nebula-planet-frames" {
    nativeBuildInputs = [ pkgs.gawk ];
  } ''
    mkdir -p $out
    awk -v frames=${toString frameCount} -v W=${toString width} -v H=${toString height} \
        -v outdir=$out -f ${../../assets/nebula/render.awk}
  '';

  nebulaFetch = pkgs.writeShellApplication {
    name = "nebula-fetch";
    runtimeInputs = [ pkgs.fastfetch pkgs.coreutils pkgs.gnused ];
    text = ''
      # No terminal (or a dumb one): plain fastfetch.
      if ! (exec 3>/dev/tty) 2>/dev/null || [ "''${TERM:-dumb}" = dumb ]; then
        exec fastfetch
      fi

      frames_dir="${frames}"
      esc=$'\033'
      pad=$(printf '%*s' ${toString textIndent} "")

      # Ask the terminal for the cursor position (ESC [ 6 n); it answers ESC [ row ; col R.
      read_row() {
        local _ row="" _col=""
        printf '%s[6n' "$esc" > /dev/tty
        IFS='[;' read -rs -d R -t 1 _ row _col < /dev/tty || true
        printf '%s' "$row"
      }

      # The info text, every line indented past the planet
      info=$(fastfetch --logo none | sed "s/^/$pad/")
      lines=$(printf '%s\n' "$info" | wc -l)
      printf '%s\n' "$info"

      # The planet is taller than the info text: add empty lines, so the prompt comes
      # below the whole planet and the planet never draws over it
      spare=$(( ${toString height} - lines ))
      while [ "$spare" -gt 0 ]; do
        printf '\n'
        lines=$((lines + 1))
        spare=$((spare - 1))
      done

      # The first line of the block is `lines` rows above the cursor now (this also works when the screen scrolled)
      end_row=$(read_row)
      if ! [[ $end_row =~ ^[0-9]+$ ]]; then
        exit 0   # no answer from the terminal: keep the plain text
      fi
      top=$((end_row - lines))

      # Background loop: draws the next frame at the same place. The cursor is saved and restored
      # around each frame, so what you type stays where it is. It stops when this shell exits.
      parent=$PPID   # the interactive shell that started this script; $$ would be this script
      (
        trap 'exit 0' HUP TERM INT
        frame=0
        animate=''${NEBULA_ANIMATE:-1}              # NEBULA_ANIMATE=0: draw one still frame, for tests
        while kill -0 "$parent" 2>/dev/null; do
          file=$(printf '%s/frame-%02d.txt' "$frames_dir" "$frame")
          printf '%s7' "$esc"                       # save cursor
          row=0
          while IFS= read -r line; do
            printf '%s[%d;1H%s' "$esc" $((top + row)) "$line"
            row=$((row + 1))
          done < "$file"
          printf '%s8' "$esc"                       # restore cursor
          if [ "$animate" = 0 ]; then break; fi
          frame=$(( (frame + 1) % ${toString frameCount} ))
          sleep 0.1
        done
      ) > /dev/tty 2>/dev/null &
      disown
    '';
  };
in
{
  home.packages = [ nebulaFetch ];   # run as `nebula-fetch`
}
