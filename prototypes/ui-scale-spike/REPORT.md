<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Interface scale spike: the full report, copied from the session's scratch folder so it is kept.
     Paths under /tmp/ in it name that scratch folder, which a reboot clears; the probe
     scripts they point at are kept in this folder or under prototypes/adr-probes/. -->

# UI scale spike: report

For ADR-0011 (the interface layer), architecture § 19 row 12. Spike run 2026-12-12.

Godot 4.7.2 stable (official Linux build), Compatibility renderer, OpenGL 3 on llvmpipe (Mesa 25.2.8,
software rendering), under Xvfb with a 3840x2160 screen and no window manager. Cloud container,
4 cores shared with other spikes running at the same time. Timings are for comparing ways, not
budgets.

Prototype: `prototypes/ui-scale-spike/` (source and five pictures). Working copy, logs and every
crop: `/tmp/claude-0/s/486740622801/scratchpad/spikes/ui-scale-spike/` (`out/r` the main runs,
`out/g` the GDD's own scales, `out/fm` the font-setting matrix, `out/p` pointer, `out/l` layout,
`out/v` live change, `out/w` world, `out/analyse_*.txt` the analysis).

## First, a mismatch in the brief

The brief asks for a fractional scale "1.0 to 2.0". The GDD (`design/gdd/interface-foundation.md`,
rule 2 and formula 1) defines `ui_scale = min(screen_w / 640, screen_h / 360)`, which is 2.0 at
1280x720, 3.0 at 1920x1080, 2.625 at 1680x1050, 6.0 at 3840x2160. The GDD has no player scale
multiplier; the player option is a text size (rule 36). So I measured both: the brief's factors
(1.0, 1.1, 1.25, 1.5, 1.75, 2.0, and 3.0) at the brief's seven windows, and the GDD's own values
(2.0, 2.133, 2.625, 3.0, 4.0, 6.0) on the GDD's example screens. The engine does not care which
is meant: every result below depends only on whether the scale is a whole number. Which number
`ui_scale` means is for ADR-0011 to state.

## The ways built

