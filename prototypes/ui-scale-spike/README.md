<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# UI scale spike

**Status: concluded (2026-12-12).** Throwaway engine spike (Godot 4.7.2, GDScript, Compatibility).
Nothing in this folder is to be moved into the game; nothing outside it references it. Evidence for
ADR-0011 (architecture § 19 row 12).

## The question

How to draw the interface at the window's own resolution with a fractional scale over a world
that is a 540-line picture scaled up, with crisp text and even borders at every window size.
Ways compared: the root window's content scale and stretch (a1, a2), `CanvasLayer.scale` (b),
a root `Control.scale` (c), the kit multiplying its own sizes and rounding (d), and 4.5's
per-viewport `oversampling_override` (b_ovr, c_ovr), plus an MSDF font (b_msdf) and 2D pixel
snapping (a1_snap, b_snap).

## How to run

From this folder, with no display, always under `timeout` (a script error leaves Godot sitting):

```
./run.sh <out dir> <test> <way> [<way> ...]         # e.g. ./run.sh /tmp/o crisp d a1 b
python3 -I analyse.py <out dir> d a1 b ...           # after a crisp run; d must be among them
python3 -I compose.py <out dir> <pictures dir>       # the stacked pictures in shots/
./font_matrix.sh <out dir>                           # hinting x subpixel settings, ways d and a1
```

`run.sh` wraps `xvfb-run -a -s "-screen 0 3840x2160x24" godot --path . --rendering-driver opengl3
-- --test <test> --way <way> --out <dir>`. On a machine with a screen, drop `xvfb-run`.
Tests: `crisp` (7 windows x 7 scales, crops and JSON), `crisp_gdd` (the GDD's own ui_scale on its
example screens), `crisp_one`, `pointer`, `layout`, `live`, `world`, `shots`. Ways: `a1 a2 b b_ovr
b_msdf c c_ovr d a1_snap b_snap`, and `a1_container` (world in a stretching container, for the
world test). Probes: `probe.gd`, `probe_snap.gd`, `probe_min.gd`, `probe_size.gd`, each run with
`-s res://<probe>.gd`. Fonts are read from `/usr/share/fonts/truetype/liberation/` (Liberation
Serif, standing in for the game's faces); the engine's own font is used if absent.

## Files

| File | What it is |
|---|---|
| `main.gd`, `main.tscn`, `project.godot` | Builds the world picture and the test interface, applies a way, runs one test, prints PASS/FAIL lines and a TOTAL |
| `analyse.py` | Measures text edges, 1-unit line widths, texture error from the crops, against way d |
| `compose.py` | Stacks crops into the pictures in `shots/` |
| `run.sh`, `font_matrix.sh` | Runners |
| `probe*.gd` | Small single questions (canvas scaling, Control snapping, minimum window, text height) |
| `shots/` | Five pictures (below) |

## Findings

llvmpipe (software), Xvfb, shared cloud cores. Full report with every figure:
`/tmp/claude-0/s/486740622801/scratchpad/arch/ui-scale-report.md` (session scratch; the findings
below carry its substance).

1. **Text.** Root content scale, stretch, or a layer/Control scale with `oversampling_override`
   draw text exactly like native text only at whole-number scales (1, 2, 3, 4, 6). At every
   fractional scale tried (1.1, 1.25, 1.5, 1.75, 2.133, 2.625) it is softer: part-covered edge
   pixels 0.98 against native 0.76 at s 1.25. No hinting or subpixel setting fixes it. A layer or
   Control scale without the override is a scaled bitmap at every scale but 1. MSDF is sharp but
   heavier and taller than the outline face. The kit multiplying sizes (way d) is native always.
2. **Borders.** At a fractional scale any engine scaling makes 1-unit lines 1 or 2 px (2 or 3 at
   2.625), never blurred. Only the kit's hairline rule, `max(1, round(t x s))` thick at a rounded
   position, keeps them even.
3. **Textures.** Art painted at 12 px a unit needs mipmaps: without them a 1-px pattern aliases
   (spread 36 to 46 in 255) at ratios that do not divide 12; with them under 1.
4. **Pointer.** Clicks hit the right control in every way (40 of 40 near-edge points). A
   Control drawn as the pointer is up to 1 px off under engine scaling because
   `gui_snap_controls_to_pixels` rounds Control positions to whole canvas units; a `Node2D` pointer
   is exact.
5. **Layout.** Way d places the HUD markers exactly at all 12 windows, 480x270 to 3840x2160 and
   21:9; the engine ways drift 1 to 2 px on 21:9 (the stretch rounds the canvas to 853 units).
   `Window.min_size` clamps each side.
6. **Live change.** Every way shows a new scale whole on the next frame; way d's relayout of 75
   nodes costs about 1.2 ms.
7. **World.** The world picture is pixel-identical whatever the interface does, as long as its
   `SubViewport` is sized by code; inside a stretching container it is resized with the scale.
8. **Not measured:** a graphics card, a real window manager, OS display scaling, shimmer in
   motion, the real faces. The report gives the manual check.

## Pictures (shots/)

| File | What it shows |
|---|---|
| `01_corner_1920x1080_s1.25.png` | The test corner at 1920x1080, scale 1.25, for d, a1, b, b_ovr, b_msdf, a1_snap (actual pixels) |
| `02_corner_3840x2160_s2.0.png` | The same at 3840x2160, scale 2.0, for d, a1, b, b_ovr |
| `03_text_x4_1920x1080_s1.25.png` | The reading line at 1.25, enlarged 4 times: native (d) against a1, b, b_ovr |
| `04_lines_x4_1920x1080_s1.25.png` | The 1-unit rows at 1.25, enlarged 4 times: d (upper vertical row and left horizontal set: edge rounding, uneven; lower vertical row and right horizontal set: the hairline rule, even), a1, a1_snap (all uneven) |
| `05_layout_d_2560x1080.jpg` | The HUD-like layout at 21:9 under way d, reduced to 960 wide |
