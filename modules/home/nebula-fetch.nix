# `nebula-fetch`: fastfetch with a spinning ASCII planet on the left (task_021).
# The planet is drawn as coloured characters (assets/nebula/render.awk), turned into PNG frames
# at build time, and played by Kitty as an animation. Kitty plays the frames itself, so the
# shell is never touched: no cursor tricks, no background loop. Other terminals get plain fastfetch.
{ config, lib, pkgs, ... }:
let
  cfg = config.my.nebulaFetch;
  frameCount = 60;   # frames per full turn
  frameGap = 100;    # ms between frames: 60 * 100 ms = 6 s per turn
  width = 40;        # planet area in columns
  height = 19;       # rows the planet is drawn in: the number of info lines in shell.nix, so it fills the block
                     # (the script stretches the picture to the real line count if the text changes)
  textIndent = 42;   # columns skipped so the info text starts right of the planet

  # fonts for librsvg: the planet's characters use JetBrains Mono Nerd Font Mono (the monospace font, see render.awk)
  fontsConf = pkgs.makeFontsConf { fontDirectories = [ pkgs.nerd-fonts.jetbrains-mono pkgs.dejavu_fonts ]; };

  svgFrames = pkgs.runCommand "nebula-planet-svg" {
    nativeBuildInputs = [ pkgs.gawk ];
  } ''
    mkdir -p $out
    awk -v frames=${toString frameCount} -v W=${toString width} -v H=${toString height} \
        -v outdir=$out -f ${../../assets/nebula/render.awk}
  '';

  frames = pkgs.runCommand "nebula-planet-frames" {
    nativeBuildInputs = [ pkgs.librsvg ];
  } ''
    mkdir -p $out
    export FONTCONFIG_FILE=${fontsConf}
    for svg in ${svgFrames}/frame-*.svg; do
      rsvg-convert -o "$out/$(basename "$svg" .svg).png" "$svg"
    done
  '';

  nebulaFetch = pkgs.writeShellApplication {
    name = "nebula-fetch";
    runtimeInputs = [ pkgs.fastfetch pkgs.coreutils pkgs.gnused ];
    text = ''
      # Not Kitty: plain fastfetch.
      if [ -z "''${KITTY_WINDOW_ID:-}" ]; then
        exec fastfetch
      fi

      frames_dir="${frames}"
      esc=$'\033'
      st="$esc\\"   # string terminator: ESC and backslash
      pad=$(printf '%*s' ${toString textIndent} "")

      # Send one Kitty graphics command with a payload file (base64, 4096 bytes per chunk).
      # $1 = keys for the first chunk, $2 = keys for the next chunks, $3 = file
      transmit() {
        local keys=$1 subkeys=$2 file=$3 data chunk more first=1
        data=$(base64 -w0 "$file")
        while [ -n "$data" ]; do
          chunk=''${data:0:4096}
          data=''${data:4096}
          more=0
          if [ -n "$data" ]; then more=1; fi
          if [ $first -eq 1 ]; then
            printf '%s_G%s,m=%d;%s%s' "$esc" "$keys" "$more" "$chunk" "$st"
            first=0
          else
            printf '%s_G%s,m=%d;%s%s' "$esc" "$subkeys" "$more" "$chunk" "$st"
          fi
        done
      }

      # Send a Kitty graphics command without payload.
      control() {
        printf '%s_G%s%s' "$esc" "$1" "$st"
      }

      # the info text first, so the planet can take exactly the height of the text block
      # --pipe false keeps the colours: fastfetch drops them whenever its output goes into a pipe
      info=$(fastfetch --logo none --pipe false | sed "s/^/$pad/")
      lines=$(printf '%s\n' "$info" | wc -l)

      # 1. first frame: show it at the cursor (the top left of the block); C=1 keeps the cursor there
      transmit "a=T,i=1,f=100,r=$lines,c=${toString width},C=1,q=2" "q=2" "$frames_dir/frame-00.png"
      # 2. the other frames, each with a gap, under the same image id
      for n in $(seq 1 ${toString (frameCount - 1)}); do
        transmit "a=f,i=1,f=100,z=${toString frameGap},q=2" "a=f,q=2" "$(printf '%s/frame-%02d.png' "$frames_dir" "$n")"
      done
      # 3. gap for the first frame, then loop forever (s=3 loops, v=1 means infinite)
      control "a=a,i=1,r=1,z=${toString frameGap},q=2"
      control "a=a,i=1,s=3,v=1,q=2"

      # 4. the info text, every line indented past the planet; the planet has the same height,
      # so there is no empty space under it and the prompt comes below both
      printf '%s\n' "$info"
    '';
  };
in
{
  options.my.nebulaFetch.enable = lib.mkEnableOption "the animated Nebula planet in new terminals (nebula-fetch) instead of plain fastfetch";

  config = lib.mkIf cfg.enable {
    home.packages = [ nebulaFetch ];   # run as `nebula-fetch`, called by shell.nix
    # on this host, plain `fastfetch` in an interactive shell is the same command: one name to remember.
    # Scripts are not affected, aliases only work in interactive shells.
    programs.bash.shellAliases.fastfetch = "nebula-fetch";
  };
}
