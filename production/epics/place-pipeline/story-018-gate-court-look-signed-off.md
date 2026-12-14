# Story 018: `gate_court` reads as baked light and haze in vertices on the project's shaders, and the art-director signs its stills

> **Epic**: Place pipeline
> **Status**: Done (art-director SIGNED the third resubmission, 2026-12-14)
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

Stills of the first real place at five eye positions (arrival, the gate from inside, the court from the stair's top, the walkway, a doorway with haze fading), 960 by 540, as the period-rendering stories keep them. The sun stands at least 20 degrees off the main path (period-rendering story 016 ruling 2).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the five stills, **THEN** each is retained and `art-director` signs `evidence.md`: baked shade is darkest in recesses and where things meet the ground, no hard-edged designed shadow, joints and tops are not dead straight, the doorway fades into its neighbour's haze without a step.
- [ ] **GIVEN** a figure-sized caster on the court, **THEN** its shadow falls on the baked ground and its dark side takes the shadow tone, never black.

---

## Implementation Notes

- A failed sign-off names the kit story to fix; this story stays In Review.

---

## Out of Scope

- None.

---

## Files

- `tests/picture/places_gate_court_picture.gd`
- `production/qa/evidence/place-pipeline-story-018-gate-court-look/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained stills in `production/qa/evidence/place-pipeline-story-018-gate-court-look/` with `art-director`'s sign-off in its `evidence.md`; the picture test passing under `bash tests/picture/run_picture.sh`.

**Status**: [x] Created and passing, 2026-12-14, Godot 4.7.2 (sign-off pending). `bash tests/picture/run_picture.sh places_gate_court`: PICTURE PASS, 26 checks, exit 0. Stills and `evidence.md` in `production/qa/evidence/place-pipeline-story-018-gate-court-look/`.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Depends on (the art-director's criterion 5, a mover's shadow in the region's shadow tone; lead ruling 9): `production/epics/place-pipeline/story-079-shadow-tone-per-corner.md`, which builds ADR-0001 Decision 6 as revised 2026-12-14 (`sun_keep` per corner). The seventh still is retaken after it lands.
- Unlocks: none (a later epic's stories use it)

## Builder notes (2026-12-14)

The owner auto-approves; every call below was made by the builder and is recorded here.

**What was wrong with the first frame** (story 017 ruling 8, looked at): the frame was pale and flat because (1) the sun stood almost straight behind the arrival's eye (yaw 225 against a road heading about yaw 50: about 5 degrees off the path, where period-rendering story 016 ruling 2 asks at least 20), so every face the arrival sees took the same sun; (2) the faces turned from the sun took sky light only (about 0.15), with no bounce, so in the court they went near black (still 05's vault measured 2 in 255); (3) the haze took 17.6 percent at 30 m, over the art bible's 15 percent Near row; (4) the gatehouse and the rampart were built as true boxes (dead straight edges and level tops); (5) a row of black vertices under the ground at every wall's foot was drawn up into the visible wall by the `s` splits as a row of dark teeth. No textures exist, so the stills stay clay stills (white under baked light); that is story 029's and the kit stories'.

**Fixes** (place script, kit and the bake's light and haze settings; chance only from `seed_for` through the builder's `warp`; no engine light in a cell; the bake stays deterministic):
- `assets/places/gate_court/layout.tscn`: knob `sun_yaw` 225 to 135 (pitch 30 kept). The sun now stands about 85 degrees off the road to the gate, from the south-east: the arrival sees the gatehouse front in shade with its south face lit (a dark threshold frame), the court is crossed by the rampart's and east wall's soft shadows. The only edit to the layout; the owner may move it back.
- `tools/place/bake/light_bake.gd`, `place_light_knobs.gd`, `tools/place/data/place_light_knobs.json`: a **ground bounce**. A sky ray below the horizon that hits something brings back `bounce_albedo` (0.3) of open ground's full-sun light; it is part of the sky part, so a mover's shadow never takes it. A wall turned from the sun, the vault and the stair's risers now sit in the shadow tone, never near black; a floor facing up is unchanged (no ray below its horizon). `bounce_albedo` 0 is story 008's bake exactly. This answers story 008's "Lead ruling needed" on faces looking down. `sun_rays` 10 to 24: the baked shadow's edge on the court stepped in tenths and showed a staircase; it is now smooth (bake 17 s, light step 1.5 s).
- `tools/place/bake/manifest_writer.gd`: the stand-in haze curve 1.15 to 1.35 (reach 125, most 0.93 kept): 0.136 at 30 m, 0.252 at 50 m. Story 037's per-place presets replace the stand-in.
- `tools/place/data/place_builder_knobs.json`: `wall_foot_sink` 0.6 to 0.35, so a 5.3 m curtain wall's first row of vertices stands about 0.13 m above the ground and is lit in the open; the teeth at the walls' feet are gone, leaving a thin even contact line.
- `tools/places/gate_court/place.gd`: the gatehouse's shell is moved by the builder's `warp` (`GATE_BEND` 1.0), fading to nothing within 1.5 m of the passage's section so the arch ring stays on the passage's true faces and the portcullis fits; the rampart is moved sideways only (`RAMPART_BEND` 0.8, walkway kept level for the walk), fading to nothing along the stair; both carry a vertex row 0.12 m above the ground (`FOOT_ROW`); the paving and the ground take a contact row 0.5 m out from every wall's foot and no grid row in the 0.9 m beside it; the window pane follows the bent wall 0.06 m off it.

**Caster.** ADR-0014's figure shader (`spatial_char_mover`) is not built, so the picture test stands a 1.8 m capsule on the court through `spatial_env_baked`: its light is the ground's under its feet on the sun side and `shadow_keep` of it (in the shader's light space) on the side away, `s` 0, the ground's haze colour, casting the engine's shadow. Measured: its shadow keeps 0.669, 0.701, 0.758 of the ground's light beside it against `shadow_keep` 0.635, 0.671, 0.729; its dark side draws (138, 142, 147). When the figure shader lands, the test should draw a real figure.

**Doorway.** Both rooms take the place's haze (story 017 ruling 4: one opening while the passage shares the air), so there is no fade to see; the criterion is met by construction and measured in the bake: no edge within 4 m of the passage changes its baked haze colour (0.00 in 255). Giving the passage its own darker haze would add the inner mouth's opening and change story 017's count; at 7 to 15 m the haze takes 3 to 8 percent, so a darker room colour would move the picture by a few steps in 255 at most. Not done.

**The lamp (story 017 ruling 3): gate court does not need a baked lamp call.** The window is high on the gatehouse's court face, which the new sun lights directly; at the place's one fixed daylight hour light baked round the pane would be lost under the sun's. No ADR-0001 amendment is proposed by this story. The first place with a lit window or brazier under cover or in shade (a sunken temple, an enclosed room) needs one; ADR-0001 Decision 6 already says fires and lit windows are baked into the light, but the builder has no call for it.

**Seen failing first.** The picture test's first run on story 017's state failed 6 of 26 checks: the haze at 30 m (0.176), 01 flat (5th to 95th percentile 50 in 255), black in 02 (18) and 05 (2), and two checks of the test's own first form (the doorway's pixel metric, replaced by the baked-colour check because the pixel difference moves with the lit colour behind the haze, and the figure's dark-side floor, worked in display values where the shader keeps light values). The bounce's unit test was seen failing with the bounce switched off (`least gain 0.0000, bounce 0.2456`), then restored.

**Tests run (2026-12-14, Godot 4.7.2):** `bash tests/picture/run_picture.sh places_gate_court`: PASS 26 checks. `bash tests/picture/run_picture.sh place_cells_written`: PASS 3 checks. `bash tests/run.sh place_light`: 14 passed (one new). `bash tests/run.sh places`: 219 passed, 19 suites. `bash tests/run.sh gate_court_walk`: 5 passed (the walk, the stair, the walkway's end, the fall, the border path all still hold after the bends). `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .` exit 0. The bake's warnings are the two story 017 lists (the shadow ratio's spread, now 0.579; no benchmark route).

**Files**: new `tests/picture/places_gate_court_picture.gd` (+ `.uid`), `production/qa/evidence/place-pipeline-story-018-gate-court-look/` (six stills, `stamp.txt`, `evidence.md`); changed `tools/places/gate_court/place.gd`, `assets/places/gate_court/layout.tscn` (sun_yaw), `tools/place/bake/light_bake.gd`, `tools/place/bake/place_light_knobs.gd`, `tools/place/data/place_light_knobs.json`, `tools/place/data/place_builder_knobs.json`, `tools/place/bake/manifest_writer.gd`, `tests/unit/places/place_light_test.gd`.

Lead rulings needed:
- Lead ruling needed: the ground bounce in the light bake. It is still sun and sky light baked in vertices (ADR-0001 Decision 6), so it is read here as inside the ADR; if the lead reads it as a change of Decision 6, the amendment line is: "A sky ray below the horizon that hits a surface brings back `bounce_albedo` of open ground's full-sun light, as part of the sky part."
- Lead ruling needed: `shadow_keep` is the largest open-ground ratio (ADR-0001 Decision 6), and on rolling ground tilted from the sun that ratio is high (0.635 red), so a mover's shadow on the flat court keeps two thirds of the light and reads light. The spread warning (0.579) says the same. The art-director judges still 06; if it is too light, the rule (largest ratio) is ADR-0001's to revisit, not this place's.
- Lead ruling needed: the shared figures changed for every place (only gate court and the fixtures bake today): `bounce_albedo` 0.3, `sun_rays` 24, `wall_foot_sink` 0.35, stand-in `haze_curve` 1.35. Story 037 should carry the haze per place.
- Lead ruling needed: the layout's `sun_yaw` was changed by the builder (225 to 135) to meet the 20-degree rule; the owner may set it back or elsewhere off the path.
- Lead ruling needed: the art-director signs `evidence.md`. Faults the builder sees and leaves for that judgement: clay stills (no textures); a thin contact line at the walls' feet, not a wide band; thin dark seams at inside corners where wall ends meet (kit story 041 or 049 would own them); flat shaded faces.

## Lead rulings (2026-12-14, after build)

1. The ground bounce is inside ADR-0001 Decision 6: it is sun and sky light baked into vertices, counted as sky light. The next ADR-0001 revision adds the builder's line ("A sky ray below the horizon that hits a surface brings back `bounce_albedo` of open ground's full-sun light, as part of the sky part.") so the rule is written down, not inferred.
2. No baked lamp call for gate court; no ADR-0001 amendment. The first place with a lit window or a fire in shade or under cover adds the builder call.
3. The four shared figures (`bounce_albedo` 0.3, `sun_rays` 24, `wall_foot_sink` 0.35, haze curve 1.35) are accepted for every place. Story 037 takes over haze per place.
4. `sun_yaw` 135 in the layout is accepted; it meets period-rendering story 016 ruling 2.
5. The shadow-lightness question (still 06) and the thin contact line and corner seams go to the art-director's sign-off. A failed sign-off names the kit story to fix, as the story says.
6. The lead looked at stills 01 and 03: clay surfaces, the gatehouse lit on its south face and shaded on the front, soft-edged wall shadows across the court, the haze much lighter than story 017's first frame.

## Lead rulings (2026-12-14, after the art-director's sign-off)

The art-director did not sign (see `evidence.md`): criteria 1, 3 and 5 fail; 2 passes; 4 passes only because both rooms share one haze.

7. This story takes, before the stills are retaken: the dashed wall-foot line (still 05); a `FOOT_ROW` for the parapet's foot on the walkway (still 04); a vertical wobble on the parapet top that leaves the walkway level; the gatehouse bend faded without straight creases, its cracks (specks and dots) closed, and a second shorter wave added.
8. A seventh still is added: the figure half in the rampart's baked shadow and half in sun, on the same paving.
9. The mover's shadow tone is ADR-0001 Decision 6's rule. The technical director revises it and writes the place-pipeline story that changes story 008's `shadow_tones` step; this story's criterion 5 waits on that story.
10. Soft corner and wall-foot darkening goes to kit story 049, and corner seams to kit story 041; a foot row for every piece goes into 041's contract and into 044 for the rampart. These do not block this story's other criteria.
11. The shared-haze ruling for a covered passage (story 017 ruling 4) is looked at again when story 037 lands.

## Builder notes (rework, 2026-12-14)

The owner auto-approves; every call below was made by the builder under lead rulings 7 and 8 and is recorded here. The mover's shadow tone, `shadow_keep` and the shadow tones step were not touched (ADR-0001 Decision 6 revised; story 079).

**Why the wall-foot line broke into ticks (05).** A light sample that starts inside closed masonry or under the ground (a wall's sunk foot row, paving run in under a wall) took black light. The triangles that cross a wall's foot interpolated that black into the seen face and paving, and the sun splits (step 7, every grounded surface) bisected those quads along their diagonals, giving a vertex at about -0.12 m in the middle of each 0.5 m column. At ground level the brightness therefore dipped once per column: a V-shaped tick. The same buried black under the parapet, with the parapet's first row falling anywhere from just under the walkway to 0.13 m up, made the blotches in 04.

**Fixes.**
- `tools/place/bake/light_bake.gd`: a sample is buried when the ray straight up from its start first meets a face from behind (`TriangleMesh.intersect_segment`'s `face_index`, probed on 4.7.2: the returned `normal` faces the ray, so the builder triangle's own facing is read instead). A buried corner takes the light and `s` of the darkest open corner next to it along its triangles' edges, over triangles facing within `smooth_degrees`, in up to 6 rounds. A mean of the neighbours was tried first: it drew lighter light in from farther out, one stripe per column, at the parapet's foot. The darkest neighbour is the one nearest the masonry. Deterministic: it reads only the mesh, in corner order. The light step's report line now counts buried and filled corners (gate court: 12,411 buried, 9,701 filled).
- `tools/place/builder/place_builder.gd`: `wall()` takes `foot_row` (a row that high above the line, the rest even to the top) and `top_wobble` (replaces `wall_top_wobble` for that wall). Both default to the old behaviour, so no shared figure changed.
- `tools/places/gate_court/place.gd`: the curtain walls and the parapet take `FOOT_ROW` 0.12. The parapet's top spreads over `PARAPET_WOBBLE` 0.35, and the walkway floor stays level (now sampled at `WALK_STEP` 0.5). The gatehouse is rebuilt as one shared lattice per face (`_gatehouse`, `_arch_strip`, `_even`), with even 1 m columns above the crown (the narrow arch columns left a tone seam), so no part of a face meets another at a T-junction: the creases and specks of 02 are gone. The bend now fades over `BEND_CLEAR` from the passage room's section box (from the vault, bent spandrel cells entered the passage room and the room check refused the bake). A second wave (`GATE_WAVE` 0.6 at `GATE_WAVE_SCALE` 3, `GATE_WAVE_RISE` 2) is added. The vertical bend grows only from `FOOT_ROW` over `FOOT_FADE` 1 m. The court face stands `GATE_PROUD` 0.3 m into the court, and the two west walls run `WALL_INTO_GATE` 1 m on into the gatehouse. The dots in 05 were the walls' black end faces seen through an open, coplanar joint, and a closed step was the only joint that the two different warps cannot open. The paving now runs in under the gatehouse except under the passage and its room's side margins. The window follows the court face.
- `tests/picture/places_gate_court_picture.gd`: still 07 (lead ruling 8). The figure stands on the rampart's baked shadow edge, found from the cells' `s` along a line `SHADOW_LINE_AT` 0.35 across the court, and is seen from 5 m along the edge and 3 m into the sun. Its tones are noted, not checked (story 079 owns the check).

**Seen failing first.** The new light test (`test_ground_run_in_under_a_closed_block_takes_its_open_neighbours_light_never_black`) failed with the fill call switched off (ground under the block black) and passes with it. The two new builder tests (`foot_row`, `top_wobble`) were written with the new parameters, so the only failure seen before the change was a parse failure, which is weak evidence.

**Tests run (2026-12-14, Godot 4.7.2):** `bash tests/picture/run_picture.sh places_gate_court`: PICTURE PASS, 29 checks. `bash tests/run.sh place`: 336 passed, 0 failed. `bash tests/run.sh gate_court_walk`: 5 passed. `bash tools/ci/spine_check.sh .` and `bash tools/ci/render_check.sh .` exit 0. `godot --headless --path . -s res://tools/bake_all.gd`: Result OK, with the two known warnings (the shadow ratio's spread, now 0.5395; no benchmark route). All seven stills were retaken from this state and looked at. `evidence.md`'s builder part was rewritten; the art-director's first sign-off is kept as written, and a blank "art-director sign-off (resubmission)" section was added.

**Files**: changed `tools/place/bake/light_bake.gd`, `tools/place/bake/place_bake_steps.gd` (report line), `tools/place/builder/place_builder.gd`, `tools/places/gate_court/place.gd`, `tests/picture/places_gate_court_picture.gd`, `tests/unit/places/place_light_test.gd`, `tests/unit/places/place_builder_shapes_test.gd`, the six stills, `stamp.txt`, `evidence.md`; new `07-figure-at-shadow-edge-960x540.png`. The layout was not edited.

**Left, as seen in the stills.** The walkway's open edge is still a ruled level line (04; the walkway must stay level for the walk; the rampart is kit story 044's). A faint shading tone change follows the edge of the gatehouse's flat zone right of the arch (02); it is not geometry. The proud step's return reads as a narrow dark recess (02, 03, 05, 07). Fine streaks in the baked shadows' fall-off (03, 04) are criterion 2's advisory, `sun_rays`. The walls now meet the ground with no dark line at all, so the deepening there is wholly story 049's.

