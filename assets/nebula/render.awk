# Renders the frames of a spinning ASCII planet with a ring and a hazy nebula surface.
# The planet turns around its own axis, so the haze drifts across the surface.
# The axis is tilted 45 degrees in the picture, and the ring opens and closes as the planet turns.
# Colours follow the Terraria Nebula Blaze: violet-pink glow, hot white core, sparkles.
# Output is SVG (one character per cell, coloured), so Nix can turn it into PNG frames for Kitty.
# Usage: awk -v frames=60 -v W=40 -v H=12 -v outdir=DIR -f render.awk
# Writes DIR/frame-NN.svg
BEGIN {
  cw = 10; chh = 20; fs = 16           # cell size in pixels and font size
  pi = 3.14159265
  ramp = " .:-=+*#%@"                  # shading from dark to bright
  nr = length(ramp)
  # nebula colours from dark violet to light pink, then the hot core
  npal = split("#5f005f #5f0087 #5f00af #870087 #af00af #af00ff #d700d7 #d75fff #d787ff #ff87ff #ffafff #ffd7ff", pal, " ")
  hot = "#ffffff"
  ringFront = "#ffafff"; ringBase = 0.4; ringSwing = 0.22; ringBack = "#875faf"
  starDim = "#5f5f87"
  Rx = 10.5                            # sphere radius in columns; the tilted ring reaches about 1.85 of it
  Ry = 5.25                            # sphere radius in rows; a row is about twice as tall as a column
  Lx = -0.5; Ly = 0.6; Lz = 0.7        # light from the upper left, in front of the planet
  ln = sqrt(Lx * Lx + Ly * Ly + Lz * Lz)
  Lx /= ln; Ly /= ln; Lz /= ln
  # the planet's axis is tilted 45 degrees in the picture. Each screen point is turned back by
  # -45 degrees into the planet's own frame; the light is turned the same way.
  beta = 45 * pi / 180
  cb = cos(beta); sb = sin(beta)
  Lpx = Lx * cb + Ly * sb; Lpy = -Lx * sb + Ly * cb; Lpz = Lz

  for (f = 0; f < frames; f++) {
    theta = 2 * pi * f / frames        # spin angle of this frame
    # the ring opens and closes once per turn (ring flatness: smaller = seen more from the side)
    ringT = ringBase + ringSwing * sin(theta)
    file = sprintf("%s/frame-%02d.svg", outdir, f)
    print "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" W * cw "\" height=\"" H * chh "\">" > file
    for (row = 0; row < H; row++) {
      # the last row stays empty in every frame: one blank line above the prompt (task_044)
      if (row == H - 1) continue
      for (col = 0; col < W; col++) {
        ch = ""
        c = ""
        u = (col + 0.5 - W / 2) / Rx   # horizontal position, sphere units
        v = (row + 0.5 - H / 2) / Ry   # vertical position, sphere units (down is positive)
        d2 = u * u + v * v
        onSphere = (d2 <= 1)

        # planet frame (y up): screen point turned back by the axis tilt
        yup = -v
        qx = u * cb + yup * sb
        qy = -u * sb + yup * cb
        pv = -qy                       # planet-frame down
        rr = sqrt(qx * qx + (pv / ringT) * (pv / ringT))
        onRing = (rr > 1.4 && rr < 1.85)

        if (onSphere) {
          x = qx; y = qy; z = sqrt(1 - d2)          # surface normal in the planet frame, y up
          # spin around the planet's own axis: the texture moves with the planet
          xr = x * cos(theta) + z * sin(theta)
          zr = -x * sin(theta) + z * cos(theta)
          lon = atan2(xr, zr)
          lat = atan2(y, sqrt(xr * xr + zr * zr))
          # nebula haze: smooth, soft overlapping waves (integer factors keep lon continuous)
          haze = 0.5 + 0.25 * sin(3 * lon + 2 * lat) + 0.2 * sin(5 * lat - 2 * lon + 1.3) \
                     + 0.15 * sin(7 * lon + 4 * lat)
          light = x * Lpx + y * Lpy + z * Lpz
          if (light < 0) light = 0
          shade = 0.1 + 0.45 * light + 0.45 * haze
          if (shade > 0.999) shade = 0.999
          if (shade < 0) shade = 0
          if (shade > 0.9) {
            ch = "*"; c = hot          # bright glints where the light is strongest
          } else {
            idx = int(shade * nr) + 1
            ch = substr(ramp, idx, 1)
            c = pal[int(shade * npal) + 1]
          }
        }

        # ring: a flat ellipse around the planet; the part in front (pv > 0) covers the planet
        if (onRing) {
          if (pv > 0) { ch = "="; c = ringFront }
          else if (!onSphere) { ch = "-"; c = ringBack }
        }

        # stars: fixed places in the background, each one twinkles every 20 frames
        if (!onSphere && !onRing) {
          h = (col * 73 + row * 151) % 97
          if (h < 3 && (f + h) % 20 < 10) { ch = "."; c = starDim }
        }

        if (ch != "") {
          x_px = col * cw + cw / 2
          y_px = row * chh + chh * 0.8
          print "<text x=\"" x_px "\" y=\"" y_px "\" text-anchor=\"middle\" font-family=\"JetBrainsMono Nerd Font Mono\" font-size=\"" fs "\" fill=\"" c "\">" ch "</text>" > file
        }
      }
    }
    print "</svg>" > file
    close(file)
  }
}