Every way draws the same test corner, laid out in units: a nine-slice plate (art painted at
12 px a unit, the GDD's figure), a reading line (body 10) and a hand line (body 17) in an
outline serif (Liberation Serif, smooth, standing in for the game's faces), rows of 1-unit
lines, two 30x36-unit portrait frames (with and without mipmaps), over a world picture in a
`SubViewport` 540 lines high, sized by code (ADR-0002 Decision 8), drawn to the window by a
`TextureRect` with linear filtering on a `CanvasLayer` of its own.

| Name | What it is |
|---|---|
| a1 | Root `Window.content_scale_factor = s`, stretch mode disabled |
| a2 | Root stretch `canvas_items`, aspect `expand`, base size 640x360 (the GDD's formulas 1 and 2 done by the engine), factor = s / formula 1 |
| a1_snap, b_snap | a1 or b with the root viewport's `snap_2d_transforms_to_pixel` and `snap_2d_vertices_to_pixel` on |
| b | `CanvasLayer.scale = s` on the interface layer only |
| c | Root `Control.scale = s` |
| e: b_ovr, c_ovr | b or c plus `Viewport.oversampling_override = s` (per-viewport oversampling, new in 4.5; members `oversampling` and `oversampling_override` are in the 4.7.2 class reference) |
| b_msdf | b with the font as a multichannel signed distance field (`FontFile.multichannel_signed_distance_field`) |
| d | No engine scaling. The kit multiplies units by s itself: edges at `round(u * s)`, 1-unit lines `max(1, round(t * s))` thick, font sizes `round(body * s)` whole pixels, nine-slice margins `round(4 * s)` |

## Answers

| # | Question | Answer | Status | How |
|---|---|---|---|---|
| 1a | Stretch settings and `content_scale_factor` | They scale the root viewport's canvas and every `CanvasLayer` in it, the world's display layer included. Font oversampling follows the factor (`get_oversampling()` = s). The world's `SubViewport` keeps its 540 lines when its size is set by code; inside a `SubViewportContainer` with `stretch` it is resized with the interface scale (1920x1080 at s 1 became 1536x864 at s 1.25). The two separate cleanly only if the world is sized by code. `content_scale_factor` also works with stretch mode `disabled`. a2 does formulas 1 and 2 itself, but rounds the canvas to whole units (853 for 853.33 at 2560x1080) | MEASURED | `--test world`, `--test layout`, `probe.gd` |
| 1b, 1c | `CanvasLayer.scale`, `Control.scale` | Scale geometry; oversampling stays 1.0, so text is a bitmap drawn at body size and scaled: ink height 16 px where native is 19 at s 2.0, edge pixels partly covered 99 to 100% of the time | MEASURED | `--test crisp` |
| 1d | Kit multiplies | Text and edges are native by construction; the only way with even 1-unit borders at fractional s | MEASURED | `--test crisp` |
| 1e | New in 4.5 to 4.7 | `Viewport.oversampling_override` makes b and c draw text exactly as a1 does (identical figures). It is viewport-wide: unscaled text in the same viewport is oversampled too. Nothing else found for this in the reference; MSDF fonts are older | MEASURED | `--test crisp` (b_ovr, c_ovr) |
| 2 text | Is text crisp? | Way d: native at every scale. Ways a1, a2, b_ovr, c_ovr: same as native at whole-number scales (1, 2, 3, 4, 6); visibly softer at every fractional one (1.1, 1.25, 1.5, 1.75, 2.133, 2.625). Share of edge pixels that are part-covered, reading line at 1920x1080: s 1.25, native 0.76, engine 0.98; s 1.5, 0.70 against 0.90; s 1.75, 0.59 against 0.87. No hinting or subpixel setting closes the gap (6 combinations: engine 0.96 to 0.99 against native 0.76 to 0.80 at s 1.25). Vertex snapping narrows it at some scales (s 1.5: 0.74) not others (s 1.25: 0.92). Ways b and c without the override: soft at every scale but 1. MSDF: edges sharp at every scale but glyphs heavier and taller (15 px against 13 at s 1.5, 29 against 26 at s 3) | MEASURED | `analyse.py` on every crop, against way d at the same window and scale; picture 03 |
| 2 why | Why engine-scaled text is soft | Glyph quads land on fractional pixel positions and are filtered, and the raster size steps with hinting: at 26.25 px (s 2.625) the engine's line is as tall as native 27 px (25 px of ink), the kit's 26 px is 22 | INFERRED (positions); MEASURED (heights) | `probe_size.gd`, snap variant |
| 2 borders | Do 1-unit borders stay even? | With any engine scaling at a fractional s, no: a 1-unit line is 1 or 2 px by where it falls (s 1.25: 1,1,2,1,1,1,2,1,1,1,2,1; s 2.625: 2 or 3). Never blurred (0 part-covered pixels; rectangles are not antialiased). Snapping does not help: it cannot make 1.25 px whole. Way d with edge rounding is also uneven; way d with the hairline rule (`max(1, round(t * s))`, position rounded) is even at every scale and window measured | MEASURED | `analyse.py` rows A, B and the two horizontal sets; picture 04 |
| 2 textures | Do textures stay sharp or shimmer? | The same in every way. Without mipmaps, art painted at 12 px a unit aliases when drawn smaller at any ratio that is not a whole divisor of 12: a 1-px checker that should read flat grey has a spread of 36 to 46 (in 255) at s 1.1, 1.25, 1.75; with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` it is under 1. Mipmaps cost some sharpness: RMS error against an exact area average is 0.4 to 16.9 with mipmaps, 0.7 to 17 without | MEASURED (still frames); shimmer in motion NOT MEASURED | portrait crops vs a PIL box filter |
| 3 hits | Do clicks reach the right control? | Yes in every way: 8 of 8 points per case (0.4 unit inside or outside a shared edge, corners), 5 cases each, ways a1, a2, b, c, d. Clicks sent through `Input.parse_input_event`, the path X11 events take | MEASURED | `--test pointer` |
| 3 pointer | Does a drawn pointer sit under the system cursor? | A `Control` pointer under engine scaling is off by up to 1 px on each axis, because `gui_snap_controls_to_pixels` (on by default) rounds Control positions to whole canvas units, not pixels (at s 3, a Control at 10.2 units lands at 30 px, at 10.6 at 33 px). A `Node2D` pointer (a `Polygon2D`) is exact in every way and moves 1 px for each 1 px of the system cursor. In way d both are exact | MEASURED | `--test pointer` (the X pointer moved with `DisplayServer.warp_mouse` and read back), `probe_snap.gd` |
| 4 layout | Does a HUD-like layout keep its margins and text size? | Way d: every marker exactly where formulas 1 to 3 put it at all 12 windows (the brief's seven plus 960x540, 640x360, 480x270, 3440x1440, 1680x1050); safe margin 8 units = 8 x ui_scale px. b_ovr: 1 px off at 2560x1080 (Control snapping of the edge frame's 106.67). a2: 2 px off at 2560x1080 (the engine rounds the canvas to 853 units). On 21:9 and 3440x1440 the HUD stays in the middle sixteen ninths. Text floor (formula 5) met at every supported window; not met at 1024x768 (16 px against 18) and below, as the GDD foresees | MEASURED | `--test layout`, picture 05 |
| 4 small | A window smaller than the design's smallest | Formula 1 goes on working below 1.0 (480x270 gives 0.75, all in place, text 7.5 px). `Window.min_size = 1280x720` clamps each side (asking 1024x768 gave 1280x768), with or without stretch | MEASURED (no window manager); behaviour under a real one NOT MEASURED | `--test layout`, `probe_min.gd` |
| 5 | Changing scale while running | Every way shows the new scale whole on the very next drawn frame (8 of 8 changes; the next frame equals a frame three later). Setting the engine scale costs 0.07 to 0.15 ms; way d rebuilding about 75 nodes costs 1.1 to 1.3 ms median, 2.6 worst. The next frame took 22 to 44 ms against a baseline of 19 to 39 ms, within this machine's noise | MEASURED (software rendering, shared cores) | `--test live`, 7 frames baseline, 8 changes |
| 6 | The world under it | Pixel-identical (largest difference 0 in 255) in the world picture and in the window outside the interface, scaled against unscaled, for a1, a2, b, b_ovr, c, d at 1920x1080 s 1.25, 3840x2160 s 2.0, 2560x1080 s 1.1. The world stays 960x540, 1280x540 by the window's shape | MEASURED | `--test world` |

## What ADR-0011 should decide

1. **Way: d, the kit multiplies.** Engine scaling of either kind (root factor, stretch, layer
   or Control scale with oversampling) gives the same text as native only when `ui_scale` is a
   whole number. Common screens are not: 1366x768 (2.133), 1600x900 (2.5), 1680x1050 (2.625).
   And no engine way keeps 1-unit borders even at a fractional scale. Way d does both, places
   every marker exactly, and its drawn pointer is exact. Its cost: every kit piece sizes itself
   (theme font sizes, container separations, style box and nine-slice margins), and the kit
   lays out again on a resize or text-size change (about 1 ms here for 75 nodes, shown on the
   next frame). The engine fallback, if that cost is refused, is a2 (stretch `canvas_items`,
   `expand`, base 640x360): exact at whole-number ui_scale, softer text and uneven borders
   otherwise, and 1 to 2 px of drift on wide screens.
2. **Engine settings under d:** stretch mode `disabled`, `content_scale_factor` 1.0, no
   `oversampling_override`, interface `CanvasLayer` unscaled. The world's `SubViewport` is sized
   by code, never by a stretching container.
3. **A unit in engine terms:** `ui_scale` screen pixels, `ui_scale` from formula 1 and not
   rounded. The kit's coordinates are window pixels.
4. **Rounding rule:** a piece's edges at `round(u * ui_scale)`, each edge on its own (rule 2's
   "drawn on the nearer pixel"); a line meant to be 1 unit (or t units) thick is
   `max(1, round(t * ui_scale))` pixels thick at a rounded position, so all borders of one kind
   are the same width. Measured: edge rounding alone gives 1-or-2-px borders.
5. **Fonts:** dynamic outline fonts (not MSDF: its edges are sharp but its letters come out
   heavier and taller than the outline face), size in whole pixels `round(body * ui_scale)`,
   grey antialiasing, drawn unscaled so no font mipmaps are needed. Hinting and subpixel
   positioning did not change crispness under d (all six combinations native); keep the
   defaults, but note `ResourceImporterDynamicFont.hinting`'s default changed in 4.7
   (`breaking-changes.md`) and this spike loaded fonts at run time with `FontFile` defaults.
   Font sizes step with hinting (26 px and 27 px differ by 3 px of ink), which formula 5's
   floor should be checked against with the real faces.
6. **Interface art:** painted at 12 px a unit and always drawn smaller, so imported with
   mipmaps and drawn with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
7. **The pointer:** a `Node2D` (or a Control with snapping off) at the interface's mouse
   position, not a snapped Control.
8. **Window:** `min_size` 1280x720 for rule 5.

## What stays open, and what a person must look at

Not measured here: a graphics card (Forward+ or Mobile), a real window manager (drag-resizing,
maximise, fullscreen on a smaller display), the operating system's own display scaling
(Windows at 125 or 150%, macOS Retina, `DisplayServer.screen_get_scale`), shimmer while a piece
moves or fades, the real faces, frame cost on a real machine.

Manual check, on a real PC with a graphics card, for the chosen way and for a2 side by side:

1. Run the prototype (README) windowed at 1920x1080 and 1680x1050, and full screen on a 1366x768
   or 1600x900 laptop and on a 4K screen at 100% and at 150% OS scaling.
2. At arm's length, look at the reading line, the hand line and the 1-unit rows. Pass: letters
   as sharp as the same font in a text editor at that size; every line in a row the same
   width. Fail: grey, furry letters; a row where some lines are visibly thicker.
3. Drag the window edge slowly. Pass: pieces jump by whole pixels and settle sharp; text never
   blurs while still. Fail: soft text after the drag stops, or a frame drawn at the old scale.
4. Move the mouse slowly over the plates with the game's pointer shown. Pass: the drawn pointer
   never leaves the system cursor's tip. Fail: it lags or sits a pixel off.
5. Watch a portrait frame while a panel slides in. Pass: studs and grain stay steady. Fail:
   crawling or flashing detail.
6. The owner looks at the text at 1366x768 and 1680x1050 under a2: if it is acceptable to them,
   a2 stays a fallback; if not, d is required.
