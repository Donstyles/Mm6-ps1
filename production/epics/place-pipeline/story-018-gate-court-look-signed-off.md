# Story 018: `gate_court` reads as baked light and haze in vertices on the project's shaders, and the art-director signs its stills

> **Epic**: Place pipeline
> **Status**: In Review (stills retained; art-director sign-off pending)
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