Lead rulings needed:
- Lead ruling needed: the buried-corner fill changes the light bake for every place (gate court and the fixtures today). It is still sun and sky light baked in vertices (ADR-0001 Decision 6); read here as inside the ADR. If the lead reads it as a change, the line is: "A corner whose sample starts inside closed geometry takes the light and `s` of the darkest open corner next to it on the same face."
- Lead ruling needed: the fill moved `shade_light` (0.195, 0.2145, 0.247 to 0.21, 0.231, 0.266), because the black buried paving under the walls no longer counts as open ground in shade. `shadow_keep` is unchanged, as it must be: by the mediant, a filled corner's ratio never exceeds its neighbours'. The tones step itself was not touched. Story 079 should take this as its starting figure.
- Lead ruling needed: the gatehouse's court face now stands 0.3 m proud of the curtain walls, a change of form made to close the joint. The art-director judges it in 02, 03, 05 and 07.
- Lead ruling needed: the walkway's open edge (criterion 3(a)) is left level, for kit story 044 or a later gate court pass.


## Lead rulings (2026-12-14, after the rework)

12. The buried-corner fill is inside ADR-0001 Decision 6 (light baked into vertices, deterministic); the next ADR-0001 revision adds the builder's amendment line from the rework notes.
13. `shade_light` 0.21, 0.231, 0.266 is accepted; story 079 starts from these figures.
14. The gatehouse's court face standing 0.3 m proud is accepted as a change of form; the art-director judges it at resubmission.
15. The walkway's open edge stays level for the walk; kit story 044 or a later gate court pass takes its wear.
16. Resubmission to the art-director waits on story 079, so all five criteria are judged on one set of stills. Still 07 already shows the gap 079 closes (mover's shadow keeps 0.623 of sun, the baked shadow 0.124).
17. The lead looked at still 02: one continuous bent gatehouse face, no creases or specks, clean wall feet. The shaded vault inside the arch shows a stepped edge; the art-director should judge it.

## Lead rulings (2026-12-14, after the art-director's resubmission sign-off)

The art-director did not sign the resubmission: criterion 2 fails on a stepped shadow edge in the vault inside the arch (stills 02, 07); criteria 1, 3, 4 and 5 pass for what this story owns.

18. This story takes a second rework: the vault's stepped edge (finer sun split where the sun's soft edge is narrow, story 008's `sun_share_edge` step, or a finer vault lattice; the builder chooses and records), with the dashes in still 04 and streaks in 03 if the same cause; `GATE_PROUD` raised to about 1 m so the return reads; and the place's shade lifted so a full cast shadow on open clay sits at about half to three fifths of the sunlit value (about 85 to 100 in 255), recesses deeper but never past the region's tone (art bible Section 4). The shade lift is a shared bake figure change (story 008's sky and sun figures) and story 079's bound must still hold. All seven stills are retaken.
19. The shade patch under cover drawing about 19 in 255 on the passage floor, under the never-black floor of 20, goes to the technical director with ADR-0014 Decisions 7 and 9 and ADR-0002 Decision 7.
20. The darker tone is right in kind (one shadow language, cool shade under a warm sun); it must not go back to 0.64.

