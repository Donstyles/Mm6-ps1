# Story 087: The gate court's stair and paving read worn by feet and weather, not geometric, and still walk and measure as before

> **Epic**: Place pipeline
> **Status**: Done (2026-12-14; art director and game designer signed, lead rulings 58 to 60)
> **Layer**: Foundation (`tools/place/builder/`, `tools/place/data/`, `tools/places/gate_court/`)
> **Type**: Visual/Feel
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (built; verification and evidence in Builder notes; technical director rulings 13 to 24 after verification)

## Context

On movement story 017's walk (`production/qa/evidence/party-movement-story-017-gate-court-walk/evidence.md`, art director's sign-off), the art director signed the frames but noted, for the gate court's owner: "the stair is true boxes with dead-straight, dead-level edges and the court paving reads as a plane, against Section 3 'Crude, not geometric' (no built form exactly level; ground is never a plane); how far a tread may go out of true is a trade-off with walking and goes to level design". Frames `ac2-04-walking-court.png`, `ac2-06-mid-stair.png`, `ac2-07-turned-on-stair.png` and `ac2-09-landing-dip.png` show it. This story is that trade-off, decided in builder calls and data, so every place gets it.

**What the art bible asks** (`design/art/art-bible.md`, Section 3, Shape Language):

- "No built form is exactly vertical or level." (Two families)
- "Ground rolls. It is never a plane." (Crude, not geometric)
- "No long edge is dead straight and no wall top is dead level." (Crude, not geometric)
- "only a real corner (a quoin, a step, a cut beam) shows as an edge." (Crude, not geometric)
- "When a shape could be cleaner or more worn, this says choose worn, so long as its outline still reads." (Design test)
- "When a growth state could be shown in texture or in outline, this says choose outline." (Environment geometry)
- "Tilt costs no triangles, so the rule suits the period budget." (Two families)
- The growth-state table: Kept is "Square corners, bare flat ground, cut ends" with "straight props and patches added"; Yielding has "corners capped and rounded; joints opened".

**What makes the stair and the paving read geometric today** (read from `tools/places/gate_court/place.gd` and `tools/place/builder/place_builder.gd`):

1. **The stair is 14 true boxes.** `_stair` calls `box(..., true, 0.0)`: a `warp_amount` of 0, so every tread is dead level, every riser dead plumb, every nosing a ruled line parallel to the next, at an exactly even 0.30 m rise and 0.50 m going. Frame 06 shows four nosings as four parallel straight lines; the open side is a perfect sawtooth. This breaks "No built form is exactly vertical or level" and the even interval is the drafted look the "Two families" text rules out.
2. **The wall behind the stair is held true for it.** `_flat_bend` fades the rampart's warp to nothing along the stair's run (`smoothstep(0.0, BEND_CLEAR, along)`) so the treads meet a true face. The one straight stretch of wall in the court is the one the stair stands on, so stair and wall read together as one drafted block.
3. **The paving is one plane.** `_paving` lays 1 m quads at exactly y 0 with no warp, no joints, no courses. Frame 04 shows a plane whose only change is baked light. "Ground rolls. It is never a plane." The look test's cure ("slow noise that moves every solid vertex by up to about a third of a metre") was applied to walls only, because a floor moved by 0.34 m breaks the world's measure.
4. **Every arris is crisp and every corner clean.** Box edges meet at exactly 90 degrees; nothing gathers where paving meets wall or where tread meets riser. The only edges that should show crisply are "a real corner (a quoin, a step, a cut beam)".
5. **Texture cannot carry it.** The tile on a plane is still a plane; the art bible says outline first.

