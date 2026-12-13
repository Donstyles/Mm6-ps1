# Interface kit story 013: the three voices measured on the kit sheet

Taken 2026-12-13 with `tests/visual/kit_sheet_voices_capture.tscn` under Xvfb (screen 3840x2160x24),
Godot 4.7.2, `--rendering-driver opengl3 --rendering-method gl_compatibility --resolution 1920x1080`,
user arguments `--text-size=standard`, `large`, `largest`, and `standard --plain`. Window and picture
1920x1080, 3 px a unit. All four faces are the stand-in (`fallback`, the engine's own face).

Two measures per sample:

- **Face body**: the face's ascent plus descent at the pixel size the kit sets (ADR-0011 Decision 2
  rule 3's measure, the one `body_per_em` is built on). Printed by the capture from the face.
- **Ink**: measured on the picture, the rows holding ink from the top of the tallest letter to the
  bottom of the lowest (GDD rule 35's own definition of "body"). The crops `crop-<sample>-<size>.png`
  show it: magnified twice, a ruler down the left edge (a tick each 2 px, a long tick each 10), green
  dashed rows at each run of ink's top and bottom.

## Standard (sheet-standard.png)

| Sample | Set in | Font px | Face body | Lines apart | Ink, top to bottom | Ink line tops |
|---|---|---|---|---|---|---|
| title | title | 55 | 76 | 84 | 43 | 21 |
| label | hand | 37 | 51 | 60 | 38 | 15 |
| choice (rest) | hand | 37 | 51 | 60 | 38 | 15 |
| reason line | reading | 22 | 31 | 36 | 16 (no descender in the words) | 28 |
| text block | reading | 22 | 31 | 36 | 21 | 8, 44 (36 apart) |
| small capitals sample | small_caps | 22 | 31 | - | capitals 16 | - |

## Large (sheet-large.png)

| Sample | Set in | Font px | Face body | Lines apart | Ink, top to bottom | Ink line tops |
|---|---|---|---|---|---|---|
| title | title | 55 | 76 | 84 | 43 | 21 |
| label | hand | 37 | 51 | 60 | 38 | 15 |
| choice (rest) | hand | 37 | 51 | 60 | 38 | 15 |
| reason line | reading | 33 | 46 | 54 | 25 | 24 |
| text block | reading | 33 | 46 | 54 | 33 | 11, 65 (54 apart) |
| small capitals sample | small_caps | 22 | 31 | - | capitals 16 | - |

## Largest (sheet-largest.png)

| Sample | Set in | Font px | Face body | Lines apart | Ink, top to bottom | Ink line tops |
|---|---|---|---|---|---|---|
| title | title | 55 | 76 | 84 | 43 | 21 |
| label | hand | 37 | 51 | 60 | 38 | 15 |
| choice (rest) | hand | 37 | 51 | 60 | 38 | 15 |
| reason line | reading | 44 | 61 | 72 | 33 | 20 |
| text block | reading | 44 | 61 | 72 | 43 | 15, 87, 159 (72 apart) |
| small capitals sample | small_caps | 22 | 31 | - | capitals 16 | - |

## Plain lettering on, Standard (sheet-plain.png)

| Sample | Set in | Font px | Face body | Lines apart | Ink, top to bottom | Ink line tops |
|---|---|---|---|---|---|---|
| title | title | 55 | 76 | 84 | 43 | 21 |
| label | reading | 33 | 46 | 54 | 33 | 18 |
| choice (rest) | reading | 33 | 46 | 54 | 33 | 18 |
| reason line | reading | 22 | 31 | 36 | 16 | 28 |
| text block | reading | 22 | 31 | 36 | 21 | 8, 44 |

## Against AC-47 and AC-65 (each to within 2)

- Reading body 30, 45, 60: **met by the face body** (31, 46, 61); **not met by the ink** (21, 33, 43).
- Reading lines 36, 54, 72 apart: **met** on the picture (ink line tops 36, 54, 72 apart).
- Hand body 51 with lines 60 apart at all sizes: face body 51, lines 60, **met**; ink 38.
- Title body 75 at all sizes: face body 76, **met**; ink 43.
- No small capital under 18 px: **not met**. Capitals measure 16 px on the stand-in face at the ruled
  small-capital size (10 units, 22 px font). The sample is drawn by the capture at the kit's own
  small-capital size; no kit piece letters small capitals on the sheet yet.
- Plain lettering: labels and choices in the reading face at a face body of 46 (45 asked), **met**;
  the reason line upright (italic is not built), **met**; the title face unchanged, **met**.

## What reads badly (looked at)

- The stand-in face is one face for all voices, so plain lettering is only a size change (51 to 46
  px face body): a player cannot see the swap until real hand and reading faces ship.
- At Standard the text block's line runs about 135 characters across 520 units (to x 1710), far
  over formula 8's block width; long lines are tiring to read. The sheet's block is wider than
  `block_w_max` allows; story 014 / formula 8 should set the width.
- The text block's last line is a single "it." at Standard and Largest (a widow).
- The reading face at Standard (31 px face body, 21 px of ink) looks small beside the hand (51 px),
  and much of the face body is the face's internal leading, not letters.
- The reason line starts 6 px left of the other words (its look row has no margins).
- Small capitals at 16 px of capital height look about the size of the reading face's lower case.