## Builder notes (second rework, 2026-12-14)

The owner auto-approves; every call below was made by the builder under lead rulings 18 to 20 and is recorded here.

**1. The vault's stepped edge is the portcullis, not the bake.** After the finer split below, the steps in 02 (about x 440 to 500) and 07 (about x 820 to 875) were unchanged. Enlarged, their edges are pixel-hard verticals and horizontals, never a Gouraud fade. A probe of the baked cells found the vault split to 0.125 m columns near the inner mouth, with no edge there jumping more than 0.5 of `s`. The cells do not cast the engine's shadow (`cell_writer.gd`, `cast_shadow` off), so the cut cannot draw an edge on them. The steps are the shut portcullis's stepped head (`GATE_HEAD`: three timber rows over the leaf), seen through the passage in the vault's flat dark clay tone. They show where the gate is shut (02, 07) and not where it is lifted (05). The art-director's reading of a narrow soft edge on the vault was right about the bake, but it is not what this still shows. The portcullis is left as built: its shape is story 017's and the part's. On textured timber against stone it should stop reading as a shadow.

**The finer split (built, tested, on).** `PlaceSunSplit.split` takes `step` and `least`. An edge whose `s` changes by more than `sun_share_step` (0.5) is split until it is no longer than `sun_share_least` (0.0625 m), on top of story 008's 0.5 m rule. Edges with a buried end (`PlaceLightBake.vertex_buried`: ground run in under a wall, never seen) are left to the old rule alone; without that, every sunlit wall's foot was split under the masonry (a fixture doubled from 2,011 to 4,049 vertices). `largest_jump` and the step's report line give the largest change of `s` across an open edge over `least` (gate court: 0.500 walkable and grounded). The 04 "dashes" are now soft smudges that follow the parapet's wobbling top (a real soft shadow). 03's fine streaks remain (`sun_rays`, advisory). Cost: gate court's bake went to 54 s (`sun_split_walkable` 28.5 s, `sun_split_other` 12.1 s); the split steps add 13,313 vertices. 52,902 triangles are drawn for the whole place, against ADR-0013's 300,000 per view.

