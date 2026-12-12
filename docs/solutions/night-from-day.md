# Night versions from the day drawing (v0.6.14)

**Problem.** Night layers, the cabin and characters drawn separately by the image model never match the
day drawing pixel for pixel: the scene visibly jumps at the day/night swap (the night cabin was even
2 px narrower), and night sheets brought their own colour quirks (garish magenta cherry trees).

**Fix.** `tools/night_grade.py` makes every night picture from its day picture: per-channel moonlight
multiply (land / far / char / home strengths). Glow (lava, crystals) is kept only on small, bright,
highly saturated spots (candidate mask minus its disc opening). Far layers get no glow at all: a desert's
sunlit sand has exactly a glow's colours. The cabin's window glass and lantern are lit by region.

**Also.** The ground is one picture per world split into the meadow and underground layers at the
screen row where they meet; neither layer moves with the wrist, so they always line up.

## Swing poses without new art (v0.6.17)
`tools/swing_frames.py` cuts the hero's front arm off the torso band (every armour tier), then
turns the arm about the shoulder and each tool about its grip on the host (`+distort SRT`; the
band cannot rotate images). The game places the arm at the shoulder and the tool at the hand from
the pivots it writes to `swing.lua`. Arms turn with nearest-neighbour (stay pixel art), tools with
smooth resampling (they are already smoothly downscaled icons).
