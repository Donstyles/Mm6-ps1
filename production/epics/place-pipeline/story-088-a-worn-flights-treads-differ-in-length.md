# Story 088: A worn flight's treads differ in length, and its open side, back corners and riser ends follow them

> **Epic**: Place pipeline
> **Status**: Done (2026-12-14; art director signed criterion 4; criterion 5 upper part missed under creative director ruling 1 (A); lead ruling 4)
> **Layer**: Foundation (`tools/place/builder/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the lead from story 087 ruling 39 (b))

## Context

Story 087 wore the gate court's stair: uneven risers, nosings dished deepest in the middle, a wandering line, a battered open side. The art director's look test also asks for treads of unequal length, so a flight's outline stops reading as a ruled sawtooth from the court. `worn_stone.gd` has the knob `tread_short_max` (each tread cut short at its open end by up to that much), but story 087 kept it at 0 (ruling 39 (b)). A shorter tread needs the open side's strips, the back-corner clip (ruling 31) and the riser's open end reworked so they follow the tread's own end. Story 087's crack check (`open_edges`, ruling 40) must still find nothing.

**ADR Governing Implementation**: ADR-0001 (amendment 2026-12-14 (e): drawn within +0.015 / -0.03 m of the walked surface; a drawn riser at most 0.10 m back from the walked face), ADR-0020 (D8).

**Engine**: Godot 4.7.2 | **Risk**: LOW. Builder geometry only; the bake checks guard it.

## Acceptance Criteria

- [x] **GIVEN** `tread_short_max` above 0 in the gate court's wear row, **THEN** each tread of the flight ends at its own length on the open side, and the open side's face, its strips and the riser's open end follow that end with no step-through gap: `open_edges` reads 0 cracks and `proxy_fit` passes.
- [x] **GIVEN** the walked surface, **THEN** it is unchanged by the knob (the walked treads stay full length, ADR-0001 (e)), and the gate court walk test and story 017's walk shot hold their limits.
- [x] **GIVEN** a builder test with `tread_short_max` at the knob's largest value on three seeds, **THEN** no tread is shorter than the walked tread less `tread_short_max`, every riser's open end meets the open side within the weld, and the test was seen failing with the open side left at full length.
- [x] **GIVEN** the stills of story 087's evidence, **THEN** still 03 and after-05 are retaken and the art director signs that the flight's outline reads uneven from the court.
- [ ] (missed in its upper part, creative director ruling 1 (A); lower part met) **The outline reads uneven from the court, measured** (story 087 ruling 57 (d)). **GIVEN** the retaken after-05 (pose 05 of `gate_court_walk_shot.gd`), **THEN** each tread's drawn open-end corner (the outer point of the flight's sawtooth, where its nosing meets the open side) is projected through the pose's own camera by story 087 ruling 52 (b)'s method (story 087 `evidence.md`, "Pass marks, measured": a pinhole at fov 60, 1280 by 720, the eye 1.6 m over the feet on the walked surface, and a point counted only when a ray from the eye to 5 mm over it meets no drawn face). Measured against the straight line through the lowest and highest seen corner: at least 3 of the lower six treads' corners stand at least 4 px off it, and at least 3 of the seen treads above stand at least 3 px off it. Of the steps (the screen distance from one seen corner to the next), at least 3 differ from the flight's mean step by 2 px or more. `evidence.md` lists every corner and step in px, beside story 087's figures (`tread_short_max` 0), with ruling 52's nosing figures, measured the same way, recorded as figures and not as a pass mark. The art director may revise these figures before the build starts (as in story 087 ruling 52), and not after it starts. If the mark is missed at the largest `tread_short_max` that `proxy_fit` and `open_edges` allow, the figures go to the creative director before any further round of knobs or any limit is reopened.

## Files

- Change: `tools/place/builder/worn_stone.gd` (`_side`, `_end_face`, `_riser`, the back-corner clip), `tools/place/data/place_wear_knobs.json` (the gate court row's `tread_short_max`).
- Tests: `tests/unit/places/place_builder_wear_test.gd`.

## Test Evidence

**Story Type**: Visual/Feel
**Status**: [ ] Partial: `tests/unit/places/place_builder_wear_test.gd` (3 new tests, each seen failing first) and `production/qa/evidence/place-pipeline-story-088-unequal-treads/evidence.md` (frames, walk, corner table); the art director's sign-off is PENDING and the outline mark is missed

## Builder notes (2026-12-14)

**Done**
- **Tests:** three new tests in `tests/unit/places/place_builder_wear_test.gd`, on seeds 1, 2, 3 and 7. Each was seen failing first.
  - `test_the_walked_flight_is_the_same_at_any_tread_short_max`: on the old code, walked corners moved 9 to 16 mm, and seed 7 lost 51 corners. The old code took the walked open line from the cut edges, and the tilt scale and the lip column from the cut columns.
  - `test_each_tread_ends_at_its_own_length_and_the_open_side_and_riser_ends_follow_it`: read with no line wander. It was seen failing against `_side_tops` changed on purpose to leave the open side at full length, and that change was reverted.
  - `test_the_flight_at_the_largest_tread_short_max_has_no_crack_and_fits_on_every_seed`: at 0.09, proxy fit (d) failed, with drawn faces 0.101 to 0.109 m back.
- **Code** (`tools/place/builder/worn_stone.gd`):
  - `Flight.s_full(i)` is a tread's full-length open edge. `set_edge`, `_fit` and `_worst_riser` read it, so the walked open line and the tilt scale do not move with a cut.
  - `_tread_columns()` builds a tread's columns across. The lip column and the chip ends are read at full length, so the walked `u` splits and the seeded stream are the same at any cut.
  - The first riser's sunk foot keeps the full-length columns. At the cut ones, its chords stood 0.005 m in front of the walked foot on seed 1.
  - `_side`, `_end_face`, `_riser` and `_clip_back` already followed `s_lists[i][0]`, so they needed no change.
- **Knob:** `tread_short_max` is 0.06 in the kept row, 0 in the yielding row, and 0.06 in `WEAR_LARGEST`. It is the largest value, in 0.005 m steps, at which proxy fit and open edges are clean on every case of the wear tests; 0.065 gives one (d) fault at 0.102 m. The drawn open edge already stands 0.03 to 0.04 m behind the straight walked side, and `proxy_face_back_max` (0.10 m) bounds the rest. No limit was changed.
- **Runs:**
  - Cold bake OK in 28.5 s of steps: stair face back 0.078 m, open edges 0, world measure 0, the same 1724 walked triangles.
  - `place_builder_wear_test` 49, `place` 475, `world` 662 and `gate_court_walk` 7 all pass. Spine and render checks exit 0.
  - The walk shot's FRAME and WALK lines are identical to story 087's.
  - Picture check 10 fails on stills 03 and 04 only, the two that show the stair. Story 087's stills are not replaced.

**The outline mark is missed at 0.06** (evidence.md, "The outline, measured"):
- the lower six: 3 corners at least 4 px off, against 3 (2 at `tread_short_max` 0);
- the seen treads above: 0 at least 3 px off, against 3 (largest 2.73 px);
- the steps: 11 of 13 at least 2 px off the mean, but 11 of 13 at 0 as well, because perspective shrinks the steps from 38 to 18 px.

By ruling 57 (e), the figures go to the creative director. The limit that bounds the tread's open end is ADR-0001 (e)'s `proxy_face_back_max`. Building stopped there.

**Left:** criterion 4's art director sign-off (PENDING in evidence.md), and criterion 5 (missed, with the creative director). Status stays Ready, not Done.

## Lead rulings

1. **(creative director, 2026-12-14) Story 087 ruling 57 (e)'s figures, answered (A): `tread_short_max` stays at 0.06, the upper-tread part of criterion 5 is recorded as missed, and no limit is reopened.** I looked by eye at before-05 against after-05, and at before-still-03 against stills/03, and read them with evidence.md's "The outline, measured" tables.
- (a) **What the player sees.** From the court, after-05's lower flight now steps in and out a little, and the figures agree (3 of the lower six at 4 px or more, against 2 at 0). The upper flight reads as before. Still 03 differs only at the open side in the frame's foot, which no player will read as a change. Pose 05 is an approach view: the party crosses it in a few seconds, walking toward the stair, and the stair's wear is carried by the close views signed under story 087 ruling 58.
- (b) **Why not (B) or (C).** The table shows the cut does not move the upper corners across the line. On treads 7 to 13 the cross-line figures change by under 0.3 px between 0 and 0.06, except tread 12 (cut 0.004 m), which moved only because the line's top end moved. A cut moves an upper corner along the line, not across it. So a larger cut, bought by either option, would add pixels in the wrong direction, and is not predicted to reach 3 of the upper treads at 3 px. (B) would spend the trust that the party stands on what is drawn (ADR-0001 (e)) for that. (C) would reopen the walk, nav and world measure that story 087 closed and the game designer signed, for that. Story 087 ruling 57 (b) holds: Pillar 5's design test picks staging over detail, and the walk's trust is not traded for a pixel or two at 10 to 13 m.
- (c) **Why not (D).** The mark was the art director's to revise before the build started, not after (story 087 ruling 57 (d)). Measuring from a nearer pose would move the mark to where the wear already reads. The step part is recorded as it stands, with a note: it reads 11 of 13 at 0 and at 0.06, so it tells the builds apart in neither direction and carries no weight in this ruling. Any later outline mark is first shown to fail on the build before the change.
- (d) **How 088 is signed.** Criteria 1 to 3 are met. The art director signs or refuses criterion 4 on two things in after-05: the lower flight's outline reads uneven from the court, and the vertical seams on the open side, where a cut tread's strips meet its neighbour's, read as joints between stones (art bible Section 3, "Crude, not geometric") and not as cracks or breaks in the light. If the art director refuses on the seams, the lead chooses between mending them and setting the kept row back to 0, and brings neither back here. The upper flight's distant outline is not the art director's to sign: it is recorded under this ruling as what the limits allow. On SIGNED, the story closes with criterion 5 marked missed in its upper-tread part, with this ruling beside it, and stills 03 and 04 replace story 087's in the art director's name.
- (e) **No further round.** There is no further round of knobs on tread length. If the flight still reads as a ruled sawtooth from the court, that is a new story's question, which the lead writes with the art director. It names a change that moves corners across the line, not along it, and weighs that change against the walk before any limit is reopened.

This ruling is right if the art director signs criterion 4, and the first playtest that crosses the gate court does not report the stair as looking geometric or ruled from the court. If it does, that report opens the new story in (e).


2. **(lead, 2026-12-14) The seams are mended, not the knob set back.** The art director signs the outline: after-05's lower flight reads uneven from the court. The seams are refused. In after-05, on the open side's face (about x 460 to 590, y 130 to 340), thin dark hairlines run from the outline nearly to the court, clearest near x 470 and 490, and read as cracks or rain streaks, not joints. Under ruling 1 (d) the lead mends them, since the outline is what this story was for. The cause is found first: the geometry (a sliver of side-facing face, or a gap where neighbouring strips meet at different lengths), the light (a smooth group split, or a sample buried in the seam), or both. The fix either closes the step into a lit joint with stone on both sides, or lofts the open side between neighbouring tread ends. It keeps `open_edges`, `proxy_fit` and the walk as they are, and it was seen failing first, in a picture or geometry test, wherever that can be measured.

3. **(lead, 2026-12-14) Ruling 2 as built.** The seam was a twisted sliver where neighbouring strips met, turned 65 to 74 degrees off the side, so it kept its own darker light. The open side below the top row is now lofted (`s_loft(u, y)`, `_knot_cut`), and the new fold test failed first on every seed. after-05's hairlines are gone (54 dark-edge pixels to 5 in the refused region). The bake, the walk and the fit are unchanged. Back to the art director for criterion 4.

4. **(lead, 2026-12-14) Done.** The art director signed criterion 4: the lower flight's corners step in and out, and the open side reads as one weathered face with no crack. Stills 03 and 04 replace story 018's references (story 087 ruling 35). Criterion 5's upper-tread part is recorded as missed under the creative director's ruling 1 (A); the flight's distant outline is what the limits allow. place 476, world 662, gate_court_walk 7 and render 323 pass; spine and render checks exit 0; the cold bake is 28.6 s of steps.