**2. `GATE_PROUD` 0.3 to 1.0 m** (`tools/places/gate_court/place.gd`), wider than both warps together. The paving takes a contact row `CONTACT` out from the proud face (`_gate_hi.x + CONTACT`, its gap kept clear). The return reads as one face from foot to top (02, 03, 05, 07). `gate_court_walk` passes 5.

**3. The shade lift (shared figures, `tools/place/data/place_light_knobs.json`).** Sky (0.30, 0.33, 0.38) to (0.40, 0.44, 0.505), its hue kept (times 1.33). Sun (0.80, 0.76, 0.66) to (0.60, 0.54, 0.41). Sunlit open ground at gate court's pitch (sky plus half the sun) is held at (0.70, 0.71, 0.71) per channel, the value the art-director accepted (about 160 on clay). So only the shade moves, at the sky's own cool hue. The bounce (0.3 of that sunlit light) is unchanged. A consequence: the sun is warmer (red over blue 1.46, was 1.21), so faces turned to the sun read warmer (01's south face). Measured on clay in still 07: the rampart's full baked shadow is (82, 89, 103), luminance 88, against (160, 160, 156): 0.553 in display luminance (per channel 0.512, 0.555, 0.658). It was 0.406 at (61, 68, 78).
- Story 079's bound holds: the mover's shadow is 5.6, 6.2, 4.4 lighter than the baked shadow, never darker, within ruling 1's 8. The full-cut line is within 1. The dark side is within 2.2.
- `shadow_keep` is (0.2588, 0.3137, 0.4314), not 0.64 (ruling 20). `sun_keep` stays per corner. `shade_light` is (0.20, 0.22, 0.2525).
- Region tone. Gate court has no region in the layout or the epic. Read here as Sanctuary (open air) with the passage as Enclosed ground. As a share of Lichen grey's luminance, Section 4's tones are Sanctuary `#505860` 0.555 and Enclosed `#283028` 0.29. The cast shadow at 0.553 already sits at the Sanctuary share, so recesses "deeper but never past the region's tone" cannot both hold if the tones are read as shares of the sunlit value (the art-director's frame). Measured 1st percentiles over sunlit paving: 0.29 to 0.48 in the court's stills, 0.22 in the passage (05). Not enforced by a check.

**Seen failing first.** `test_a_narrow_soft_edge_is_split_finer_until_no_edge_over_the_least_jumps_more_than_the_step` failed on a stub that took the new parameters and ignored them: an edge jumped 1.00, nothing was added. Its first fixture (a 0.4 m kerb on the lattice) failed for the wrong reason (jump 0.00) and was moved. `test_a_wide_soft_edge_is_not_split_past_sun_share_edge_by_the_step` failed (4,049 against 2,011) until buried ends were left out. Picture check 9 failed on the old figures at 0.406, then passed at 0.553.

**Tests run (2026-12-14, Godot 4.7.2):** `bash tests/run.sh place`: 351 passed, 36 suites. `bash tests/run.sh render`: 323 passed. `bash tests/run.sh gate_court_walk`: 5 passed. `tools/ci/spine_check.sh .` and `render_check.sh .` exit 0. `godot --headless --path . -s res://tools/bake_all.gd`: Result OK, one warning (no benchmark route). `places_gate_court`: PICTURE PASS, 47 checks. Stills retaken with `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/places_gate_court_picture.gd -- --stills` (the runner passes extra arguments to the engine, not the script). All seven were looked at. `evidence.md`'s builder part was rewritten, both art-director sections were kept, and a blank "art-director sign-off (second resubmission)" was added.

**Files**: `tools/place/bake/sun_split.gd`, `tools/place/bake/light_bake.gd` (`vertex_buried`), `tools/place/bake/place_light_knobs.gd`, `tools/place/bake/place_bake_steps.gd`, `tools/place/data/place_light_knobs.json`, `tools/places/gate_court/place.gd`, `tests/unit/places/place_light_test.gd` (two tests), `tests/picture/places_gate_court_picture.gd` (check 9, notes), `assets/baked/gate_court/` (rebaked), the seven stills, `stamp.txt` and `evidence.md`.

Lead rulings needed:
- Lead ruling needed: the vault's "stepped edge" is the portcullis's stepped head (geometry). Either the art-director re-judges criterion 2 on that reading, or the portcullis's head changes (story 017's part, or a later gate court pass).
- Lead ruling needed: the finer split is a change to story 008's steps 5 and 7, inside ADR-0001 Decision 6 by the builder's reading. If it is a change, the amendment line is: "An edge across which `s` changes by more than `sun_share_step` is split until it is no longer than `sun_share_least`; an edge with a buried end is not." It roughly triples gate court's bake time (about 17 s to 54 s) and no longer answers a visible fault here. Setting `sun_share_step` to 1.0 turns it off without code changes; the lead decides.
- Lead ruling needed: the shade lift moves story 008's shared sky and sun figures. Sunlit ground is held per channel, so the sun is warmer. The art-director judges the warmer sunlit faces.
- Lead ruling needed: "recesses never past the region's tone" cannot hold with a cast shadow at about 0.55 if Section 4's tones are read as shares of the sunlit value. The art-director should say how the tone is measured, and which region gate court is in.

## Lead rulings (2026-12-14, after the second rework)

21. The vault's "staircase" is the shut portcullis's stepped head (`GATE_HEAD`), read in the vault's flat clay tone. It reads as a shadow fault to a player, whatever its cause, so it is fixed here rather than argued: a third rework replaces the stepped head with a head that follows the arch's curve (or sits behind a plain lintel the arch hides), and gives the portcullis its own timber tone distinct from the vault's stone. The art-director then re-judges criterion 2.
22. The finer sun split (`sun_share_step` 0.5, `sun_share_least` 0.0625 m, buried ends skipped) is accepted and stays on. The bake cost (gate court about 17 s to 54 s, 13,313 more vertices, 52,902 triangles against 300,000 per view) goes to the technical director with the benchmark-route item; `sun_share_step` 1.0 turns it off with no code change. ADR-0001 Decision 6's next revision gains the line.
23. The shade lift (sky (0.40, 0.44, 0.505), sun (0.60, 0.54, 0.41)) is accepted: full cast shadow at 0.553 of sunlit on clay, story 079's bound holds. The warmer sun on sun-facing walls goes to the art-director with the resubmission.
24. How the art bible's region tones are measured (a share of the sunlit value, or an absolute display value) and gate court's region (read here as Sanctuary, with the passage as Enclosed) go to the art-director with the resubmission.

## Builder notes (third rework, 2026-12-14)

The owner auto-approves; every call below was made by the builder under lead ruling 21 and is recorded here.

**1. The portcullis's head follows the arch.** `GATE_HEAD` (three narrowing timber rows over the leaf) is gone. `_portcullis` in `tools/places/gate_court/place.gd` now builds one closed leaf whose head follows the vault's curve `GATE_SIDE_GAP` (0.05 m) inside it, at the vault's own angles (`VAULT_SEGMENTS`), so from the court its outline is the arch's. Its two broad faces are cut on one lattice (a column at each of the head's points, rows every `GATE_ROW` 0.5 m up to the springing, then at the head's heights), and its edge band and sides share their vertices with the faces: closed, no T-junction. It is not warped (as before). Its top is now 4.35 m (the crown less the gap; it was 4.3 m), so the walk's lift (its own top plus 0.3 m) and still 05's lift (4.7 m) still clear the passage. The part's ground kind is now `wood` (it was `stone`).

**2. Its own timber tone, through the existing material mechanism.** Every place surface was drawn with the shaders' white (no texture); `PlaceMaterialsStore.material(shader, texture)` already made one shared material per shader and texture, but nothing named a texture. The builder now does:
- `PlaceBuilder.tile(path)`: the tile current for every triangle after it, recorded on `BuilderTriangle.tile` ("" for none; a path that is not a texture is refused by call and count). Like `ground`, it holds until changed.
- `PlaceCellWriter` and `PlacePartBake` group a cell's or a part's meshes by room, shader and tile (`group_key`, `sorted_keys`; "" first), and a tiled mesh takes the store's material for that texture, named `room_<n>_<shader>__<tile file>` with the meta `tile`. An untiled mesh is exactly as before, so no other place or fixture changes.
- A travelling part's material is a shader variant with no texture slot filled, so a tile on a travelling part is refused by name (none exists yet).
- The tile is a stand-in, `assets/art/world/tiles/timber.png` (128 px a metre, four vertical boards with seams and a slow grain), drawn by script, on the project's texture import defaults (the import check passes). Its mean is (168, 124, 51), Ochre's role (timber, art bible Section 4) one step under the `#B88838` ceiling; its lightest texel (183, 135, 55) is under the ceiling. Recorded in `assets/art/world/README.md`'s stand-ins.

**What 02 and 07 now show at the vault.** 02: inside the arch, the shut leaf is a dark warm-brown arched door with faint vertical boards, its head following the arch's curve a hand inside the vault; the vault and the right jamb show beside and above it in their cool grey. No stepped or square shape remains (enlarged, x 440 to 520). 07: the same arched brown leaf inside the arch (about x 800 to 870, y 155 to 250), round-headed, with the vault's grey to its right. At the arrival (01) the outer face reads as an ochre arched door in the dark gatehouse. 05 (lifted) is unchanged. 03, 04 and 06 are unchanged.

**Measured.** The leaf's court face in 02 draws about (26, 22, 14), luminance about 22 in 255, beside the vault at (51, 52, 53). The 1st-percentile luminance of 07 moved from 0.29 to 0.200 of sunlit paving (32 in 255) because the leaf is now the darkest thing in that frame; 02's stays 48. Every check passes (the never-black floor is checked at the 1st percentile).

**Seen failing first.** `test_a_tile_is_recorded_on_every_triangle_after_it_until_cleared_and_a_non_texture_is_refused` failed with the builder's `t.tile = _tile` line removed; `test_a_tiles_triangles_are_their_own_mesh_after_the_untiled_one_drawn_with_the_stores_material_for_that_texture` failed with the tile left out of `group_key`. Both pass with the change. No test checks the leaf's outline against the arch (the stills are the evidence); a gate court shape test is left for a later pass.

**Tests run (2026-12-14, Godot 4.7.2):** `bash tests/run.sh place`: 353 passed, 36 suites. `bash tests/run.sh gate_court_walk`: 5 passed (shut where shut, lifted where lifted). `bash tests/picture/run_picture.sh places_gate_court`: PICTURE PASS, 47 checks. `tools/ci/spine_check.sh .` and `render_check.sh .` exit 0. `godot --headless --path . -s res://tools/bake_all.gd`: Result OK, one warning (no benchmark route). All seven stills retaken with `--stills` and looked at (04 and 06 came out byte-identical). `evidence.md`'s builder part was updated, every art-director section kept, and a blank "art-director sign-off (third resubmission)" added (the second resubmission's section was never filled).