**What the stair must keep** (movement story 016's world-measure check, `tools/place/checks/world_measure_check.gd`, with Movement's knobs in `assets/data/movement/movement_tuning.json` and the check's own in `tools/place/data/place_measure_knobs.json`): `step_height` 0.4 m (a riser over it is listed), `max_slope` 40 degrees (a face walkable by ADR-0010 Decision 6, normal y above 0.5, but steeper than 40 degrees that touches reached ground is listed), passages 1.0 by 2.0 m, `body_radius` 0.4 m. Navigation's `agent_max_climb` is 0.375 m for every size class (`tools/place/data/place_nav_knobs.json`), so a riser over that splits creature navigation on the stair. ADR-0010 lists the up cast that starts inside a stair nose as not covered (world-queries story 036), so no riser may overhang the tread below.

**ADR Governing Implementation**: ADR-0001 (places are made by the pipeline: builder calls, seeded chance, the bake's checks and Amendment 2026-12-14 (d)'s bake-time figure); ADR-0010 (collision, the walker, Decision 6's walkable faces); ADR-0013 and ADR-0020 Decision 8 (the counts a place must stay inside).
**ADR status check**: ADR-0001 Accepted (EPIC lead ruling 1); ADR-0010, ADR-0013, ADR-0020 Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM. No new engine API: builder geometry, a JSON knob file and the existing bake. The walker on Jolt is the behaviour at risk, and is covered by reruns, not new code.

**Control Manifest Rules (Foundation, places)**:
- Required: chance comes from `seed_for` only; the same sources bake to the same data. (ADR-0001 Guidelines)
- Required: bake-only figures live in `tools/place/data/`, never `assets/data/`. (EPIC lead ruling 15)
- Required: the bake never writes a layout; baked output in `assets/baked/` is never edited by hand. (ADR-0001 D1, D10)

---

## The changes

Every change is a builder call or a figure in data. The gate court is the first place to use them; any place script gets the same wear by calling the same builder calls. No hand-placed prop, no per-place geometry tweak.

### A. A worn stair: new builder call `stair()`

`PlaceBuilder.stair(shader, name, foot, along, rise, steps, going, width, against)` builds a flight from its foot mark, rising `rise` over `steps` risers along `along`. It replaces gate court's `_stair` and its 14 boxes. Seeded by `seed_for(name)`.

1. **Risers vary, inside the measure.** Each riser is the mean rise plus seeded noise of up to `riser_spread`, then all are scaled so they sum to exactly `rise` and the top tread meets its walkway. The builder refuses a flight whose largest riser would be over the lesser of Movement's `step_height` and the smallest class's `agent_max_climb`, less `riser_margin`. Gate court: mean 0.30 m, spread 0.03 m, so 0.27 to 0.33 m, under the 0.345 m the margin allows.
2. **Goings vary, the run does not.** Each tread's depth is the mean plus noise of up to `going_spread`, scaled so the flight's run is unchanged (gate court's `_stair_x` and the walk's waypoints stay where they are) and no tread is shallower than `going_min`.
3. **No tread is level.** Each tread top tilts by up to `tread_tilt_max_deg` (seeded, along and across) and is dished by up to `tread_dish` in the walking line, so it holds a little water in the picture's light.
4. **Worn lips.** Each nosing is worn down by up to `lip_wear_depth`, deepest along the walking line (a band `lip_wear_band` of the width, centred) and fading to the square arris at both ends, over `lip_wear_back` back from the front. The lip is a real bevel in the mesh, not a texture: it breaks the ruled nosing line in frame 06.
5. **Risers lean back, never forward.** Each riser face leans back from plumb by `riser_batter_deg` plus seeded noise, and its line wanders by `warp` with no upward share (the builder's `_warp_flat`). A riser never overhangs the tread below (the up cast in a nose is not covered by the walker).
6. **The flight leans against its wall.** The tread backs run `back_tuck` into the wall named by `against`, deeper than that wall's warp, so the wall no longer has to be held true behind the stair: gate court's `_flat_bend` drops its fade along the stair, and the rampart's wander shows along the whole flight. The open side is one battered face (`side_batter_deg`, leaning toward the wall) whose line wanders by `_warp_flat`, not a sawtooth of box ends: the flight reads as a mass built up against the rampart.
7. **Chipped arrises.** On the open side's arrises and the nosings' ends (never in the walking band), seeded chips of `chip_depth` and `chip_length` at `chip_share` of arris length. A chip's faces are steeper than 60 degrees, so they are wall to the walker and the check, never a steep walkable face.

### B. Settled and broken paving: new builder call `paving()`

`PlaceBuilder.paving(shader, name, area, holes, contacts)` lays a floor over a rectangle (or rectangles) less `holes`, with `contacts` the wall feet and thresholds it must meet. It replaces gate court's `_paving` quads. Seeded by `seed_for(name)`.

1. **Slabs in courses.** Courses of seeded width (`course_min` to `course_max`), each cut into slabs of seeded length (`slab_min` to `slab_max`), joints staggered course to course. No two neighbours repeat a size.
2. **The floor rolls.** A slow wave of `floor_roll` at `floor_roll_scale` per metre under the whole floor, so the court is never a plane at any distance.
3. **Slabs settle.** Each slab's corners move up or down by up to `slab_settle`, its top tilting by at most `slab_tilt_max_deg`. Where two slabs meet, the edge between them may stand proud by at most `slab_lip_max` (a small step the walker takes as a step).
4. **Joints are cut.** Every joint is a shallow V of `joint_width` and `joint_depth`, its faces under `wear_slope_max_deg`, so the court shows its courses as lines of shade in the baked light.
5. **Sunk and broken stones.** A seeded `sunk_share` of slabs sink by up to `sunk_depth`; a seeded `broken_share` split along a seeded crack, the two halves settled apart by up to `broken_offset`. Under the Kept row (below) a broken slab may instead be a **patch**: a squarer, level, unworn slab set slightly proud (`patch_proud`), the art bible's "patches added" for a place that is held.
6. **The contacts stay where story 018 put them.** Within `contact_fade` of every wall foot and threshold the roll, settle and sinking fade to the contact's height, so the walls' `FOOT_ROW` (0.12 m) stays in the open, the paving still runs `UNDER_WALL` under the walls with no slit, and the gate passage's floor meets the court flush.

### C. Dirt in corners: new builder call `corner_dirt()`

`PlaceBuilder.corner_dirt(name, line, side)` lays a seeded wedge of `earth` (an existing ground kind and its existing look) along an inner corner: where paving meets a wall foot, and where each tread meets the riser above it and the wall it stands against. Width `dirt_width_min` to `dirt_width_max`, top slope at most `dirt_slope_max_deg`, height at most `dirt_height_max` (under `FOOT_ROW`, so the wall's foot row stays in the open), broken into runs by seeded gaps. `stair()` and `paving()` call it on their own inner corners when the row says so; a place script may call it on any other corner.

### D. The figures, in data

New `tools/place/data/place_wear_knobs.json` (bake-only, EPIC lead ruling 15), read by a new `PlaceWearKnobs` in the pattern of `PlaceBuilderKnobs`: schema-checked, every field required, a bad file fails the bake by field name. One row per growth state, so story 048 extends rather than replaces it. Starting figures for the **kept** row (the gate court's, pending open question 1), to be tuned on the before and after pair:

| Knob | Kept | What it is |
|---|---|---|
| `riser_spread` | 0.03 m | Seeded riser noise, before the sum is restored |
| `riser_margin` | 0.03 m | Kept under min(`step_height`, smallest `agent_max_climb`) |
| `going_spread` | 0.04 m | Seeded tread-depth noise, before the run is restored |
| `going_min` | 0.45 m | No tread shallower (the layout knob `stair_tread`'s floor) |
| `tread_tilt_max_deg` | 2.0 | A tread top out of level, along and across |
| `tread_dish` | 0.015 m | Wear hollow in the walking line |
| `lip_wear_depth` | 0.04 m | How far a nosing is worn down at most |
| `lip_wear_back` | 0.08 m | How far back from the front the wear runs (about 27 degrees) |
| `lip_wear_band` | 0.6 | Share of the width, centred, where feet wear the lip |
| `riser_batter_deg` | 3.0 | A riser leans back by about this, never forward |
| `side_batter_deg` | 4.0 | The open side leans toward the wall |
| `back_tuck` | 0.35 m | Tread backs run this far into the wall behind (over its 0.27 m warp) |
| `chip_depth` | 0.05 m | Deepest chip |
| `chip_length` | 0.08 to 0.25 m | Chip length range |
| `chip_share` | 0.3 | Share of eligible arris length chipped |
| `course_min`, `course_max` | 0.5, 1.0 m | Course widths |
| `slab_min`, `slab_max` | 0.5, 1.3 m | Slab lengths |
| `floor_roll` | 0.06 m | The slow wave's height |
| `floor_roll_scale` | 0.08 per m | The slow wave's frequency |
| `slab_settle` | 0.025 m | Each slab corner up or down |
| `slab_tilt_max_deg` | 2.5 | A slab top out of level |
| `slab_lip_max` | 0.04 m | Most one slab stands proud of its neighbour |
| `joint_width`, `joint_depth` | 0.06, 0.015 m | The V joint (about 27 degrees a face) |
| `sunk_share`, `sunk_depth` | 0.06, 0.05 m | Sunk stones |
| `broken_share`, `broken_offset` | 0.04, 0.02 m | Broken slabs |
| `patch_share`, `patch_proud` | 0.5, 0.01 m | Share of broken slabs replaced by a patch (Kept only) |
| `contact_fade` | 0.6 m | Wear fades to the contact's height within this of a wall foot or threshold |
| `dirt_width_min`, `dirt_width_max` | 0.12, 0.35 m | Dirt wedge width |
| `dirt_slope_max_deg` | 28 | Dirt wedge top slope |
| `dirt_height_max` | 0.10 m | Under `FOOT_ROW` 0.12 m |
| `wear_slope_max_deg` | 35 | Every walkable face this story makes is at most this, or steeper than 60 degrees |

The **yielding** row is written with wider joints, more dirt, more broken slabs and no patches, but no place uses it in this story.

---

## Acceptance Criteria

- [x] **Before pictures first.** **GIVEN** today's bake, before any change, **THEN** the walk shot (`tests/integration/app/gate_court_walk_shot.gd`) is extended with staged poses (`Movement.place_at`, fixed feet, yaw and pitch, written in `stamp.txt`) that match frames ac2-04, ac2-06, ac2-07 and ac2-09 and add two more: the stair from the court at pitch -10 degrees, and the treads from the stair head looking down at pitch -30 degrees. The six "before" frames are retained in `production/qa/evidence/place-pipeline-story-087-worn-stair-and-paving/` as `before-NN-*.png`.
- [x] **After pictures.** **GIVEN** the change baked, **THEN** the same six poses are shot as `after-NN-*.png` beside them, same size and card, and `evidence.md` lists each pair with what changed.
- [x] **Art director signs.** **GIVEN** the six pairs, **THEN** `art-director` signs `evidence.md` against Section 3: no tread level, no nosing ruled straight, risers that vary, the flight reading as built up against its wall, the paving reading as courses of settled stone that roll, never a plane, and every outline still reading as stair and court. A refusal names the knob or call to change; the story stays In Review.
- [x] **The world's measure lists nothing.** **GIVEN** the gate court baked with the change, **THEN** the report's world-measure lines end `0 breaks of rule 25`, with `fail_bake` true, and no figure in `place_measure_knobs.json` or `movement_tuning.json` was changed.
- [x] **Every new face is walkable or wall.** **GIVEN** a fixture place built from `stair()`, `paving()` and `corner_dirt()` at every row's largest figures, **THEN** every face with normal y above 0.5 is at most `wear_slope_max_deg`, no riser exceeds min(`step_height`, smallest `agent_max_climb`) less `riser_margin`, no riser overhangs its tread, the risers sum to the rise and the goings to the run within 0.005 m, and the world-measure check on it lists nothing. A `riser_spread` set past the limit is refused by the builder by name.
- [x] **The walker still walks it.** **GIVEN** movement story 017's walk shot rerun on the new bake, **THEN** `WALK total walkable_blocked=0`, no leg times out, `most_roll=0.000000`, one landing (the drop), and the stair legs keep the same bob limits as story 017's evidence: the bob changes by at most 0.0105 m a frame on the stair and on the court (read as the evidence reads it, lift less step smoothing's gap), and the eye's largest rise a frame is at most the largest riser times (1/60) / `step_smooth_time` plus 0.0105 m (0.073 m at today's 0.30 m riser).
- [x] **The walls still hold.** **GIVEN** the new paving and dirt at the wall feet, **THEN** `bash tests/run.sh gate_court_walk` passes (story 085's 45 degree slide along the east wall, no STUCK event), and story 086's wall-press check lists nothing if it has landed.
- [x] **Creatures still path.** **GIVEN** the new bake, **THEN** navigation for every size class still joins the court to the walkway over the stair (story 017's creature path across the cell border still runs), and the report's navigation lines are listed before and after.
- [x] **Inside the place budget.** **GIVEN** the report before and after, **THEN** `evidence.md` lists output triangles, collision triangles and each step's seconds, and: a cold bake (light not reused by hash) of the gate court stays within ADR-0001 Amendment 2026-12-14 (d)'s 60 s; collision stays under ADR-0020 Decision 8's `place_collision_triangles_max` (1,000,000) and inside `collision_chunk_max`; the worst view on the walk stays within ADR-0013 Decision 5's 300,000 primitives and 1,000 draw calls; and drawn triangles grow by at most 40,000 (from 53,270), this story's own starting cap. Over the cap, the first lever is drawing joints and chips as non-solid detail (open question 3), then coarser courses.
- [x] **Deterministic.** **GIVEN** the gate court baked twice, **THEN** the outputs are byte for byte the same, and every new call draws chance only from `seed_for` (`seed_names()` lists the call names).
- [x] **Story 018 stays signed or is re-signed.** **GIVEN** `bash tests/picture/run_picture.sh places_gate_court`, **THEN** it passes; any reference still that changes is re-taken only with the art director's signature in this story's `evidence.md`, and the marks the bake snaps to the ground (report) move by no more than 0.1 m.

---

## Implementation Notes

- Build the calls in a helper (`tools/place/builder/worn_stone.gd`) that `PlaceBuilder` delegates to, as its other shape calls do, so `place_builder.gd` does not grow past reading.
- The stair's and paving's faces go through the builder's own `_quad` and `_tri`, in rows of `row_step` where light needs samples, so weld, cut, light, collision and nav treat them as any other builder triangle.
- Solid by default: the walker stands on what is drawn. Only if the triangle cap is missed does detail go non-solid (open question 3).
- Seed names: one per call name (`seed_for(name)`), plus derived names for each slab and riser from the call's own stream, never the global generator.
- Gate court's script: `_stair` and `_paving` are replaced by the calls; `_flat_bend` drops its fade along the stair; `corner_dirt` runs along the court's inner wall feet. The layout (`assets/places/gate_court/layout.tscn`) is not touched.
- Picture poses are staged, not walked, so a riser that changed height does not shift the frame between before and after.

---

## Out of Scope

- No new art assets: no new texture, tile, model, card or sound. Dirt uses the existing `earth` ground kind and its current look.
- No Meshy, no image generator, and no other paid or generative service.
- No hand-placed props or per-place sculpting: every change is a builder call or a figure in `place_wear_knobs.json`.
- Plants in joints and corners (stories 034 and 048), roots lifting paving (Swallowed, story 048), and the Yielding and Swallowed looks in any place.
- The kit's other stair work: switchbacks, landings, terraces and retaining walls (story 043).
- The walls, gatehouse, portcullis and parapet look (story 018, signed).
- Any change to Movement's knobs, the measure's knobs, the navigation classes or the walker.
- The real-card pass (llvmpipe frames count for shape and layout only).

---

## Files

- New: `tools/place/builder/worn_stone.gd` (the `stair`, `paving` and `corner_dirt` geometry), `tools/place/builder/place_wear_knobs.gd`, `tools/place/data/place_wear_knobs.json`.
- Edit: `tools/place/builder/place_builder.gd` (the three public calls, delegating), `tools/places/gate_court/place.gd` (`_stair`, `_paving`, `_flat_bend`, the dirt calls).
- Tests: new `tests/unit/places/place_builder_wear_test.gd`; add the wear fixture to `tests/integration/places/place_world_measure_test.gd`; `tests/support/factories/place_builder_fixtures.gd` (knob fixtures); `tests/integration/app/gate_court_walk_shot.gd` (the staged poses); `tests/picture/places_gate_court_picture.gd` (references, only as signed).
- Rebaked (build output): `assets/baked/gate_court/`.
- Evidence: `production/qa/evidence/place-pipeline-story-087-worn-stair-and-paving/` (`before-*.png`, `after-*.png`, `run-log.txt`, `stamp.txt`, `evidence.md`).

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: the six before and after pairs retained in `production/qa/evidence/place-pipeline-story-087-worn-stair-and-paving/` with `art-director`'s sign-off in its `evidence.md`; the walk shot's run log; the bake report figures before and after; `place_builder_wear_test`, `place_world_measure_test` and `gate_court_walk` passing.
**Status**: [ ] Partly created (2026-12-14): six before and after pairs, run logs and `evidence.md` are in the evidence folder; the art director's sign-off is awaiting, and the walk criteria fail (Builder notes)

---

## Dependencies

- Depends on: story 017 (`gate_court` baked and walked), story 018 (its look, signed), story 085 (the walker's stop rule), movement story 016 (the world-measure check), movement story 017 (the walk shot and its figures).
- Coordinates with: story 043 (its "risers equal within 0.005 m" conflicts with change A.1; open question 2), story 048 (the growth-state rows of `place_wear_knobs.json`), story 049 (corner darkening, which the dirt wedges sit in), story 066 (the masonry and stair look sign-off), story 086 (the wall-press check, if landed), world-queries story 036 (why no riser overhangs).
- Unlocks: the same wear for every later place (`hill_town`, `high_burg`, `sunken_temple`) by calling the same builder calls.

---

## Open questions

1. **The gate court's growth state.** Kept (patches, swept, dirt only in inner corners) or Yielding (joints opened, more dirt, no patches)? Default here: Kept, as a held threshold on the sanctuary road. For the art director and the narrative director.
2. **Riser variation against story 043.** Story 043 asks for risers equal within 0.005 m. This story varies them by up to 0.03 m (invisible to the walk, under step smoothing). Default: story 043 is amended to "equal within the row's `riser_spread`", so 0 is still possible for a place that wants it. For the lead and the game designer.
3. **Detail solid or drawn only.** Joints, chips and dirt in the collision cost collision, nav and world-measure time. Default: solid. If the triangle cap is missed, they become non-solid detail within 0.015 m of a solid simpler surface. For the technical director.
4. **The walker's ground ask over a V joint.** Not confirmed whether the walker asks the ground by a ray at the feet or by its cylinder; a ray could dip 0.015 m into each joint. The bob criterion catches it; if it trips, `joint_width` narrows or joints go non-solid. For the gameplay programmer.
5. **The bake-time figure.** ADR-0001 Amendment (d)'s 60 s is read here as a cold bake (light not reused). Confirm. For the technical director.

## Lead rulings (2026-12-14, at writing)

1. **Kept.** The gate court is a held threshold on the sanctuary road: patches, swept stone, dirt only in inner corners. A Yielding place is another place's row.
2. **Risers may vary.** An old stair whose risers differ by a few centimetres is part of the fantasy, and movement story 018 already counts a stair by its treads in plan, so the bob does not jolt on an uneven riser. Story 043's "equal within 0.005 m" becomes "equal within the row's `riser_spread`" (0 allowed); the builder amends 043's criterion and its test in the same change. The gate court's `riser_spread` is 0.03 m. Every riser stays under navigation's 0.375 m climb and the body's 0.4 m step.
3. **Solid by default,** with the story's fallback: if the place's triangle cap is missed, joints, chips and dirt become non-solid detail within 0.015 m of a solid simpler surface. Report the counts either way.
4. **The ground ask over a joint is measured, not assumed.** The builder reads how `ground_at` asks (ray at the feet with the gap rule, ADR-0010 Decision 5) and logs the eye lift over a joint. If the bob criterion trips, narrow `joint_width` before making joints non-solid.
5. **60 s is a cold bake** (light not reused): the conservative reading. Report both cold and warm times.

## Lead rulings (2026-12-14, during the build)

6. **The evidence folder** is the story's own, `production/qa/evidence/place-pipeline-story-087-worn-stair-and-paving/`, with `before-NN` and `after-NN` names. Keep it.
7. **The picture suite's before frames** are story 018's signed stills, copied. Nothing is written into story 080's folder (`--stills` writes there).
8. **The four knobs the builder added are accepted**, all in data: `line_wander`, `dirt_gap_share`, `stair_dirt`, and `chip_length` split into `chip_length_min` and `chip_length_max`.
9. **The builder's readings stand**: a sunk slab dips in its middle by `sunk_depth`; slab settle is clamped to half `slab_lip_max`; chips sit on the open side's arris only; tread tilt and dish shrink to fit the riser limit, the scale in `wear_record`; the place script lays the wall-foot dirt, `paving()` none.
10. **Story 018's contact rows must hold.** The wear fades to the contact's height within `contact_fade` of every wall foot and threshold, so the 0.5 m paving contact row stays level. If a picture check objects, find out why; do not loosen it. If check 10 fails only because the court now looks different, report the exact pixels and regions; the art director decides on new signed stills. Never replace a reference yourself.
11. **Riser-foot dirt stays out.** Treads keep their dirt along the wall side.
12. **The 0.5 m contact row's 1.5 cm joints are judged by the picture suite.** If no picture check objects, it is accepted.

## Builder notes (2026-12-14, verification and evidence)

Evidence: `production/qa/evidence/place-pipeline-story-087-worn-stair-and-paving/evidence.md`.

**Done**
- Warm bake (`godot --headless --path . -s res://tools/bake_all.gd`): 36.8 s and 36.7 s wall clock (34.4 s and 34.7 s of steps; a third 37.2 s); cold 42.7 s (previous builder), under 60 s. Output triangles 80,048 (before 53,270, growth 26,778 under 40,000); collision 75,950 in 48 chunks, largest 2,207 under 2,500; world measure 0 breaks of rule 25.
- Deterministic: every data file (`bake_mesh.res`, `manifest.res`, `map.png`, `light_cache.bin`, collision, nav, materials) byte-identical over three bakes. The two `cell.scn` and `parts/gate__main.scn` differ by 8 to 16 bytes every bake, all in the packed scene's `node_ids` (the engine's random node ids at pack time; the part scene is not this story's), so not fixed here.
- Story 043's riser criterion amended to "risers equal within the row's `riser_spread` (0 allowed)", covered by `test_stair_with_riser_spread_0_has_risers_equal_within_5_mm`.
- Wear fixture added to `tests/integration/places/place_world_measure_test.gd` (`test_a_worn_stair_paving_and_corner_dirt_at_the_largest_wear_figures_list_nothing`): a 4.2 m rampart, a 14-riser flight against it, paving with the rampart's foot and the flight's footprint as contacts, dirt along the rampart's foot, all at `PlaceBuilderFixtures.wear_knobs()`, run with `_run(builder, _figures(), _arrivals(FIXED))`.
- Lead rulings 11 and 12 added.
- After frames and `after-run-log.txt` taken with the same command as the before run; `spine_check.sh` and `render_check.sh` exit 0; `movement` 258 passed; `place_builder_wear_test` 16 passed.

**Fails (criteria 5, 6, 7 and 11 not met)**
1. **The walker does not climb the stair** (criterion 6). Walk shot: stuck on the 9th tread at (74.43, 2.711, 45.00), `walkable_blocked=1277`, 4 legs time out. `gate_court_walk_test`: stuck on the 2nd tread at (70.90, 0.613, 44.96). Bob change 0.0488 m on the stair and 0.0297 m on the court (limit 0.0105); eye rise 0.0813 m (limit 0.0745 for the 0.307 m riser).
2. **The walker passes into the rampart at x 60** (criterion 7): it climbs the wall-foot dirt to y 0.08 at z 46.0 to 46.35, walks on into the wall's footprint unblocked and falls to (60.02, -0.60, 47.80). Story 085's east-wall slide test also fails: feet 2 cm past the warped face less the radius beside the east wall's dirt (x 83.574 against 83.548).
3. **The largest-figures fixture lists six gaps** (criterion 5): the open-side arris chips read as gaps to rule 25's gap search. The kept row lists them too on seeds 7, 1 and 2, and seed 3 makes a 51.9 degree walkable paving face. The gate court passes on its own seed only.
4. **The picture suite fails** (criterion 11): `places_gate_court` 15 of 54. Check 10: six of seven signed stills moved (worst pixels in `evidence.md`; for the art director). Checks 7 and 8: the baked shadow on the new paving draws 14 to 15 in 255 darker than the mover's and than the bake's own `sun_keep` predicts; that is a bake fault to find, not a new still. Nothing was re-kept and no tolerance changed.
5. **The ground ask over a joint** (ruling 4): the feet drop up to 0.035 m into a joint and rise 0.031 m in one frame, and the eye follows unsmoothed; ruling 4's first lever (narrow `joint_width`) applies.

None of these has a smallest fix: each touches the worn-stone geometry (chips, dirt against the walls, tread and joint shape) or the walker, and each changes the court's look, so they go back to the lead before a rework.

**Not measured**: the worst view's primitives and draw calls on the walk (ADR-0013 Decision 5); navigation for each class across the stair (counts are 545, 510, 498, 414 against 548, 505, 498, 414 before; the creature path test was not run on its own).

## Lead rulings (2026-12-14, technical director, after verification)

13. **Direction: what is walked is a simpler surface than what is drawn** (ADR-0001 Amendment 2026-12-14 (e)). The drawn wear stays as built: the six after frames are the look the art director will judge. Under it, `stair()` and `paving()` build walked-only collision (`walked_quad`, `walked_tri`) from the same seeded figures. This replaces ruling 3's "solid by default" and open question 3's default, and retires ruling 4's lever: joints are no longer walked, so `joint_width` stays 0.06 m.
14. **The tolerance.** A new top-level `proxy` block in `tools/place/data/place_wear_knobs.json`, read by `PlaceWearKnobs`, schema-checked, every field required: `proxy_above_max` 0.015 m (no drawn stone above the collision on its vertical), `proxy_below_max` 0.03 m (no drawn stone below it, except a hollow narrower across than `proxy_hollow_width_max` 0.10 m, which may go to its own knob's depth), `proxy_face_back_max` 0.10 m (a drawn riser or side stands back from its walked face by at most this in plan, never in front of it), `proxy_tread_tilt_max_deg` 1.0. Read each as the amendment's fit rule (a) to (e).
15. **First, before any geometry change: find the shadow fault (checks 7 and 8, and the band lost from pose 05).** The walked surface does not touch the drawn mesh, so this is independent of rulings 16 to 21 and goes first because it is cheapest. In order, stopping at the first that explains it:
    1. Delete `assets/baked/gate_court/light_cache.bin`, bake cold, and rerun pose 05 and picture checks 7 and 8. The cache key covers every builder triangle, the light knobs and the sun, but not the light code, and the only cold bake (42.7 s) was the previous builder's. If the band returns, the fault is the cache: add the light code's version to `inputs_hash` and bump `FORMAT` in `tools/place/bake/light_cache.gd`.
    2. Otherwise probe one line across the court where `before-05` shows the rampart's shadow band (take its ends from the before bake's `s`). At every drawn paving corner on it, log: the light step's `s` and `buried`; the `s` and `sun_keep` written to the cell mesh; and the `s` of the light's own sun rays cast from `ray_lift` above the slab's own face normal, not the smoothed one. Rays shade but the light step says sun: the sampling (the normal smoothed across a joint within `smooth_degrees` 50, the ray's start, the light's scene). The light step shades but the cell mesh says sun: the weld, the sun split or the cell writer. All agree but the floor draws light: the shade lift or the shader.
    3. Not the cause, so not to be tuned: the slab tilt. `s` is a share of rays that reach the sun and does not change with a 2.5 degree tilt; the sun's cosine moves by at most about 7 per cent of the sun part at a 30 degree sun, a few in 255, never a lost band. The figure's dark side (81, 89, 105) matches the rampart's baked shade (82, 89, 103); the mover's shadow (96, 104, 117) is the one off, and it is cut from the paving corners' own light and `sun_keep` (ADR-0002 Decision 7's `CUSTOM1`). So the paving corners carry sun where the rampart's shadow falls.
    Record the probe's lines in the Builder notes. The fix is this story's (place-pipeline builder). One in a shared bake step (`light_bake.gd`, the sun split, `cell_writer.gd`) is reviewed by `technical-artist` before it lands, and must leave every other picture suite unchanged within 1 in 255. Do not change `smooth_degrees`, `ray_lift`, `shadow_keep`, any check's tolerance or any still. If the probe does not find it, stop and report.
16. **Builder: walked-only triangles.** `PlaceBuilder.walked_quad(a, b, c, d, toward)` and `walked_tri(a, b, c, toward)`, no shader, ground kind from `ground()`, `BuilderTriangle.walked_only` true. In collision, navigation, the world measure, the snap, the outer bound and `fall_out_height`; in no cell mesh, not in the light's scene, rooms, haze cuts or sun splits. `face_light` per corner from the drawn walkable triangle on its vertical within 0.10 m, after the sun splits; none there fails the bake. `inputs_hash` covers the flag, `FORMAT` bumped. Unit tests in `place_builder_wear_test.gd`: a walked quad is in a collision chunk and a nav mesh, in no cell mesh and not in the light's scene, and its `face_light` equals the drawn surface's light under it within 1 in 255.
17. **`stair()`'s walked flight.** Story 017's box flight with small tilts:
    - **Treads:** one walked plane a tread, through the drawn top's mean height over the walking band (dish and lip wear left out). Its tilt is the drawn tilt clamped to `proxy_tread_tilt_max_deg`. In plan it is the drawn tread's outline without chips or lip wear, its front edge on the riser's foot line, its back running `back_tuck` into the wall as drawn.
    - **Risers:** one plumb walked face a riser on the drawn riser's foot line (the batter's most forward line), from the walked tread below to the one above. No bevel, no overhang.
    - **Open side:** one walked face on the drawn side's battered plane, chips left out. Normal y is under 0.5, so it is a wall.
    - **Drawn only:** the drawn treads, risers, lips, chips, side and tread dirt.
    If the fit rule fails (most likely across a wide tread), shrink the drawn tilt to fit, never the walked one, and write the scale in `wear_record` as ruling 9 does.
18. **`paving()`'s walked floor.** One continuous surface over the paving's area less its holes, running `UNDER_WALL` as the drawn paving does:
    - **Vertices:** at every slab corner and in rows of `row_step` inside each slab. A slab-corner vertex takes the mean of the settled heights of the slab corners that meet there, so neighbours share edges and there is no step, joint or lip.
    - **Sunk slab:** its walked top is lowered in the middle by `sunk_depth` less `proxy_below_max` (0 when that is not positive).
    - **Broken slab:** spanned across its crack.
    - **Patch:** spanned at the slab's mean, within `proxy_above_max`.
    - **Contacts:** within `contact_fade` the walked floor meets each contact's height exactly, as the drawn floor does.
    No walked face is steeper than `wear_slope_max_deg`; the builder refuses by name.
19. **Drawn only, in every row:** `corner_dirt()` (always `solid = false`), chips, joints, lip wear, tread dish, cracks. No place script makes any of them solid.
20. **The `proxy_fit` bake step** (amendment (e) item 3) runs after build and before collision. It fails the bake on (a), (b), (d) or (e), naming the call, the position and the distance. The report gives the largest above, below and face-back by call. It is added to `bake_all` and to the wear fixture.
21. **Criterion 5 is read on the walked surface.** Run the wear fixture at `PlaceBuilderFixtures.wear_knobs()` and at the kept row, on seeds 1, 2, 3 and 7 and the gate court's own, as named cases. Each lists nothing, and `proxy_fit` passes. The fixture's riser, overhang, sum and slope assertions apply to the walked faces. Seed 3's 51.9 degree face must be gone because the walked floor refuses it. If it is not, find why at the contact fade; do not drop the seed.
22. **Reruns, and what story 036 owns.** After rulings 15 to 21, rerun the walk shot, `gate_court_walk`, `place`, `world` and `movement`. Criteria 6 and 7 are judged as written, with the bob limits unchanged.
    - **Rampart test:** add a `gate_court_walk` test sliding 45 degrees along the rampart at x 58 to 62 by z 46 (the x 60 failure). It holds the face within 0.02 m of the warped face less the radius, with no STUCK event.
    - **Story 087 does not wait for 036.** The walked flight is the shape story 017 walked: plumb risers and a flat-ended cylinder in the nose, P1's measured case. 036's case 3 is a roof missed over a nose, and the gate court stair has no roof. A stuck tread is not that fault.
    - **The dirt failures:** the climb into the rampart and the 2.6 cm at the east wall read as the same fault class as 036, a body set down on a walkable wedge at a battered foot whose next cast starts touching the chunk. Ruling 19 removes the wedge. Write the reproduction (positions, frames, the casts of the step) in the Builder notes for the lead to add to 036 as case 4; do not write a failing test into this story's suites.
    - **If the stair still sticks or a wall still opens on the walked surface,** stop. Do not change the walker, the walked shape or a test figure. Log each piece's casts at the stuck frame and hand it to the lead for 036.
    - **If only the court's bob still trips** on the continuous floor, report it as story 017's owed item (a) (a vertical feet change advances `step_phase`), for Movement's owner, not this story.
23. **Then the rest, in this order:**
    - the picture suite: checks 7 and 8 must pass with no tolerance changed, and check 10's moved stills go to the art director under ruling 10;
    - navigation for each class, and the creature path test run on its own;
    - the worst view's primitives and draw calls on the walk (ADR-0013 Decision 5);
    - drawn, collision and navigation triangles before and after; the cold and warm bake times against 60 s;
    - the six after frames retaken (the look should differ from today's only where ruling 15's fix lands);
    - then, and only then, ask `art-director` to sign.
24. **For every later place.** `stair()` and `paving()` always build their walked surface; there is no flag to build them solid. Story 043's stair work and story 048's rows inherit rulings 13 to 21.

## Builder notes (2026-12-14, third builder: ruling 15's light diagnosis)

Done: ruling 15 steps 1 and 2. Not started: rulings 16 to 23 (no geometry, test or builder change was made; the working tree's story 087 code is as the second builder left it).

**Step 1, cold bake.** `assets/baked/gate_court/light_cache.bin` deleted, `bake_all` run cold: 43.2 s wall clock, exit 0. The new `light_cache.bin` is byte-identical to the deleted one (sha256 `b968d3ff...5115` both). `bash tests/picture/run_picture.sh places_gate_court` (which bakes its own copy cold under its throwaway user folder): checks 7 and 8 fail with the same figures as before (mover 96, 104, 117 against the rampart's 82, 89, 103; full cut 86.5, 94.7, 108.6). So the cache is not the cause; `FORMAT` and `inputs_hash` were not touched.

**Step 2, the probe** (a throwaway script running the bake's steps in process, kept outside the repo, every paving corner within 0.6 m of x 62, z 37 to 46.6, 880 corners):
- The light step's `s`, the `s` after both sun splits (what `cell_writer` packs into `CUSTOM0.r`) and `s` from the light's own sun rays cast from `ray_lift` above the slab's own face normal agree at every corner (no corner differs by more than 0.2; none is buried). Along the line: `s` 1.0 to z 39.8, falling 0.958, 0.875, 0.75, 0.58, 0.42, 0.17 over z 39.9 to 41.6, and 0.000 from z 41.86 to the wall foot at z 46.2. The rampart's band is in the bake.
- Pose 05's band is in the picture: a 120 px grid over `before-05` and `after-05` (mean of the three channels) differs by at most 5 in 255 on the floor except single cells on joints (for example y 400 to 700, x 640 to 1240: 113/117, 127/132, 141/141, 130/130, 119/119, 124/122). The "lighter, less banded" reading of the previous notes is the slab shading, not a lost band.
- `sun_keep` now varies corner to corner on the paving: 0.098 to 0.569 (red) at s 0 and 0.137 to 0.36 in sun, because the smoothed normal at a slab edge takes the V joint's 27 degree faces (within `smooth_degrees` 50) and the sun's cosine with it. At the mover's patch in still 07 (15 paving triangles within 0.45 m of (56.19, 0.00, 39.31), every corner s 1.00): corner sky part 0.352 to 0.396 (green), sun part 0.190 to 0.310, keep 0.259 to 0.431. The full cut worked from the interpolated light and the interpolated keep (as the shader does) is 96.6 in 255 green at texture 1; the mean of each corner's own cut 96.0; the worst triangle 4.0 over. So the vertex interpolation of keep is not the 15 in 255.
- So rays, light step and cell mesh all agree, and by ruling 15.2 what is left is "the shade lift or the shader". The picture check's own split puts about 10, 9.5, 8.4 in 255 between a full cut at the patch and what draws (the engine's directional shadow not reaching full at the mover's core on the settled, cushioned paving), and the rest (about 5) between the patch's own sky part and the band's (the band corners see less sky beside the rampart). The probe did not find which of the shade lift or the shader leaves the 10 in 255, so per ruling 15 the builder stopped here and reports. No shared bake step, shader, knob, tolerance or still was changed.

Open for the lead: which of the shader's sun branch (`ATTENUATION` on a non-flat receiver with smoothed `NORMAL`, the shadow bias) or the shade lift to probe next, or whether to go on to rulings 16 to 21 first (they change only collision, not the drawn mesh, so they will not move checks 7 and 8).

## Lead rulings (2026-12-14, after the light diagnosis)

25. **Checks 7 and 8 go to a technical artist,** working in parallel on the shader, the shade lift and the smoothed normals at the V joints. The pose 05 "lost band" read was wrong (the third builder's grid shows the band within about 5 in 255). The place-pipeline builder goes on with rulings 16 to 21, then 22, and does not touch the shader, `src/` render code or the normal smoothing. A fix the technical artist needs in `worn_stone.gd` is reported to the coordinator, not edited by them.

## Builder notes (2026-12-14, third builder resumed: rulings 14 and 16)

**Done**
- Ruling 14: top-level `proxy` block in `tools/place/data/place_wear_knobs.json` (`proxy_above_max` 0.015, `proxy_below_max` 0.03, `proxy_hollow_width_max` 0.10, `proxy_face_back_max` 0.10, `proxy_tread_tilt_max_deg` 1.0), read by `PlaceWearKnobs.read_file` through `proxy_from_dict` (every field required, a number, 0 or more, no other field; refused by name). One knob added for the lead to accept: `proxy_light_reach` 0.10 (Amendment (e) 2's figure, now in data).
- Ruling 16: `BuilderTriangle.walked_only`; `PlaceBuilder.walked_quad` and `walked_tri` (no shader, `WALKED_SHADER` empty, ground kind from `ground()`, labelled with the call they are built under) and `wear_knobs()`. The weld welds walked-only corners among themselves after the drawn ones and never splits across the two kinds, so the drawn mesh is unchanged. Walked-only triangles are out of the light's scene (`PlaceLightBake.shades`), unlit by the light step (no grounded shader), skipped by the sun splits and shadow tones (not grounded) and by the cell writer (`PlaceCellWriter.draws`). New `tools/place/bake/walked_light.gd` (`PlaceWalkedLight.fill`) runs at the start of the collision step, after the sun splits: a walkable walked corner takes the drawn walkable triangle's light on its vertical within `proxy_light_reach`; an upright one (riser, side) the nearest drawn grounded face facing within 60 degrees within `proxy_light_reach` plus `proxy_face_back_max` (a reading for the lead: the amendment's vertical rule cannot serve a riser's corners). None found fails the bake by call and position. Collision, navigation (`ground_faces`), the world measure, the snap, the outer bound and `fall_out_height` take walked-only triangles as they take any solid one. `PlaceLightCache` hashes the flag; `FORMAT` 1 to 2. The map picture draws solid ground, so it shows the walked surface, not drawn-only paving.
- Tests first (the suite did not load before the code): 8 new in `place_builder_wear_test.gd`, 24 passed. `bash tests/run.sh place`: 419 passed, 3 failed (the same three as before: the two `gate_court_walk` tests and the largest-figures fixture; `stair()` and `paving()` do not build walked surfaces yet). `spine_check.sh` exit 0, `render_check.sh` exit 0.

**Left**: rulings 17 (walked flight), 18 (walked floor), 19 (dirt, chips, joints, lip wear, dish, cracks drawn only), 20 (`proxy_fit` step in `bake_all` and the fixture), 21 (fixture on seeds 1, 2, 3, 7 and the gate court's own, kept and largest rows), 22 (reruns, rampart test at x 60, 036 case 4 reproduction), 23, evidence.md and EPIC row.

26. **(lead, 2026-12-14) Two builder choices from rulings 14 and 16 are accepted.** `proxy_light_reach` (0.10 m) is Amendment (e)'s figure moved into data. An upright walked corner (a riser, a side) takes its light from the nearest drawn face turned within 60 degrees of it, within `proxy_light_reach` plus `proxy_face_back_max`: the vertical rule finds nothing for a riser, and a riser's drawn face stands back at most `proxy_face_back_max` behind it.

27. **(lead, 2026-12-14) Checks 7 and 8: the test measured off the surface.** `_patch_mean` in `tests/picture/places_gate_court_picture.gd` sampled a flat plane at the nearest vertex's height plus 0.01 m. On worn paving lying up to 4 cm below it, the line of sight landed up to 0.26 m across the shadow's centreline, inside its soft side (ATTENUATION 0.153 against 0.005 on the surface). Each sample is put on the drawn surface (a downward ray against the cells' up-facing triangles). This corrects the check's method; no tolerance changes. No shader or `src/` change is needed: bevel and joint pixels sit on the same attenuation curve as slab tops.
28. **(lead) Check 7's bake share compares like with like.** It read one corner of the mover's patch against the band 2 to 3 m nearer the rampart, across a real difference in sky view (16.9 against 16.0 of 20 rays, about 5 in 255, already 16.67 against 15.89 on the committed tree). It now checks `sun_keep` where the shadow falls: the full cut from a band corner's own light and `sun_keep` against the drawn band, limit unchanged. `sky_rays` stays 20.
29. **(lead) The bake fixes land after rulings 17 to 23, rebased onto the builder's tree:** the smoothing group (joint faces smooth only among themselves) and the `_frame` blend between the RIGHT-based and UP-based frames (smoothstep from 4 to 8.1 degrees of tilt; flat ground and steep faces bake exactly as now). Then the full picture suite runs on every place. Check 8 is judged on the real figures after 27 to 29; if it still fails only by the sky-view difference, it comes back to the lead with those figures. It is not loosened.

30. **(lead, 2026-12-14) Three builder readings from rulings 17 to 20 are accepted.** (a) A walked tread corner with no drawn walkable face on its vertical (the walked front edge sits on the riser's foot line, in front of the worn drawn front) takes the nearest drawn walkable face within `proxy_light_reach` plus `proxy_face_back_max`. (b) A walked joint sits at the lowest settled top of the slabs meeting there, not their mean: the mean made 45.7 degree walked faces at the largest figures, and the lowest keeps every drawn top at or above the walked floor, inside `proxy_above_max`'s side of the fit. (c) A hollow passes `proxy_fit` when it is under `proxy_hollow_width_max` across and no deeper than `proxy_below_max` plus its call's own hollow knob (stair: the deeper of `lip_wear_depth` and `chip_depth`; paving: `joint_depth`).

31. **(lead, 2026-12-14) The walked surfaces get simpler, not cleverer.** Following the drawn slabs and joints with the walked floor rebuilt the drawn complexity in collision (walked faces at 38 to 80 degrees where slabs meet). Amendment (e) asks for one continuous walked surface; build exactly that:
    - **Paving:** the walked floor is the paving's gentle roll alone (the low-frequency surface before slab settle, sinking, joints and bevels), on a regular grid of `row_step`, fading to the contact height within `contact_fade` as now. No per-slab points, no joint envelope. Each drawn slab is then fitted to it: settle is clamped so every drawn top lies within `proxy_above_max` above and `proxy_below_max` below the walked roll, and `sunk_depth` is clamped to `proxy_below_max` (a sunk slab is wider than a hollow). Joints, bevels and cracks are hollows under `proxy_hollow_width_max` and pass by ruling 30 (c). The fit loop shrinks settle, never widens a limit; `wear_record` reports the clamped figures. Ruling 30 (b) and the joint envelope are withdrawn, as is the widened bevel inset.
    - **Stair open side:** option (a), one straight walked line per flight on the open side, capped by `proxy_fit` (d) at `proxy_face_back_max` from the drawn battered side. No per-tread open columns.
    - Kept seed 3's unmatched back-edge corner is checked again after these; if it remains, the drawn tread's back edge is clipped to its own walked tread in plan.

## Builder notes (2026-12-14, fourth builder: ruling 31, stopped at the turn limit)

**Done**
- Ruling 31, paving (`tools/place/builder/worn_stone.gd`): the walked floor is the roll alone (`_roll`), on one grid over the paving's bound (`_lay_floor`, `_grid_lines`): lines at every multiple of `row_step` from the bound's corner plus every area, hole and contact edge (a multiple within `GRID_GAP` 0.05 m of an edge line dropped), one walked quad a cell whose middle is in an area and no hole (`_walked_floor`). A drawn slab's top is now the walked floor read in its own triangles (`_floor_y`) plus its faded settle, so each slab is fitted to what collides. `_lay_slab`'s fit loop (`_settle_fits`, `FIT_TRIES` x `FIT_STEP`, then 0) shrinks settle and tilt until every drawn top lies within `proxy_above_max` above and `proxy_below_max` below, a sunk middle counted; `sunk` is drawn from `min(sunk_depth, proxy_below_max)`; a patch is capped at `proxy_above_max`. `wear_record` gains `settle_shrunk` and `sunk_depth` (clamped). Removed: `_walked_slab`, `_walked_edge`, `_walked_joint`, `JOINT_REACH`, `JOINT_REACH_SLOPE`, `EDGE_MARK_GAP`, the slab cell index, the Slab fields kept for the walked floor, and the widened bevel inset (the inset again reads `_joint` only).
- Ruling 31, stair: `Flight.set_edge` / `s_edge`: one straight open line a flight, from the first tread's open edge to the top tread's, moved out until it is nowhere behind a drawn tread's open edge. Per-tread open columns removed: each tread uses the flight's shared columns inside the line (`_walked_columns`), risers zipped by `s`. The walked tread's `u` list drops the drawn riser-batter sliver point (it gave 3 to 4 per cent non-plumb side slivers). The walked side's foot stands `SIDE_LEAD` (0.02 m) out from the drawn foot line.
- Tests (written after the code, not seen failing first: an honest miss): 4 new in `place_builder_wear_test.gd` (the walked floor is the roll alone whatever the slabs do; it is a regular `row_step` grid, 2 triangles a cell; settle and sunk clamped with the record's figures; the open side is one straight line in plan). `place_builder_wear_test` 39 of 40.
- `bake_all`: exit 1, but only on the stair. `proxy fit: paving #1: above 0.015, below 0.030, hollows to 0.035, face back 0; 13,180 drawn walkable corners, 0 unmatched; 11,878 walked triangles`, no paving fault: the 38.0 degree face is gone. Stair: above 0.000, below 0.028, hollows 0.038, face back 0.060 (at SIDE_LEAD 0.06; 0.02 gives the faults below), 1,120 walked triangles.

**Left (open)**
1. **Stair (d) faults, every case:** drawn side faces at the open end of each riser line (x = fronts[i] +- 0.03, about 0.15 m below the lower tread's top, for example gate court (70.49, 0.15, 44.01) 0.010 m) stand 0.005 to 0.012 m in front of the walked side. Cause: proxy_fit (d) measures a drawn face against the infinite plane of the first matched walked triangle, and the walked side is no longer one plane: a straight line in plan cannot stay on the battered plane while the tread tops step, so the split triangles at each riser's open end (tread i - 1's corner, the foot, tread i's next corner) lean. Widening `SIDE_LEAD` to 0.06 made it worse (to 0.028 m), so it is back at 0.02. For the lead: either a plumb walked side on the straight line at the drawn foot line (clean (d), but the walked top tread then runs up to `side_tan` x (rise + 0.3) past its drawn edge, about 0.3 m on the gate court), or (d) read against the walked surface rather than a triangle's plane.
2. **Kept seed 3:** (26.00, 3.61, 8.71) still lies 0.316 m below the walked surface (a drawn tread's back-edge corner matched to the tread above). Not clipped yet (ruling 31's last line).
3. Not run: rulings 21 to 23 reruns (`place`, `movement`, `gate_court_walk`, `world`, spine and render checks, the walk shot, picture suite), the rampart test at x 58 to 62, story 036 case 4, counts and bake times, evidence.md, EPIC row 087. Status stays In Progress.

32. **(lead, 2026-12-14) `proxy_fit` (d) measures against the walked surface, not a triangle's plane.** A drawn upright face is judged by its signed distance to the nearest walked upright triangle (the closest point on that triangle, not its infinite plane), in front within 0.005 m and back within `proxy_face_back_max`. A walked open side that is straight in plan cannot stay on one battered plane while the treads step up, and measuring against the first matched triangle's plane was the test's fault, not the stair's. The walked side keeps its straight line; it is not made plumb at the drawn foot (that would put the top tread's walked edge 0.3 m past the stone). Kept seed 3's back-edge corner is clipped as ruling 31 says.

## Builder notes (2026-12-14, fourth builder resumed: ruling 32, seed 3, rulings 21 and 22)

**Done**
- Ruling 32: `PlaceProxyFit` (d) now measures each drawn upright corner against the closest point of the nearest walked upright triangle turned within 60 degrees, taking only a triangle the corner stands over (within `MATCH_PAST` of its outline in its plane, so a chip's end facet beside a riser is not judged against the riser). New test `test_proxy_fit_passes_a_drawn_side_behind_a_stepped_walked_side_it_lies_across` seen failing first on the old (d) (0.070 and 0.040 m "in front"), then passing.
- Kept seed 3: the drawn tread back edge (and the riser's foot row and the side's first column with it) is clipped in plan to its own walked tread's back edge (`WornStone._clip_back`; the top tread is left as drawn).
- Ruling 21: `place_world_measure_test` 18 of 18 (all 10 worn-stone cases, and the gate court baked); `place_builder_wear_test` 41 of 41.
- Bake (`bake_all`): cold 47.3 s, warm 40.4 s wall clock (38.3 s of steps), both exit 0; 0 breaks of rule 25. `proxy_fit` clean: paving above 0.015, below 0.030, hollows 0.035 m, 11,878 walked triangles; stair above 0.000, below 0.028, hollows 0.038, face back 0.035 m, 1,120 walked triangles. Output (drawn) triangles 80,098 (before 53,270); collision 53,438 in 32 chunks, largest 1,932 (previous builder's solid build: 75,950 in 48, largest 2,207); navigation per class small 548, medium 509, large 498, huge 414 (before 548, 505, 498, 414).
- Ruling 22: `bash tests/run.sh place` 448 of 449; `movement` 258 of 258; `gate_court_walk` 6 of 7; `world` 661 of 661; `spine_check.sh` exit 0; `render_check.sh` exit 0. The walker now climbs the stair and the east-wall slide holds (story 085's test passes).
- Walk shot (before-run-log's command): exit 0, `walkable_blocked=0`, no timeouts, one landing (the drop). Bob's largest one-frame change (lift less step smoothing's gap, story 017's reading): court 0.0105 (frame 564), road 0.0104, wall hug 0.0105, stair_lower 0.0105 (frame 1551), **stair_upper 0.0118 at frame 1716** (a riser frame, a 0.283 m riser 6 frames after the last), over the 0.0105 limit. Eye's largest rise: stair_lower 0.0736 (frame 1542), stair_upper 0.0743 (frame 1731); court 0.0108. After frames and `after-run-log.txt` overwritten.

**Open**
1. The new rampart test fails (ruling 22's stop): at x 61.57 the walker passes into the rampart with a STUCK event each step. Reproduction written as story 036's case 4; casts not logged. The test stays in the suite as ruling 22 asked; the lead decides.
2. The upper stair's bob, 0.0118 against 0.0105 at one riser frame.
3. Not done: ruling 23 (picture suite, the creature path test on its own, the worst view's primitives and draw calls, evidence.md, EPIC row 087). Status stays In Progress.

33. **(lead, 2026-12-14) Rulings 28 and 29 as landed.** (a) Ruling 28's "a band corner's own light" is its light in full sun: the stored light plus (1 - s) times `sun_colour` times the normal's cosine to the sun, the bake's own sun term; the stored colour at s 0 is sky alone, and cutting it again would cut twice. Confirmed. (b) The `_frame` blend normalises P(UP) and P(RIGHT) before blending (worst turn 1.55 degrees a 0.01 degree step at 30 degrees off the line, against 2.73). The one line where the two projected helpers oppose (an up-facing normal leaning toward +x near 7.25 degrees) keeps its flip: no frame can turn smoothly in every direction there, and today's frame jumps 150 to 180 degrees at 8.11 everywhere. The continuity test sweeps 30 to 330 degrees and says why.
34. **(lead) Check 8 compares like with like, as check 7 now does.** The figure stands in the band, and its dark side matches the band's drawn shade within 1 in 255 (81, 89, 105 against 81.3, 88.6, 102.5); the mover's shadow lies 2 to 3 m out on a patch that sees a ray more sky (16.6 against 15.5 of 20). Check 8 judges the figure's dark side against the drawn shade at the figure's own feet, limit unchanged (6), and prints the mover's shadow beside it as a note. `sky_rays` stays 20.
35. **(lead) Check 10's stills are a new look.** Every still moved because the court is now worn stone. They go to the art director with the before and after pairs; only on the art director's SIGNED are the story 018 signed stills replaced by this story's, in the art director's name. No tolerance changes.

36. **(lead, 2026-12-14) After the art director's NOT SIGNED.** Three changes, then the art director looks again:
    - **Artefacts first.** Find and fix the near-black pixels in still 02 (303, 325; the gatehouse's left foot) and still 03 (42, 329; the walkway edge above the stair), the dark notches along the stair's open edge in still 03, and the specks on after-02's second nosing. Name each cause (a see-through gap to the void under drawn-only stone, an unlit drawn-only face, a back face) before changing anything, and add a bake-time or unit check that would have caught it.
    - **The court rolls.** `floor_roll` rises toward Section 3's look test (up to about 0.3 m over the court's long wavelengths, kept at the contact height within `contact_fade` of every wall foot and threshold). The walked floor follows the roll, so the walk shot's bob limits judge it; long wavelengths keep each frame's change small.
    - **The stair reads worn from the court.** Raise the wear to where it shows at 10 to 15 m: `line_wander` and `lip_wear_depth` up (the lip is a hollow under `proxy_hollow_width_max`, judged by ruling 30 (c)), nosings dished more at the middle of each tread than at the ends, and treads no longer equal in plan length. Every proxy limit and the world-measure check still hold; the fit loop shrinks, never widens.
    evidence.md is rewritten from the build it describes.

37. **(lead, 2026-12-14) The dark specks are corners the light bake calls buried.** No artefact is a see-through gap or a back face: each is a drawn triangle whose corners `PlaceLightBake.is_buried` marks buried and `_fill_buried` cannot fill. Two owners:
    - **The builder (worn_stone.gd):** a `corner_dirt` wedge's line corners sit 0.037 m behind the gatehouse's warped drawn face, so they are inside the wall. Dirt corners are laid in the open, in front of the wall's warped face, not on its unwarped line. Then step 2 (roll) and step 3 (stair wear) of ruling 36.
    - **The technical artist (light_bake.gd):** paving corners in the open at the rampart's foot, and at the flight's open-side foot, are called buried because the up ray meets the walkway's or a tread's top 4.1 m above. A corner in the open under an overhang is covered, not buried. `is_buried` must tell the two apart, and seen triangles must never draw all-buried corners. Add a bake-time check: a drawn triangle with every corner buried and unfilled fails the bake unless it is wholly covered by other drawn faces. Pin it on a fixture with dirt against a warped wall and paving under an overhanging walkway.

38. **(lead, 2026-12-14) Ruling 37 corrected by the technical artist's probe.** (a) Still 03's black pixels are a see-through T-junction crack along the rampart's court-side top edge near (69.6, 4.2, 46.0): `_bent_grid` cuts the walkway top in 0.5 m columns (`WALK_STEP`) and the court face in 1.0 m columns (`FACE_STEP`), and `_flat_bend` moves each corner on its own, so the walkway edge's middle vertex sits 4.3 mm off the face's top edge. Fixed in `tools/places/gate_court/place.gd`: the rampart's court and outer faces take the walkway's column split, so every top-edge vertex is shared. A builder check names any open edge (a drawn edge used by one triangle that is not on the place's outer bound) so a crack fails the bake. (b) `is_buried` has a real flaw: a solid sunk into another (the parapet's foot 0.35 m into the walkway) makes a corner inside the rampart look open, and `_fill_buried` copies its 0 into its buried neighbours. The rule becomes: buried when the up ray hits something and at least `BURIED_BACK_SHARE` (0.5) of the rays already cast from the corner first meet a face from behind; `PlaceLightCache.FORMAT` 4. The bake-time check of ruling 37 stands (a grounded drawn triangle with every corner never filled fails unless its centroid and edge midpoints are buried too). The stair-foot notches are re-scanned after these; the coordinates in ruling 37 were the rampart's court foot, not the stair's.

39. **(lead, 2026-12-14) Ruling 36's roll and wear as built.** (a) The roll is held at the contact height within `contact_fade` and grows to full over `floor_roll_reach` (3.0 m): that is what "kept at the contact height within `contact_fade`" means, and a 0.3 m roll over 0.6 m would pass 35 degrees. (b) `tread_short_max` stays 0 for this story: unequal tread lengths need the open side, the back-corner clip and the riser's open end reworked, and they go to a follow-up story. The art director judges the stair with the deeper lip, the middle dish and the wander. (c) Dirt is laid after the walls it meets (`_wall_dirt` after `_window`), and `corner_dirt`'s doc says so. (d) The dirt test must be seen failing on the old placement; the hole-rim test's drop from 4 to 3 rim corners is found, not loosened.

40. **(lead, 2026-12-14) Ruling 38 as built.** (a) The rampart takes the `WALK_STEP` column split on all six faces, not only the court and outer ones: the bottom and end faces share edges with them. Accepted. (b) The open-edge check (`PlaceOpenEdges`, step `open_edges` after `weld`) does not fail on every open edge: about 2,000 edges are open on purpose (hole rims, slab rims, stair and dirt edges). A crack is an open edge with another open edge's vertex beside it, nearer than `CRACK_REACH` (0.02 m), not at either end, unshared, and on an edge running along it (cosine at least `ALONG_COS`, 0.94). Accepted as the reading of ruling 38: it finds exactly the fault seen in still 03. (c) `is_buried` uses the back-face share (`BURIED_BACK_SHARE` 0.5); `unfilled_faults` runs at the end of the sun split; `PlaceLightCache.FORMAT` is 4. (d) With the rampart fixed, the check finds 45 cracks inside `stair #1`, each with a vertex 0 to 0.0006 m off an edge of the same call, worst at x 70.9 to 76.5, z 44.0 to 44.4. The stair in `worn_stone.gd` must share those vertices; the check is not loosened.

41. **(lead, 2026-12-14) Ruling 39 (d) and 40 (d) as found.** (a) The hole-rim count fell from 5 to 3 because the ruled fade holds the roll level within a contact of the hole, so the slabs beside it take the least bevel (`joint_width`/2, 0.045 m), and the east sliver's two rim faces sit 0.05006 m out, 0.06 mm outside the old 5 cm band. The count measured thin faces, not reach. It is replaced by a stronger check: every point 1 cm outside each of the hole's four sides, every 5 cm, lies under a drawn paving face. That test was seen failing with square rim edges set 3 cm back. Accepted. (b) The dirt test fails with `_face_push` a no-op (six corners 0.001 to 0.021 m behind the drawn face): seen red. (c) The stair's 45 cracks had two causes: risers split at their own tread's columns, and open-side strips with their own row counts. Fixed in `worn_stone.gd`; the new crack test found 98 on the old code and finds 0 now. The bake reads `open edges: 0 cracks`. (d) The bake now fails on `unfilled_faults`: 17 flat triangles of `wall #5` at y 3.85, x 58.5 to 63.0, z 48.4 to 49.0 (the rampart's walk) keep buried light though points on them are not buried. That is the technical artist's to resolve, not loosen.

42. **(lead, 2026-12-14) Ruling 41 (d) as found.** The 17 `wall #5` triangles are the parapet's foot, sunk 0.35 m inside the rampart. The first-face rule called points just under it open because most of their rays first meet the foot from the front. The rule was wrong and the check was right. A ray now counts as from behind when, over its whole length, it crosses more faces from behind than from the front (`_crossings`, at most `CROSSINGS_MOST` 16); where no solid is sunk into another, this matches the first face met. This replaces ruling 38's "first meet" wording. The new assertion (a point under a sunk parapet's foot is buried) was written after the fix and must be seen failing on the first-face rule before the story closes. The cold bake exits 0 (`open edges: 0 cracks`; 16,792 corners buried). Picture check 7 now fails ("no part of the mover's shadow lies wholly on sunlit paving", figure at 58.00, 0.05, 43.38). Its cause is to be found, not loosened.

43. **(lead, 2026-12-14) Check 7 as found, and how its patch is read.**

(a) **The first cause was the picture test's.** `_shadow_edge` kept only ground corners within 0.05 m of y 0. Since ruling 36's roll, the paving there stands 0.05 to 0.11 m up, so the edge was put 2.3 m inside the shadow. The filter now reads the place's own reach (`floor_roll + proxy_above_max`, 0.315 m). Accepted. Neither bisect moved the bake's s: the `_crossings` rule matches the first-face rule at all 179 corners, and walked-only triangles never reach the cells.

(b) **The second cause is borderline.** A joint-bevel corner at (56.27, 0.06, 39.84), 0.18 m past the patch's far end and inside the fixed `PATCH_MARGIN` read, reads s 0.96, where the flat corner at the same point reads 1.00. That bevel is the soft edge's 1-in-24 tail.

A fixed radius reads like with unlike: it takes corners whose triangles never reach the patch and can miss large slabs' corners that do. A pixel's shade comes only from its own triangle's three corners. So `_s_range` for the mover's patch and for the baked square reads the corners of every drawn up-facing triangle that overlaps the patch in plan, and no others. `PATCH_MARGIN` goes. That is exact, not looser: a corner below 0.99 whose triangle reaches the patch still fails the check.

If check 7 still fails on that reading, the figures stay (the 0.99 bar, `SHADOW_FROM`'s 0.85, which keeps the patch on the body's shadow, and the one-tone limits). The finding is reported with numbers, and still 07's figure moves along the edge line (`SHADOW_LINE_AT`) only on a further lead ruling.

(c) **Ruling 42's red run:** the sunk-foot assertion fails with the first-face rule restored. Seen red.

(d) **Near-black scan of the scratch stills, against the before stills:**

| Still | Before | After |
|---|---|---|
| 01 | 0 | 0 |
| 02 | 4 | 1 |
| 03 | 8 | 3 |
| 04 | 0 | 0 |
| 05 | 0 | 0 |
| 06 | 2 | 0 |
| 07 | 75 | 189 |

Still 07's figure moved. Its largest cluster (142 px at x 800 to 862, y 249 to 253) must be named before the art director looks.

44. **(lead, 2026-12-14) Check 7's one-tone limit on rolling paving.**

(a) **Ruling 43 (b) as built.** Read over the triangles that reach it, the mover's patch is found at (56.45, 0.06, 39.58), 2.18 m along the 3.12 m shadow, with every corner at s 0.99 or above. The 0.5 m height band stays. `PATCH_MARGIN`'s other use, the sight-line margin round the figure, is now `HIDE_MARGIN` at the same 0.25. Accepted.

(b) **The new failure compares unlike ground.** The mover's shadow (89, 97, 111) is lighter than the rampart's baked shadow (81, 88, 102), 2.8 m away at (57.83, 0.09, 42.38), by 8.4, 9.0 and 8.3 in 255. That is over `MOVER_SOFT_MAX` (8). But a full cut at each place draws 86.9, 95.0, 108.5 and 81.4, 89.4, 102.4: 5.5 to 6.1 of the gap is the two grounds' own light, from the roll's tilt and sky. The engine's soft shadow is 2.0 to 2.4.

Story 079 criterion 8's limits were set on flat paving, where both full cuts were the same. They are about the shadows, not about ground that ruling 36 now rolls on purpose. So check 7 compares each shadow against the full cut of its own ground:
- the mover's shadow within `MOVER_SOFT_MAX` above its own patch's full cut;
- the baked band within `ONE_TONE_MAX` of its own full cut (as now).

Equivalently, the mover-against-band gap, less the two full cuts' difference, is at most `MOVER_SOFT_MAX`. The limits are unchanged, and the two full cuts' difference is printed as a note. A shadow too light for its own ground still fails.

45. **(lead, 2026-12-14) Ruling 44 as built, and still 07's dark strip.** (a) Check 7 judges the mover's shadow against its own patch's full cut. It passes, and it was seen failing with 10 added to the mover's patch (12.4, 12.3, 12.0 over 8). The two full cuts differ by 5.5, 5.6 and 6.1 in 255; the mover-against-band gap less that difference is 3.0, 3.4 and 2.3. Story 079's "never darker than the wall's baked shadow" check stays as it was and passes. (b) The picture suite fails only on check 10, which is the new look for the art director. place 462, render 323, spine and render checks exit 0. (c) Still 07's largest near-black cluster (142 px) is the west gate passage's floor at x 42.0 to 43.6, z 31.2 to 31.6. It is truly shaded by the passage's north wall at z 33: 0 of 24 sun rays open at each corner, every hit on a front face 2.45 to 4.87 m out, while a corner at z 30 has 24 of 24 open. The rebuilt ray scene matches the baked s at all 18 corners there. That is cover the old still drew too light. It is not a fault, and it is for the art director to see, not to fix here.


46. **(lead, 2026-12-14) The walk's bob at sign-off.** The game designer signed. (a) `stair_upper`'s 0.0118 m (frame 1716) is 1.3 mm over 0.0105, which is about the log's 1 mm reading of the feet just as the step gap closed, and is not visible. Accepted, no fix. (b) The 1 to 2 mm of extra eye rise on court, wall_hug_45, to_stair_side and onto_walkway is the feet climbing the rolled paving this story asked for; with the feet's rise taken out, they read 0.0102 to 0.0103 m. Accepted. (c) The game designer's slope wording for the walk limits is ruled into party-movement story 017 (its ruling 6): on a frame with no step, eye rise less feet rise is at most 0.0105 m. (d) press_shut_gate (0.0189) and drop_off_walkway (0.0300) are unchanged from before the story and stay with the owed bob-formula follow-up.

47. **(lead, 2026-12-14) The art director's second NOT SIGNED.** Point 1 (specks and notches) is answered. Points 2 and 3 are not, and their asks are taken as given, in the gate court's kept wear row only:
- (a) `line_wander` 0.05 to 0.10 and `lip_wear_depth` 0.055 to 0.09; `lip_wear_back` stays 0.09, under `proxy_hollow_width_max` 0.1, so the dish is a hollow under ADR-0001 (e).
- (b) `floor_roll_scale` 0.05 to 0.12 with `floor_roll` 0.3: about an 8 m wave, slopes near 13 degrees, under `wear_slope_max_deg` 35.

The bake's checks (`proxy_fit`, `open_edges`, world measure, light) must pass unchanged. The walk is read under story 017's ruling 6 (slope wording). The art director's pass marks:
- after-05 (x 470 to 690, y 120 to 300): every nosing at least 4 px off a straight line, and no two neighbours parallel within 3 px;
- after-04 (y 430 to 520) and still 06 (y 250 to 330): one middle-distance course line in each bends at least 6 px from straight.

If a check fails at these values, the failure is reported with figures before any value is lowered.

48. **(lead, 2026-12-14) Ruling 47 (a)'s lip depth breaks the wear slope rule.** `place_wear_knobs.gd` refuses a lip steeper than `wear_slope_max_deg` (35): at most `lip_wear_back` x tan 35 = 0.063 m with the back at 0.09. A 0.09 m lip would need a back of 0.129 m, over `proxy_hollow_width_max` 0.1 (ADR-0001 (e)). The slope rule and the hollow width stay. `lip_wear_depth` is 0.062 m, the deepest lip both allow; the outline change the art director asks for is carried mostly by `line_wander` 0.10. `PlaceBuilderFixtures.WEAR_LARGEST` says it is the larger of the shipped rows' figures, so it takes the kept row's new values (`line_wander` 0.10, `lip_wear_depth` 0.062, `floor_roll_scale` 0.12), and the largest-wear world-measure test runs at them.

49. **(lead, 2026-12-14) Ruling 48 as run: two faults, both found, not loosened.** The cold bake passes (stair hollows 0.059 m, open edges 0, world measure 0). The walk holds under story 017's ruling 6, and still 07's new near-black pixels fell from 189 to 44. Two faults remain:
- (a) **The wander moves the drawn nosing off the walked one.** At `WEAR_LARGEST`, the dished lip makes a hollow 0.100 to 0.105 m wide, 0.055 to 0.061 m deep (seeds 1, 2, 3 and 1709, and the wear test's fit). On the kept row (seeds 1 and 3), a drawn face stands 0.006 m in front of its walked face. The builder keeps the drawn stone to ADR-0001 (e) for any wander: the lip's back is measured from the walked nosing and stays under `proxy_hollow_width_max`, and no drawn face stands in front of the walked face. `worn_stone.gd` clamps the wander or the dish where they meet the walked edge. No knob is lowered and no fit limit changed.
- (b) **Check 7's band corner.** A full cut would draw (76.5, 84.7, 96.7); the bake draws (81.1, 88.5, 102.2), 3.8 to 5.5 lighter, against 1. The two grounds' full cuts now differ by 15.2 to 19.4. On the steeper roll, the bake's `sun_keep` at that corner disagrees with its own sample: the cause is found (a smoothed against a face normal, a tilted slab, or the keep's reach) before any change.

50. **(lead, 2026-12-14) Ruling 49 (b) as found.** The bake was right. At the band's nearest corner (57.81, -0.04, 42.38), s 0, the full cut equals the baked light plus the keep's round-up. The picture test judged that one corner against the mean of a 0.5 m square whose corners span 73.3 to 85.3 in 255 on the 0.12 roll (mean 79.3). Face against smoothed normals moved the cut by only 0.3. The full cut is now read over the band's own pixels, each pixel taking its triangle's corners' full-sun light and `sun_keep` weighted as the shader interpolates them (`_full_cut_mean`): (80.4, 88.4, 101.6) against the drawn (81.1, 88.5, 102.2). It was seen failing with keeps planted 4 steps low. The technical artist would not edit the existing file without the owner's word, and was right not to take a lead's message as that; the lead applied the scratch file under the owner's standing approval. The mover's patch has the same one-corner flaw, so its full cut is read the same way over its own pixels, and every pixel of both patches must lie on a drawn up-facing triangle. Limits unchanged.

51. **(lead, 2026-12-14) Ruling 49 (a) as built.**
- (a) The dish's back column is placed by its plan distance from the drawn nosing (`_lip_column`), so the wander cannot stretch it past `lip_wear_back`. Measured from the walked nosing instead, the dish lost the batter's width, and its lip faces rose to 35.06 to 37.6 degrees, over `wear_slope_max_deg`. The fit check's hollow width, which is measured against the walked surface, holds at both lip backs tried, so the drawn-nosing reading is accepted.
- (b) `_clip_back` puts each tread's back corner (the riser's foot) on the walked chord from either side. The top tread's back edge and `_end_face` sit on the walked far end's chord as well.
- (c) The new test (seeds 1, 2, 3 and 7, lip backs 0.09 and 0.095) failed on the old code with exactly ruling 48's faults and passes now.

place 463, world 662, gate_court_walk 7, spine exit 0. The cold bake is OK: stair hollows 0.059 m, open edges 0, world measure 0, 79,110 triangles. The walk total holds: blocked 0, no timeouts.

52. **(lead, 2026-12-14) The art director's third NOT SIGNED, and how the look is measured.** Point 1 stands answered. Points 2 and 3 are not met, judged by eye. The art director has shown that the 4 px nosing mark cannot be met more than about 10 m from the eye inside the limits: the deepest lawful lip, 0.070 m, is about 3.6 px at 12 m. The mark is revised by the art director: at least 4 px on the lower six treads, at least 3 px above them with a visibly broken lit lip, and neighbours not parallel within 2 px. The court's mark stays: one middle-distance course line bends at least 6 px in after-04 and in still 06.
- (a) **The asks are taken, in the kept row and inside the fixed limits** (wear slope 35 degrees, hollow width 0.10 m, ADR-0001 (e) fit):
  - `lip_wear_back` 0.095 and `lip_wear_depth` 0.066 (35 degrees allows 0.0665);
  - the per-tread lip share's floor in `worn_stone.gd` from 0.6 to 0.85, made a knob (`lip_share_min`), since a look figure is data;
  - `lip_wear_band` 0.4;
  - `tread_tilt_max_deg` 2.5 for the drawn tread (the walked tread stays within 1 degree). If the fit loop shrinks the flight's tilt scale below today's, keep 2.0 and report the scale;
  - `floor_roll` 0.4 and `floor_roll_reach` 2.0.
- (b) **The marks are measured, not judged by eye.** A scratch script projects the drawn nosing lines and the paving's course-joint lines through each pose's own camera (the walk shot's pose transforms and fov) and reports, per line, its largest pixel distance from the straight line through its ends, and each neighbour pair's largest difference in direction in pixels. The figures go in evidence.md as the art director's pass-mark table. The art director signs or not on those figures and the frames together.
- (c) **The walk is read under story 017's ruling 6.** A roll of 0.4 that puts the court leg's bob over 0.0105 is reported with its figures before anything is lowered.
- (d) **If this take does not meet the marks**, the look question goes to the creative director, not to a fourth round of knobs.

53. **(lead, 2026-12-14) Ruling 52 as run: the court is met, the stair goes to the creative director.**
- (a) **The lip.** `proxy_fit` reads a hollow's width as 2b(d - 0.03)/d. At back 0.095 that allows a lip of at most 0.0633 m, and the drawn tilt lowers the lip's back 4.7 to 6.5 mm more. At tilt 2.0, lips of 0.066 down to 0.062 m give 11, 8, 4, 1 and 0 faults. The kept row's `lip_wear_depth` is 0.062, the deepest with none, and `WEAR_LARGEST` follows it.
- (b) **The tilt.** At 2.5 degrees the fit loop shrank the flight's tilt scale from 0.4437 to 0.3206, so the drawn tilt stays 2.0 as ruled.
- (c) **`lip_share_min`** is a knob (0.85 kept, 0.6 yielding).
- (d) **Measured on the built geometry.** The court mark is met: after-04's course lines bend 9.4 to 15.3 px, and still 06's 6.0 to 8.8 px. The stair mark is not: in after-05, only treads 9 and 11 reach their mark, and 4 of 10 neighbour pairs differ by 2 px or more.

Within ADR-0001 (e) and the 35-degree wear slope, the lip cannot carry the outline from the court. By ruling 52 (d) the stair's read goes to the creative director. Two answers are open: close 087 with the stair as worn as the limits allow, with story 088's unequal tread lengths carrying the outline; or reopen a limit, which is the technical director's (ADR-0001 (e)).

54. **(lead, 2026-12-14) Ruling 53 as run.**
- (a) **The far end.** At `lip_wear_band` 0.4, the stair's drawn far end stood 0.0055 m in front of the walked far end (seed 2). Fixed at its cause in `worn_stone.gd` (`_onto_walked_end`; `_walked_end_quads` is now shared with `_walked_flight`). The new test failed first (0.0053 m) and passes now. Accepted.
- (b) **The lip.** My ruling 53 (a) found 0.062 lawful on the gate court's own seed only. On the fixtures' seeds (1, 3 and the gate court fixture), on both rows, the tilt drops the lip's back about 6.5 mm and the hollows read 0.100 to 0.107 m across. So 0.062 is not lawful. The lip depth is set by a search, not by one seed: the deepest `lip_wear_depth` in 0.002 m steps at which every wear test and world-measure fixture passes, every seed and both rows, with the other kept knobs as set. `WEAR_LARGEST` follows it. No limit changes.
- (c) **The bake time.** The cold bake reads 57.5 s of steps and 59.97 s of wall clock; one run before the far-end fix read 59.3 s of steps and 61.1 s of wall clock. Criterion 6 is read on the steps figure, as every take of this story has been. The margin is too thin to build on, so story 089 (a fifth of the budget spare) goes before any further place-pipeline feature work.

55. **(lead, 2026-12-14) Ruling 54 (b)'s search, as run.**
- (a) **The yielding row's lip is 0.058**, the deepest at which every case passes.
- (b) **The kept row's (b) hollow faults clear at 0.054.**
- (c) **The kept row hides a (d) fault the lip does not move.** On seed 1, a drawn face at a riser corner by the open side (tread 7 to 8) stands 0.059 m in front of its walked face, at every lip from 0.062 down to 0.010. It comes with `lip_wear_band` 0.4 at a drawn tilt of 2.0, and goes at band 0.6 or tilt 2.5. Like ruling 54 (a)'s far end, the band moves the walked columns and a drawn corner is left on the wrong chord. It is a code fault in `worn_stone.gd`, fixed at its cause with a test seen failing first, not hidden by a knob.
- (d) **Then the kept row's lip search reruns.** The deepest lawful lip, expected near 0.054, is the kept row's value, and `WEAR_LARGEST` follows the larger of the two rows. The art director's last look was at a 0.062 lip, so the creative director is told the final lip with the frames.

56. **(lead, 2026-12-14) Ruling 55 as built.**
- (a) **The (d) fault was a chip, not a chord.** A chip's back facet on tread 7's open edge stood 0.059 m short of the riser above, its top 7 mm over the walked tread, so the fit read it as that riser's drawn face. A chip now ends at least `proxy_face_back_max` + `CHIP_BACK_GAP` (0.02 m) short of the walked riser, in plan, on every tread but the top (`_chip_end_max`). The chip stream is unchanged. The new test (kept row, band 0.4, tilt 2.0, seeds 1, 2, 3 and 7) failed first on exactly that fault. Accepted.
- (b) **The lips:** the kept row's `lip_wear_depth` is 0.054 (seed 1 faults by step: 13, 7, 2, 1, 0), the yielding row's 0.058, and `WEAR_LARGEST` 0.058.
- (c) **The walk:** wall_hug_45's bob reads 0.0106 at frame 1013, the frame the feet meet the wall. That is 0.1 mm over, inside the log's 1 mm reading, as ruling 46 (a) read stair_upper. Accepted.
- (d) **The tests:** place 465, world 662, gate_court_walk 7, movement 258 and render 323 pass; spine and render checks exit 0; only picture check 10 fails.
- (e) **The bake time:** 58.0 s of steps; story 089 stands.
- (f) **The look as measured:** in after-05, only tread 7's nosing meets the art director's mark, and 3 of 10 neighbour pairs reach 2 px. The court's mark is met (9.4 to 15.3 px; still 06 6.0 to 8.75 px).

The stair's read goes to the creative director (ruling 52 (d)).

57. **(creative director, 2026-12-14) Ruling 52 (d)'s look question, answered (A): story 087 closes with the stair as worn as the limits allow, and the flight's outline from the court goes to story 088 with a measured mark.** I looked by eye at after-05 against before-05, after-02 and after-06, at after-04, and at stills 03 and 06 against before-pictures 03 and 06, and read them with evidence.md's "Pass marks, measured" table.
- (a) **What the frames show.** The court is done. Before-05 and before-pictures 03 and 06 show a plane. After-04, after-05's foreground and stills 03 and 06 show coursed, settled stone that swells, and the figures agree (after-04 9.4 to 15.3 px, still 06 6.0 to 8.75 px, against 6). Close up, the stair is worn: after-02's nosings dip and kink at the walking line, and after-06's run out of line. From the court the art director is right: after-05's flight still reads as an even sawtooth, with 1 of 12 nosings and 3 of 10 pairs at the mark.
- (b) **Why no limit is reopened (not B).** What reads as a ruled sawtooth from 9 to 14 m is the flight's outline, the line of tread ends and risers against the wall. It is not the nosing's lip. From the court the lip is seen nearly edge on. By the art director's own figures, the deepest lip the 35 degree rule allows at a 0.10 m hollow (0.070 m) comes to about 3.6 px at 12 m, and the lawful 0.054 m is under 3 px. ADR-0001 (e)'s 0.03 m sink is what keeps the party's feet on the drawn stone. Spending it for a pixel or two on a line that does not make the sawtooth would trade trust in the walk for detail, and Pillar 5's design test picks staging over detail. The art bible says the same thing in its own terms (Section 3, Environment geometry): when wear could be shown on a surface or in an outline, choose the outline. Story 088 changes the outline itself. The 0.054 m lip (ruling 56 (b)) is accepted as this story's stair wear.
- (c) **How 087 is signed.** The art director signs or refuses under Section 3 on: the court's roll, against its measured mark; and the stair's wear (no tread level, no nosing ruled straight, risers that vary, the flight built up against its wall) in the close views after-02, after-03 and after-06. After-05's nosing figures stay in evidence.md as measured figures, not as a pass mark. Point 2 is no longer this story's to meet from the court. On SIGNED, story 018's signed stills are replaced by `stills/01..07` in the art director's name (ruling 35). The lead sends this ruling back to the art director for that sign-off.
- (d) **Story 088's mark is on the outline, not the nosings.** I have not given story 088 ruling 52's nosing marks as offered. Story 088 leaves the lip and the walked nosing where they are, so those marks would stay near 1 of 12 whatever it builds, and it would loop as this story did. The criterion added to story 088 measures the sawtooth itself, through the same camera, by ruling 52 (b)'s method, at the art director's own thresholds (4 px on the lower six, 3 px above, 2 px between neighbours). The nosing figures are recorded beside it for comparison. The figures are the art director's: the art director may revise them before story 088's build starts, as in ruling 52, and not after it starts.
- (e) **If story 088 misses its mark** at the largest `tread_short_max` that `proxy_fit` and `open_edges` allow, the figures come to the creative director before any further round of knobs. Any limit weighed then is the one that bounds the tread's open end, not the lip.
- (f) **Order.** Story 089 still goes before story 088 (ruling 54 (c)).

This ruling is right if story 088's retaken after-05 meets the outline mark with the lip still at 0.054 m, and the art director signs that the flight reads uneven from the court.


58. **(lead, 2026-12-14) Signed; two criteria still to measure.** The art director signed under ruling 57 on the court's roll and the stair's close-up wear. Story 018's seven signed stills are replaced by this story's `stills/01..07` (ruling 35), and story 018's evidence.md says so. The game designer signed the walk (ruling 46). Still 07's 60 near-black pixels at the passage's foot are cover; a later story that lights the passage floor traces them first. The stair's outline from the court is story 088's, and the bake's time margin is story 089's, which goes first.

59. **(lead, 2026-12-14) Not closed yet.** Two criteria have no figure on this build: "Deterministic" (the gate court baked twice, byte for byte) and the worst view on the walk (ADR-0013 Decision 5: 300,000 primitives and 1,000 draw calls). They are measured before the story closes.

60. **(lead, 2026-12-14) Done.**
- (a) **Deterministic.** Three bakes (on disk, warm, cold) hold the same 69 files, and all are identical except four:
  - the 7 to 16 bytes of each packed scene's `node_ids` (the engine's pack-time ids, as recorded before);
  - the report's timing lines.
  Every random draw in the new builder code comes from `seed_for`.
- (b) **Worst view on the walk:** 80,150 primitives and 10 draw calls (frame 73, with the shot's two arrival marks), against 300,000 and 1,000. No figure exists from before the story.
- (c) **The cold bake** on this run is 56.0 s of steps and 58.4 s of wall clock.

Every criterion is met. The stair's outline from the court is story 088's. The bake's margin is story 089's, which goes first.
