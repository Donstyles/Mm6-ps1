# ADR-0002 amendment 2026-12-14: one air, one haze curve

**Amends:** ADR-0002 (`docs/architecture/adr-0002-rendering-path.md`), Decision 9, "Nothing else of
the engine's lighting is used": the haze curve and its worked example (the look test's figures
reaching their most at about 293 m); Key Interfaces, `env_haze.gdshaderinc`, the haze figures and
"The haze colour"; Implementation Guidelines, "Haze and the sky"; the amendment of 2026-12-14
(third), bullet "Decision 9, the sky and `view_far`", its far-form haze curve.
**Ruled by:** `art-director`, 2026-12-14, on period-rendering story 035 ("one air"), with the lead's
ruling 2 on that story (the far end of the reach). Recorded by `technical-director` (the owner
auto-approves).
**In effect:** from 2026-12-14. Where ADR-0002's lines differ, this amendment governs. ADR-0002's
Status is not changed by this file; ADR-0002's Status links it.

## Before

Two curves. The world picture took `h = min(w(d), haze_most)` with
`w(d) = 1 - exp(-(d / haze_reach)^haze_curve)`, so the held place's ground reached `haze_most`
within a few hundred metres (Decision 9's example: about 293 m at the look test's figures). The far
forms of ADR-0020 Decision 4 took the same shape with its reach stretched so it reached
`min(haze_most, 0.92)` at the far end of the reach (`far_haze_amount` in
`env_haze.gdshaderinc`, its twin `HazeFormulas.far_haze_amount`, and a material uniform `haze_end`
on the far shader set through `FarPicture.set_haze_end`).

## Finding

Period-rendering story 035's stills (`production/qa/evidence/period-rendering-story-035-far-forms-one-air/`,
`stamp.txt` 2026-12-13T21:31:57, Godot 4.7.2, gl_compatibility, llvmpipe; fixture: reach 250 m,
curve 0.80, `far_far` 5,500 m, `view_far` 2,000 m). `art-director` refused to sign
(`evidence.md`, Choice 1 and Choice 2):

- At 2 km a far form took 67 percent haze while the held place's own ground at its `view_far` edge
  was already at the 92 percent ceiling. A far place read nearer than the held place's edge, which
  inverts the depth cue, and its whole air would jump from about 67 to 92 percent when the party
  walks into it.
- A far form at 350 m read 18.3 percent of the value range darker than its source exterior beside
  it (0.506 against 0.690): the same keep in two airs.
- The art bible's old figures (88 to 92 percent from 1.5 km) fail the other way: layers at 3.5 and
  5 km under one step in 255 apart.

The art bible's Section 2 table and its new paragraph "One air, one curve" were amended to the curve
below on 2026-12-14.

## Decision (the art director's ruling)

**Every surface at one distance takes the same haze, in the world picture and the far picture
alike.** There is one curve, one function and one GDScript twin.

**The curve.** With `d` the true distance from the eye in metres:

- `w(d) = 1 - exp(-(d / haze_reach)^haze_curve)` (the near curve, unchanged).
- `top = min(haze_most, 0.92)`; `knee = min(0.60, top)`.
- `d_k = haze_reach * (-ln(1 - knee))^(1 / haze_curve)` (where the near curve reaches the knee).
- `end` = the haze end (below).
- `h(d) = w(d)` for `d <= d_k`.
- `h(d) = knee + (top - knee) * (d - d_k) / (end - d_k)` for `d_k < d < end`.
- `h(d) = top` for `d >= end`.
- If `knee == top` (`haze_most` at or below 0.60) or `end <= d_k`: `h(d) = min(w(d), top)`, no climb.
- **A fog place** (and no place held): `h(d) = min(w(d), haze_most)`, no climb and no 0.92 ceiling.

