# Story 035 evidence: far forms in one air

Story: `production/epics/period-rendering/story-035-far-shader-one-air.md` (In Review)
Reviewer: art-director, 2026-12-14
Stills: this folder, written 2026-12-13T21:31:57 (`stamp.txt`): Godot 4.7.2-stable, gl_compatibility, llvmpipe.
Fixture air: haze reach 250 m, curve 0.80, far tone (0.8, 0.78, 0.86), far end (`far_far`) 5,500 m, `view_far` 2,000 m.

## How the stills were read

Each still was viewed at 960 by 540. No pixel was measured here: this review had no shell, so Pillow could not be run. Every figure below is either the builder's measured figure from the story's Completion Notes or worked from the shader's formula; the visual reads agree with the measured figures.

## The stills

| Still | What it shows | Read |
|---|---|---|
| `one_form_both_pictures.png` | One far form at 1,500 m, world picture left, far picture right | The two squares are one grey (builder: 153 160 157 in both, difference 0). AC 1 met as built. |
| `layers_haze_most_92.png` | Land layers at 2, 3.5, 5 and 5.3 km, a dark landmark at 2 km, sky to the right | The front layer is clearly darker; the 3.5 km layer is paler; the 5 km profile is faintly told from it; the 5.3 km layer dissolves into the sky. The landmark reads. |
| `layers_haze_most_97.png` | The same with `haze_most` 0.97 | Identical to the 0.92 still: the 92 percent ceiling holds. |
| `near_350m_source_beside_far_form.png` | A keep at 350 m: source exterior left, far form right | The far form is a dark brown grey beside a pale lilac source: it reads as a nearer, clearer thing, not the same keep in the same air. Builder: 0.690 against 0.506, a gap of 18.3 percent of the value range. The outlines match; the fault is the air, not the silhouette. |

## Choice 1: the far haze curve

**Not kept.** The built curve is a second air. At one distance a far form and the held place's own ground take different haze: at 2 km the far form takes 67 percent while the held place's ground at the edge of its `view_far` is already at the 92 percent ceiling. A far place therefore reads nearer than the held place's own edge, which inverts the depth cue the layers exist to give (art bible Section 2: each far layer paler than the one before), and when the party walks into that place it changes curve and its whole air jumps from about 67 to 92 percent. The 350 m pair is the same fault seen close up. The art bible's old figures (88 to 92 percent from 1.5 km) fail the other way: they leave the 3.5 and 5 km layers under one step in 255 apart. Both are replaced by one curve, used by every surface in both pictures.

**The curve (one function for the world and the far forms):**

- `top = min(haze_most, 0.92)`; `knee = min(0.60, top)`.
- Near curve, unchanged: `w(d) = 1 - exp(-(d / haze_reach)^haze_curve)`.
- Knee distance: `d_k = haze_reach * (-ln(1 - knee))^(1 / haze_curve)`.
- `h(d) = w(d)` for `d <= d_k`.
- `h(d) = knee + (top - knee) * (d - d_k) / (end - d_k)` for `d_k < d < end`, where `end` is `far_far`, else `view_far`, else the knob (lead ruling 2).
- `h(d) = top` for `d >= end`.
- If `knee == top` or `end <= d_k`: `h(d) = min(w(d), top)` (no climb).
- A fog place (art bible Section 2, 50 percent at 15 to 25 m) keeps `min(w(d), haze_most)` with no climb. No fog place exists in the code today; the story that adds the first one marks its air.

**The fixture's figures** (`d_k` = 224.1 m):

| Distance | Built far curve | New curve | Held place's ground now |
|---|---|---|---|
| 350 m | 0.243 | 0.608 | 0.730 |
| 400 m | | 0.611 | 0.767 |
| 1.5 km | 0.591 | 0.677 | 0.920 (capped) |
| 2 km | 0.675 | 0.708 | 0.920 (capped) |
| 3.5 km | 0.828 | 0.799 | |
| 5 km | 0.905 | 0.890 | |
| 5.3 km | 0.916 | 0.908 | |
| 5.5 km and on | 0.920 | 0.920 | |

Expected value steps with the fixture's layer colours (effective colour-to-haze gap about 36 percent of the range, from the builder's 5.6 and 2.8 percent steps): 2 to 3.5 km about 3.3 percent, 3.5 to 5 km about 3.2 percent (the art bible's 3 percent rule beyond the first three layers is met by haze alone), 5 to 5.3 km about 0.7 percent (the last land layer, ruled by its 10 percent from the sky, about 3.2 percent expected). Landmark at 2 km: about 10.1 percent from its layer (11.3 times 0.292 over 0.327). That passes by a hair: story 071's landmark colours need a value gap from their land of at least 10 percent divided by `(1 - h)` at their distance, 34 percent at 2 km.

The art bible's Section 2 table and a new "One air, one curve" paragraph were amended to this on 2026-12-14 (Far row 60 to 70 percent; Very far row rising evenly to 92 percent at the far end). The cost is stated there: the held place's ground past about 225 m is clearer than before. The change reaches the world picture's `haze_amount()` and its twin, so ADR-0002's haze curve needs the same amendment (the technical director's), and any world-picture check that asserts the old curve past the knee follows.

## Choice 2: the near-form pair

**Not signed as built; the fix is the one curve above.** No minimum distance and no near blend: both would keep two airs and move the seam rather than remove it, and a blend would make a form's value change as the party walks toward it. Under the one curve the far form at 350 m and its source exterior both take 0.608, so the only gap left is the far form's texture mean against the textured source. That gap must be within 3 percent of the value range (the smallest layer step the art bible allows), measured in the re-taken pair still. The silhouettes already match; the grid needs no change.

## Builder's other readings

Lead rulings 2 to 7 stand. The haze colour as `haze_tone(dist)` is right for one air. No height term until the art bible adopts one.

NOT SIGNED: replace `far_haze_amount` and the world's `haze_amount` (env_haze.gdshaderinc and their HazeFormulas twins) with the one curve in this file (near curve to a 0.60 knee, then an even climb to min(haze_most, 0.92) at far_far, held beyond; fog places keep the near curve to haze_most), give every world shader the haze end the bridge already computes, update the unit, integration and picture checks to the fixture figures in the table above (within 0.005 haze), add a picture check that the 350 m far form and its source exterior differ by at most 3 percent of the value range, and re-take all four stills into this folder for a fresh art-director review.
