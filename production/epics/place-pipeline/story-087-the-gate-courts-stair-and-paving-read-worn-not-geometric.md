# Story 087: The gate court's stair and paving read worn by feet and weather, not geometric, and still walk and measure as before

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/builder/`, `tools/place/data/`, `tools/places/gate_court/`)
> **Type**: Visual/Feel
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the level designer from the art director's note on movement story 017's evidence)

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

- [ ] **Before pictures first.** **GIVEN** today's bake, before any change, **THEN** the walk shot (`tests/integration/app/gate_court_walk_shot.gd`) is extended with staged poses (`Movement.place_at`, fixed feet, yaw and pitch, written in `stamp.txt`) that match frames ac2-04, ac2-06, ac2-07 and ac2-09 and add two more: the stair from the court at pitch -10 degrees, and the treads from the stair head looking down at pitch -30 degrees. The six "before" frames are retained in `production/qa/evidence/place-pipeline-story-087-worn-stair-and-paving/` as `before-NN-*.png`.
- [ ] **After pictures.** **GIVEN** the change baked, **THEN** the same six poses are shot as `after-NN-*.png` beside them, same size and card, and `evidence.md` lists each pair with what changed.
- [ ] **Art director signs.** **GIVEN** the six pairs, **THEN** `art-director` signs `evidence.md` against Section 3: no tread level, no nosing ruled straight, risers that vary, the flight reading as built up against its wall, the paving reading as courses of settled stone that roll, never a plane, and every outline still reading as stair and court. A refusal names the knob or call to change; the story stays In Review.
- [ ] **The world's measure lists nothing.** **GIVEN** the gate court baked with the change, **THEN** the report's world-measure lines end `0 breaks of rule 25`, with `fail_bake` true, and no figure in `place_measure_knobs.json` or `movement_tuning.json` was changed.
- [ ] **Every new face is walkable or wall.** **GIVEN** a fixture place built from `stair()`, `paving()` and `corner_dirt()` at every row's largest figures, **THEN** every face with normal y above 0.5 is at most `wear_slope_max_deg`, no riser exceeds min(`step_height`, smallest `agent_max_climb`) less `riser_margin`, no riser overhangs its tread, the risers sum to the rise and the goings to the run within 0.005 m, and the world-measure check on it lists nothing. A `riser_spread` set past the limit is refused by the builder by name.
- [ ] **The walker still walks it.** **GIVEN** movement story 017's walk shot rerun on the new bake, **THEN** `WALK total walkable_blocked=0`, no leg times out, `most_roll=0.000000`, one landing (the drop), and the stair legs keep the same bob limits as story 017's evidence: the bob changes by at most 0.0105 m a frame on the stair and on the court (read as the evidence reads it, lift less step smoothing's gap), and the eye's largest rise a frame is at most the largest riser times (1/60) / `step_smooth_time` plus 0.0105 m (0.073 m at today's 0.30 m riser).
- [ ] **The walls still hold.** **GIVEN** the new paving and dirt at the wall feet, **THEN** `bash tests/run.sh gate_court_walk` passes (story 085's 45 degree slide along the east wall, no STUCK event), and story 086's wall-press check lists nothing if it has landed.
- [ ] **Creatures still path.** **GIVEN** the new bake, **THEN** navigation for every size class still joins the court to the walkway over the stair (story 017's creature path across the cell border still runs), and the report's navigation lines are listed before and after.
- [ ] **Inside the place budget.** **GIVEN** the report before and after, **THEN** `evidence.md` lists output triangles, collision triangles and each step's seconds, and: a cold bake (light not reused by hash) of the gate court stays within ADR-0001 Amendment 2026-12-14 (d)'s 60 s; collision stays under ADR-0020 Decision 8's `place_collision_triangles_max` (1,000,000) and inside `collision_chunk_max`; the worst view on the walk stays within ADR-0013 Decision 5's 300,000 primitives and 1,000 draw calls; and drawn triangles grow by at most 40,000 (from 53,270), this story's own starting cap. Over the cap, the first lever is drawing joints and chips as non-solid detail (open question 3), then coarser courses.
- [ ] **Deterministic.** **GIVEN** the gate court baked twice, **THEN** the outputs are byte for byte the same, and every new call draws chance only from `seed_for` (`seed_names()` lists the call names).
- [ ] **Story 018 stays signed or is re-signed.** **GIVEN** `bash tests/picture/run_picture.sh places_gate_court`, **THEN** it passes; any reference still that changes is re-taken only with the art director's signature in this story's `evidence.md`, and the marks the bake snaps to the ground (report) move by no more than 0.1 m.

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
**Status**: [ ] Not yet created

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