The curve is continuous at `d_k` (both sides give `knee`) and never falls with distance. 0.60 (the
top of the art bible's Middle row) and 0.92 (the ceiling) are the art bible's figures, fixed in code
as `HAZE_KNEE` and `HAZE_CEILING` in both twins, not tuning knobs; they change only with the art
bible. `haze_most` above 0.92 has no effect in an open-air place.

**The fixture's figures** (`d_k` = 224.1 m), worked from the formula; the unit and picture checks
hold the twins and the shader to them within 0.005:

| Distance | h |
|---|---|
| 350 m | 0.608 |
| 400 m | 0.611 |
| 1.5 km | 0.677 |
| 2 km | 0.708 |
| 3.5 km | 0.799 |
| 5 km | 0.890 |
| 5.3 km | 0.908 |
| 5.5 km and on | 0.920 |

**Who computes the haze end: the render bridge.** `end` is the global shader value `haze_end`, a
seventh haze figure beside `haze_reach`, `haze_curve`, `haze_most`, `haze_tone_span`,
`haze_near_rgb` and `haze_far_rgb`:

- `RenderBridge._add_globals` adds it at **0** at Boot (with `haze_most` 0 the haze is 0 on every
  branch).
- In the `present` after `place_loaded`, `_write_manifest_globals` writes it once from
  `HazeFormulas.haze_end(manifest.far_far, manifest.view_far, view_knobs.view_far)`: the place's
  `far_far` when it has a far picture (ADR-0020 Decision 4: the far camera's far, 110 percent of the
  farthest far-picture form's distance, baked into the manifest), else its baked `view_far`
  (ADR-0020 Decision 4: the longest step-3 ray plus 5 percent), else the view knob's `view_far`
  (ADR-0017). It is written in every place, whether or not a far picture exists.
- It is a global, never a material's own copy (Implementation Guidelines). `FarPicture.set_haze_end`
  and the far shader's `uniform float haze_end` are removed. A global shader value is the
  `RenderingServer`'s, so the far picture's own `World3D` reads the same value as the world picture.

**One function.** `env_haze.gdshaderinc`'s `float haze_amount(float dist)` is the curve above,
reading the seven globals. `far_haze_amount` is removed. `apply_haze` and `apply_haze_room` call
`haze_amount`, so every grounded, mover, figure, card and plain world shader takes the curve with
no edit, and an added surface's `(1 - h)` uses the same `h`. The plain far shader
(`spatial_env_far.gdshader`) calls `apply_haze(COLOR.rgb, length(VERTEX), h)`, so a far form in
either picture takes the same `h` as the held place's ground at that distance. Its GDScript twin
is `HazeFormulas.haze_amount(dist, reach, curve, most, end)` (with `HazeFormulas.knee_distance` and
`HazeFormulas.haze_end`); `far_haze_amount` and `far_haze_end` are renamed away. No other copy of
the curve may exist in a shader or in GDScript; a test that needs `h` calls the twin.

**How a fog place marks its air.** A fog place (art bible Section 2: 50 percent at 15 to 25 m,
nearly whole by 60 m) is marked by **`haze_end` 0**: the bridge writes 0 instead of the reach's end
for a place whose manifest marks its air as fog, and `haze_amount` then gives
`min(w(d), haze_most)`. No other global, define or shader variant carries the mark. Haze distance
figures stay one set a place (Decision 9), so the mark is a place's, not a room's. No fog place
exists today. **Owed to the first story that adds a fog place:** the manifest field that carries
the mark (on ADR-0001's `HazeFigures`, with an ADR-0001 amendment naming it), its bake from the
place's layout, the extra argument to `HazeFormulas.haze_end` that returns 0 for it, an integration
test that a fog place's `haze_end` is 0, and a picture check of its curve. Until then a place whose
`haze_most` exceeds 0.92 is either a fog place not yet marked or an error; the bake should warn
(place pipeline, owed with the same story).

## `HAZE_FROM_UNIFORM`: the third haze colour branch (story 024)

Owed from period-rendering story 024, lead ruling 2. `env_haze.gdshaderinc` takes a surface's
room haze colour (Decision 7) in one of three ways, chosen by a define before the include:

- `HAZE_FROM_VERTEX`: the bake's colour in `CUSTOM0.gba`, handed on in a varying; world meshes.
- `HAZE_FROM_INSTANCE`: `instance uniform vec3 haze_colour`; movers, figures, travelling parts and
  cards under `instance_uniform_max`.
- `HAZE_FROM_UNIFORM`: an ordinary `uniform vec3 haze_colour` on a duplicated material, for a card
  past `instance_uniform_max`. `duplicate()` keeps a shader whose instance uniforms
  `set_shader_parameter` cannot reach (story 024, lead ruling 1), so a card past the cap swaps in its
  kind's own-values shader (`spatial_fx_card_mix_own.gdshader`, `spatial_fx_card_add_own.gdshader`),
  which defines `HAZE_FROM_UNIFORM` where it takes a haze colour and holds `fade` (and the
  see-through card's `baked_light`) as ordinary uniforms.

With none defined only the place's tone (`apply_haze`) is available. The choice of branch changes
only where the colour comes from; `h` is `haze_amount` in all three. Validation Criterion 7
("nothing compiles in a play frame") reads the warm-up's "each card kind" as both forms of each
card kind, the instance form and the own-values form; whether the warm-up's list does so today is
not checked here and is owed to Combat presentation's card story.

## Cost at run time

`haze_amount` gains, per fragment, one `log`, one `pow` and a few compares and a divide over the
old `min(w, haze_most)`: about 10 ALU on the include's "about 40". `d_k` depends only on globals and
could be handed as a global by the bridge if a measurement asks; it is not, to keep one function.
The bridge writes one more float once a place. Not timed; no frame-time figure is claimed and
ADR-0013's budget is not changed by this file.

## What this supersedes in ADR-0002

- **Decision 9**: "Haze is the shaders' own (the look test's `env_haze`)" stands for where haze is
  applied; its curve is replaced by the one curve above. The worked example ("the haze reaches its
  most at about 293 m ... a surface cut at 1000 m would still show 7 in 100 of itself") is replaced:
  at the look test's figures (125 m, 1.15, 0.93) and the knob's `view_far` 1,000 m as the end, the
  knee falls at 115.8 m, `h` is 0.664 at 293 m, and a surface at 1,000 m takes 0.92, showing 8 in 100
  of itself. "A place's haze figures are global shader values" now counts seven, `haze_end` among
  them.
- **Amendment 2026-12-14 (third), "Decision 9, the sky and `view_far`"**: "Far forms use one plain
  far shader on the held place's haze colour and this record's own haze curve, by true distance,
  reaching `haze_most` at the far end of the reach (not at 1.5 km) and never past 92 percent" is
  replaced by: far forms use one plain far shader on the held place's haze tone (`haze_tone(dist)`,
  story 035 lead ruling 2) and the one curve, by true distance. Its Validation 1 additions stand,
  with the 350 m check below.
- **Key Interfaces, `env_haze.gdshaderinc`**: "the haze, as in the look test" is read as the one
  curve; the haze figures list gains `haze_end`, written by the bridge and not taken from ADR-0001's
  `HazeFigures`. "The haze colour" gains `HAZE_FROM_UNIFORM` as above.
- **Implementation Guidelines, "Haze and the sky"**: "Every shader drawn into the world picture, the
  sky's excepted, must apply `env_haze`" extends to the far picture's far forms, and every haze share
  comes from `haze_amount`.

## Consequences

- **One air by construction.** A far form and the held place's ground at one distance take one `h`;
  walking into a place seen across a fold does not change its air. The layers at 2, 3.5 and 5 km step
  about 3 percent of the value range paler each at the fixture.
- **The held place's ground past the knee is clearer than before** (the cost the art bible states).
  At the fixture: 0.608 at 350 m where it was 0.730, and 0.708 at 2 km where it was 0.92. At the look
  test's figures: 0.664 at 293 m where it was 0.93. Validation Criterion 9 ("the same look" beside
  the look test) will show it in a view deeper than about 116 m; the look test used the old curve,
  so that difference is this ruling, not a fault.
- **A short reach climbs steeply.** In a place with no far picture the climb ends at `view_far`
  (at least 300 m), so with a far knee the climb can be steeper than the near curve and the place's
  edge reads at 92 percent. As ruled (lead ruling 2); `art-director` judges it on the first small
  open-air place.
- **The 0.92 ceiling now holds in the world picture too**, for every open-air place.
- **Checks that assert the old world curve past the knee change**, at the fixture figures within
  0.005. Story 014's picture check of `h` 0.93 at 300 m runs with `haze_end` 0 (the global's Boot
  value), so it now tests the fog branch; the climb is tested by story 035's unit, integration and
  picture checks.
- **A fog place cannot ship before its mark.** Without it, a fog place's haze would be capped at
  0.92 and climb slowly to its `view_far`, which the art bible forbids.

## Validation

We will know this was right if:

1. `tests/unit/render/render_far_haze_test.gd` holds `HazeFormulas.haze_amount` to the table above
   within 0.005, with `haze_most` 0.97 giving the same figures as 0.92, `haze_end` 0 giving
   `min(w, haze_most)`, and `haze_most` at or below 0.60 giving no climb;
2. the integration checks show `haze_end` added at 0, written once in the place's frame as `far_far`,
   else `view_far`, else the knob's, and no material carrying a `haze_end` of its own;
3. story 035's retaken picture suite shows a form at one distance the same value in both pictures
   (within 1 percent), each layer's `h` within 0.005 of the twin, the 350 m far form within 3 percent
   of the value range of its source exterior, and `art-director` signs the four retaken stills;
4. the first fog place ships with its mark and a picture check showing 50 percent at 15 to 25 m and
   no ceiling at 0.92.