**Files**: `tools/places/gate_court/place.gd`, `tools/place/builder/place_builder.gd` (`tile`), `tools/place/builder/builder_triangle.gd` (`tile`), `tools/place/bake/cell_writer.gd` (grouping, tiled material and name), `tools/place/bake/part_bake.gd` (grouping, the tile copied, a travelling part's tile refused), `tests/unit/places/place_builder_core_test.gd`, `tests/unit/places/place_cell_writer_test.gd` (one test each), new `assets/art/world/tiles/timber.png` and its `.import`, `assets/art/world/README.md`, the stills, `stamp.txt`, `evidence.md`.

Lead rulings needed:
- Lead ruling needed: `PlaceBuilder.tile` and the cell and part grouping by tile are a change to ADR-0001's builder interface and its cell layout (meshes per room, shader and tile). The ADR's line would read: "A builder surface may name a world tile; a cell's or a part's meshes are one a room, shader and tile, and a tiled mesh takes the shared material for that shader and texture." Read here as inside Decision 7 (materials and textures held once), but it is a new builder call.
- Lead ruling needed, for the art-director: the timber stand-in tile's value (Ochre one step down) against the white clay stone. On clay the leaf's shaded court face draws about 22 in 255, just over the never-black floor of 20 and past Enclosed ground's `#283028`; Section 4's tones are "as seen on Lichen grey", so timber, darker than Lichen grey by its role, sitting darker is read here as allowed. If it reads as a hole, the levers are the tile at Ochre's full ceiling (about 10 percent lighter) or a lighter timber role, the art-director's call. When textured stone lands (story 029, the kit), the vault drops nearer the leaf.
- Lead ruling needed: travelling parts take no tile yet (refused by name). A tiled travelling part needs the part bake's variant material to carry the texture.

## Lead rulings (2026-12-14, after the third rework)

25. Accepted: `PlaceBuilder.tile(path)` and splitting cell and part meshes by room, shader and tile sit inside ADR-0001 Decision 7. ADR-0001's next revision gains the line: "A builder surface may name a world tile; a cell's or a part's meshes are one a room, shader and tile, and a tiled mesh takes the shared material for that shader and texture."
26. The timber tile's value (the gate's shaded court face about 22 in 255 on clay stand-ins) goes to the art-director with the third resubmission, with the two options named (Ochre at full value, or a lighter timber).
27. A tile on a travelling part stays refused until a story gives the travelling material a texture slot. A check of the gate's outline against the arch is owed to a later pass.
28. The third resubmission goes to the art-director now; the second resubmission's blank sign-off section stays as a record that it was superseded.

## Lead rulings (2026-12-14, after the art-director signed)

29. Story 018 is Done: the art-director SIGNED the third resubmission, all five criteria passing for this story's share.
30. Region tones are measured as a share of the same surface's value in full sun on open ground, per channel in display values; the only absolute figure is the never-black floor of 20. Gate court is Sanctuary, the passage Enclosed.
31. The art-director's proposed art bible wording (in open air a region's tone is the full cast shadow on open ground; recesses up to about a fifth deeper through story 049; covered parts toward Enclosed; nothing under 20) is accepted under the owner's standing approval and goes into the art bible's Section 4 in a separate docs change.
32. The leaf at about 22 in 255 is the first surface to watch: if a change takes it under 20, adjust the passage light first (story 037 or the shade patch under cover), then the tile at Ochre's full value, never a lighter timber.
33. Two patterns to check against the layout at the kit look: 04 at x 583 to 605, y 225 to 250, and 03 at x 245 to 300, y 505 to 540.
