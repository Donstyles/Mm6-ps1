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

## Round 2 (2026-12-14)

Reviewer: art-director. Stills re-taken 2026-12-13T21:45:42 (`stamp.txt`): Godot 4.7.2-stable, gl_compatibility, llvmpipe (LLVM 20.1.2). Same fixture air as round 1, one curve: near curve to the 0.60 knee at 224.1 m, even climb to 0.92 at `haze_end` 5,500 m.

**How this round was read.** Each still was viewed at 960 by 540. No pixel was measured: this review again had no shell. Every figure below is the builder's, from the story's rework notes (picture suite PASS, 33 checks, llvmpipe), or worked from them here. The visual reads agree with those figures; they do not replace them.

### What was asked, and what was built

| Round 1 change | Built (builder's report) | Read |
|---|---|---|
| One curve in `env_haze.gdshaderinc` and `HazeFormulas` | `haze_amount(dist)` is the one curve; `far_haze_amount` removed; twin `HazeFormulas.haze_amount` | Met |
| Every world shader gets the haze end | `haze_end` is a global, 0 until a place is held, written by the bridge from `HazeFormulas.haze_end` | Met |
| Far shader on the same air | `spatial_env_far` calls `apply_haze`; its own `haze_end` uniform removed | Met |
| Checks to the table within 0.005 | Unit test asserts the round 1 table (5.5 km and 8 km at 0.920; the ceiling at `haze_most` 0.97 and 1.0) | Met |
| A 350 m pair check, at most 3 percent | New picture check; a deliberate second air at `dist * 0.25` fails it | Met |
| All four stills re-taken | Re-taken, stamped | Met |
| (follow-on) world checks past the knee | Story 014 suite gains check 3b for the climbing branch (h at 300 m 0.612 against 0.611, its own air, knee at 115.9 m); its signed stills show the unchanged no-climb branch | Met |

### The stills

| Still | Read |
|---|---|
| `one_form_both_pictures.png` | The two squares are one grey against the lilac sky; nothing tells the world picture from the far picture. Builder: 163 168 169.8 in both, difference 0. AC 1 met. |
| `layers_haze_most_92.png` | The 2 km layer is the darkest band; the 3.5 km band above it is clearly paler; the 5 km profile is paler again; the 5.3 km crest reads by its outline more than its value, faint against the sky, which is the dissolve the art bible asks of the last land layer. The pale stone landmark stands clear of its 2 km layer. Nothing reaches the sky's value. |
| `layers_haze_most_97.png` | Identical to the 0.92 still: the 92 percent ceiling holds. |
| `near_350m_source_beside_far_form.png` | The two keeps are one value and one silhouette; the source shows its fine texture, the far form its flat mean. They read as one keep in one air. Round 1's fault (a dark far form beside a pale source) is gone. Builder: 0.6462 against 0.6466. AC 4 signed. |

### The figures against the rules

| Check | Measured (builder) | Rule | Result |
|---|---|---|---|
| One form, two pictures | difference 0 | within 1 percent | Pass |
| Layer haze 2 / 3.5 / 5 / 5.3 km | 0.7075 / 0.7995 / 0.8900 / 0.9132 | the curve at the pixel's distance, 0.7077 / 0.7991 / 0.8916 / 0.9123, within 0.005 | Pass (largest gap 0.0016). The 5.3 km pixels sit at 5,374 m, hence 0.913 rather than the table's 0.908 |
| Ceiling | holds at 0.92 with `haze_most` 0.97 | never past 92 percent | Pass |
| Reaches the top at the far end | unit test: 0.920 at 5,500 m, held at 8,000 m | AC 2 | Pass (a curve property; no layer in the still stands at 5.5 km) |
| Steps 2 to 3.5, 3.5 to 5 km | 5.7, 5.6 percent | at least 3 percent beyond the first three layers | Pass |
| Step 5 to 5.3 km | 1.5 percent | see the ruling below | Pass as the last land layer |
| Landmark from its layer | 14.3 percent | at least 10 percent | Pass |
| Last land layer from the sky | 5.4 percent | within 10 percent | Pass |
| 350 m pair | 0.6462 against 0.6466 (about 0.04 percent) | within 3 percent | Pass |

The measured steps differ from round 1's worked 3.3, 3.2 and 0.7 percent only because the fixture's land is darker (lead ruling 1, rework). Steps divided by haze share give an effective colour-to-haze gap of about 62 percent for all three (5.7 / 0.092, 5.6 / 0.0905, 1.5 / 0.0232), against about 36 percent on the old colours: the three steps scale together, so the curve is doing exactly what the table says. The fixture's colours are a fixture's; story 071 owns the game's, and round 1's landmark rule for it stands (a landmark's value gap from its land of at least 10 percent divided by `1 - h` at its distance).

### Ruling: the 1.5 percent last step

The art bible's rule is "each far layer paler" (Section 2), with a 3 percent floor beyond the first three layers, and a separate rule that the last land layer sits within 10 percent of the sky so the land dissolves into it. The 5.3 km layer is the last land layer here, and it is paler than the 5 km layer: the "paler" rule is met. The 3 percent floor does not bind it, for two reasons.

1. It cannot. With the far end at 5.5 km, the ceiling leaves 0.92 minus 0.89, so 0.03 of haze share, to climb past 5 km. At this fixture's 62 percent gap the largest step any layer past 5 km can take is about 1.9 percent of the value range; on the old lighter land, about 1.1. No land colour short of black reaches 3 percent there. Raising the ceiling to buy the step would break the ceiling rule, which protects landmarks (Principle 2); the ceiling wins.
2. It should not. The last land layer's job is to dissolve into the sky (5.4 percent from it here), and it is told apart by its outline, which the art bible already names as how layers beyond the first three read. A 3 percent step at the last layer would pull it away from the sky and work against the horizon rule.

So the last land layer is ruled by the horizon rule: strictly paler than the layer in front, told by its outline, within 10 percent of the sky. Every layer before it keeps the 3 percent floor. Guidance for layouts (story 071, the level designers): a view that wants a 3 percent step at every layer before the last spaces those layers at least about 800 m apart past the knee (0.048 of haze share at about 62 percent gap, on a climb of 0.32 over 5,276 m), and puts its last land layer in the final stretch before the far end.

Art bible follow-up (not made in this round; the write guard flagged an art bible edit from this subagent as outside its exception, so it goes to the owner): add to Section 2's depth-view bullet, after "told apart mostly by its outline": "The last land layer is the exception: the horizon rule below governs it, not the 3 percent step. Near the far end the 92 percent ceiling leaves little haze to climb, so it need only be paler than the layer in front, told apart by its outline, and within 10 percent of the sky." This sign-off does not depend on that edit: round 1 already ruled the last layer by its distance from the sky.

### Still open, not this story's

- Real far forms, source exteriors and their colours: place pipeline story 071; the landmark rule above applies to them.
- The first fog-place story owes the manifest mark and the `HazeFormulas.haze_end` argument that returns 0 (lead ruling 2, rework).
- The Mobile and Forward+ runs are advisory and passed (builder); llvmpipe is the only renderer seen in these stills.

SIGNED OFF: art-director, 2026-12-14
