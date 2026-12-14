# Story 088 evidence: a worn flight's treads differ in length

Story: `production/epics/place-pipeline/story-088-a-worn-flights-treads-differ-in-length.md`
Story type: Visual/Feel (evidence in `production/qa/evidence/`, gate BLOCKING).
Taken: 2026-12-14, on the uncommitted working tree. The gate court's kept wear row has `tread_short_max` 0.06; the yielding row stays at 0. `PlaceBuilderFixtures.WEAR_LARGEST` takes the larger figure, 0.06. Every other knob is as story 087 left it, including `lip_wear_depth` 0.054.

**Verdict at hand-back: the outline mark is MISSED at 0.06.** Every check and run is clean. Measured through pose 05:
- the lower six treads meet their part of the mark (3 of 6 corners at least 4 px off the line, against 3);
- the treads above do not (0 at least 3 px off, against 3).

0.06 is the largest `tread_short_max` that `proxy_fit` allows on every seed of the wear tests (see "Why 0.06"). Under the creative director's ruling 57 (e), these figures go to the creative director before any further round of knobs or any limit is reopened.

## Files

- `before-05-stair-from-court.png`: story 087's `after-05-stair-from-court.png`, copied. It is the same build at `tread_short_max` 0.
- `after-05-stair-from-court.png`: pose 05 from the walk shot on this take's cold bake, 1280 by 720.
- `after-run-log.txt`, `after-legs.txt`: that walk shot's full log, and the leg reader's output (story 087's `legs.py`).
- `before-still-03-court-from-stair-top-960x540.png` and `before-still-04-walkway-960x540.png`: story 087's `stills/03` and `stills/04`, copied (signed under story 087 ruling 58).
- `stills/03-court-from-stair-top-960x540.png`, `stills/04-walkway-960x540.png`, `stills/stamp.txt`: the picture suite's stills on this take's bake. Stills 01, 02, 05, 06 and 07 came out byte for byte the same as story 087's, so they are not kept here.
- `corners-tread-short-0.txt`, `corners-tread-short-0.06.txt`: the scratch measure's full output for both builds. It contains the corner, step and nosing tables below, plus the proxy fit line and each tread's `short`.

Walk shot command, as in story 087:

```
XDG_DATA_HOME=<empty dir> xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed \
    --resolution 1280x720 --fixed-fps 60 --audio-driver Dummy \
    res://tests/integration/app/gate_court_walk_shot.tscn -- --shot-dir=<abs dir>
```

Stills command: `run_one`'s invocation from `run_picture.sh` for `tests/picture/places_gate_court_picture.gd`, plus `-- --stills --stills-to=res://production/qa/evidence/place-pipeline-story-088-unequal-treads/stills/`. It exits 1 on check 10 alone, as the full suite does.

## Why 0.06

**The search.** A scratch search built the flight at each `tread_short_max` and ran `PlaceProxyFit.check` and `PlaceOpenEdges.faults` on 16 cases:
- the fixtures' largest row at lip backs 0.09 and 0.095;
- the kept row at band 0.4 with a shallow lip;
- the court-foot flight;
- each case on seeds 1, 2, 3 and 7.

Results by `tread_short_max`:

| `tread_short_max` | Result over the 16 cases |
|---|---|
| 0.05, 0.055, 0.06 | Clean |
| 0.065 | 1 fault: seed 7, court foot, a walked side face whose drawn face is 0.102 m back |
| 0.07 | 3 faults |
| 0.08 | 14 faults |
| 0.085 | 15 faults |
| 0.09 | 15 faults (0.101 to 0.109 m back) |

Every fault is (d): `proxy_face_back_max` is 0.10 m. No case had an open-edge crack.

**Why the limit is reached early.** At `tread_short_max` 0, the drawn open edge already stands 0.03 to 0.04 m behind the walked open side. The walked side is one straight line, story 087 ruling 31; the drawn side is battered. A cut adds directly to that gap, so the cap sits near 0.06 m. The art director's figure of about 0.09 m is out of reach under this limit.

**On the gate court's own seed,** the bake reads face back 0.078 m at 0.06, against 0.034 m at 0.

## Checks and runs (this take)

**Cold bake** (light cache deleted), `godot --headless --path . -s res://tools/bake_all.gd`: exit 0, `Result: OK`, 28.5 s of steps (47.5 % of 60 s).
- `proxy fit: stair #1: above 0.000 m, below 0.028 m, hollows to 0.054 m, face back 0.078 m; 1004 drawn walkable corners, 0 with no walked surface on their vertical; 1724 walked triangles`. Story 087's figures: below 0.027, face back 0.034, 999 corners, and the same 1724 walked triangles.
- Paving unchanged. `open edges: 0 cracks`. `world measure: 0 breaks of rule 25`. Walked light: 41,622 corners took the drawn light, with no fault.

**Tests:**

| Run | Result |
|---|---|
| `place_builder_wear_test` | 49 of 49 |
| `place` | 475 of 475 |
| `world` | 662 of 662 |
| `gate_court_walk` | 7 of 7 |
| `spine_check.sh` | exit 0 |
| `render_check.sh` | exit 0 |
| `run_picture.sh` | exit 1, `places_gate_court` check 10 only (2 of 58 checks) |

**Picture check 10** compares against story 087's stills, which replaced story 018's under story 087 ruling 58. It fails on the two stills that show the stair: 03 and 04. 03 moved by up to 29 in 255 at (284, 539); 04 moved by up to 87 at (584, 239). Story 087's stills are not replaced.

Each moved still against story 087's:

| Still | Pixels off by more than 12 | Where | Near-black pixels (darkest channel under 35) |
|---|---|---|---|
| 03 | 62 | x 267 to 287, y 514 to 539: the stair's open side at the frame's foot | 3 in all, 0 new |
| 04 | 4 | x 580 to 584, y 239 to 252 | 0 |

## Walk (movement story 017's walk shot)

`WALK total walkable_blocked=0 contact_blocked=20 landings=1 most_roll=0.000000 timeouts=[] black_shots=[] frames=2536`. It exited 0.

Every `FRAME` and `WALK` line of `after-run-log.txt` is identical to story 087's `after-run-log.txt` (a `diff` of those lines is empty). The party walked exactly the same surface. The legs in `after-legs.txt` therefore equal story 087's, including the three accepted under its ruling 46: stair_upper 0.0118 (frame 1718), press_shut_gate 0.0189 (486) and drop_off_walkway 0.0300 (2342). Story 017's limits hold as story 087 read them.

## The outline, measured (criterion 5)

**Method.** This is the scratch measure `zz_s88_measure.gd`, built from story 087's `zz_b53_measure.gd`. It builds the gate court from its sources with the kept row, at `tread_short_max` 0 and at 0.06, and projects through pose 05 by ruling 52 (b)'s method:
- feet at (65, 38), yaw 225, pitch -10;
- the eye 1.6 m over the feet on the walked surface;
- a pinhole at fov 60, 1280 by 720;
- a point is seen only when a ray from the eye to 5 mm over it meets no drawn face.

**Each tread's open-end corner** is where its nosing meets the open side. Story 087's nosing groups (riser-top vertices on a walkable face) also hold the tops of chip back facets, which face down the flight as risers do. So the corner is the open-most point among the group's points within 0.15 m of the group's median along the run. Every corner found is a vertex of a drawn open-side face. All 14 corners are seen in both builds.

**Distances** are from the straight line through the lowest and highest seen corner (treads 1 and 14).

| Tread | Eye m | Corner at 0 (screen px) | Off line at 0 px | Corner at 0.06 (screen px) | Off line at 0.06 px | Cut m |
|---|---|---|---|---|---|---|
| 1 | 7.9 | (696.2, 347.5) | 0.00 | (696.3, 347.5) | 0.00 | 0.003 |
| 2 | 8.2 | (669.6, 319.2) | 1.96 | (670.4, 319.1) | 2.34 | 0.015 |
| 3 | 8.5 | (644.6, 293.1) | 3.32 | (646.7, 293.1) | **4.53** | 0.042 |
| 4 | 8.9 | (622.1, 270.1) | **4.25** | (622.5, 270.1) | **4.12** | 0.008 |
| 5 | 9.3 | (599.7, 247.7) | **4.88** | (602.1, 247.8) | **5.92** | 0.043 |
| 6 | 9.7 | (576.8, 229.9) | 1.78 | (577.2, 229.9) | 1.47 | 0.007 |
| 7 | 10.1 | (558.0, 210.3) | 2.84 | (559.0, 210.4) | 2.84 | 0.019 |
| 8 | 10.5 | (538.4, 191.9) | 2.50 | (539.1, 192.0) | 2.22 | 0.014 |
| 9 | 10.9 | (522.2, 176.2) | 2.51 | (523.9, 176.5) | 2.73 | 0.034 |
| 10 | 11.4 | (506.2, 160.9) | 2.41 | (507.3, 161.1) | 2.19 | 0.022 |
| 11 | 11.9 | (490.1, 147.8) | 0.74 | (492.3, 148.2) | 0.99 | 0.044 |
| 12 | 12.4 | (473.0, 134.2) | 1.38 | (473.1, 134.2) | 2.27 | 0.004 |
| 13 | 12.9 | (459.7, 120.3) | 0.57 | (461.7, 120.7) | 0.56 | 0.044 |
| 14 | 13.4 | (447.2, 107.4) | 0.00 | (449.3, 108.0) | 0.00 | 0.047 |

**Steps** are the screen distance between neighbouring seen corners. The flight's mean step is 26.64 px at 0 and 26.54 px at 0.06.

| Step | px at 0 | Off mean at 0 | px at 0.06 | Off mean at 0.06 |
|---|---|---|---|---|
| 1-2 | 38.84 | 12.20 | 38.45 | 11.91 |
| 2-3 | 36.10 | 9.46 | 35.19 | 8.65 |
| 3-4 | 32.20 | 5.56 | 33.34 | 6.81 |
| 4-5 | 31.66 | 5.02 | 30.21 | 3.68 |
| 5-6 | 29.03 | 2.40 | 30.66 | 4.12 |
| 6-7 | 27.21 | 0.57 | 26.72 | 0.18 |
| 7-8 | 26.88 | 0.24 | 27.08 | 0.55 |
| 8-9 | 22.52 | -4.12 | 21.69 | -4.85 |
| 9-10 | 22.12 | -4.52 | 22.65 | -3.89 |
| 10-11 | 20.74 | -5.89 | 19.78 | -6.76 |
| 11-12 | 21.89 | -4.74 | 23.73 | -2.81 |
| 12-13 | 19.25 | -7.39 | 17.72 | -8.81 |
| 13-14 | 17.87 | -8.77 | 17.76 | -8.77 |

**Against the mark:**

| Mark | At 0 | At 0.06 |
|---|---|---|
| Lower six corners at least 4 px off the line (want at least 3) | 2 (treads 4, 5) | **3** (treads 3, 4, 5) |
| Seen corners above at least 3 px off the line (want at least 3) | 0 | **0** (largest: tread 9, 2.73) |
| Steps at least 2 px off the mean step (want at least 3) | 11 of 13 | 11 of 13 |

The step part is met at 0 as well. The steps shrink from about 38 px to about 18 px with distance, so perspective alone puts most steps more than 2 px off the flight's mean. This part does not tell the two builds apart.

**Why the upper corners stay near the line.** Above tread 6 the corners are 10 to 13 m from the eye. There, a 0.044 m cut moves a corner about 2 px on screen (tread 11: 2.2 px, tread 13: 2.0 px). That is mostly along the line, not across it.

**Nosing figures** (story 087 ruling 52's, measured the same way through pose 05; recorded as figures, not as a pass mark):
- Largest distance of each nosing from its chord, in the region x 470 to 690, y 120 to 300, treads 3 to 13:
  - at 0: 1.10, 2.60, 3.13, 2.73, 3.01, 1.82, 2.90, 2.43, 2.94, 2.40, 1.57 px;
  - at 0.06: 1.17, 2.60, 3.12, 2.73, 2.98, 1.77, 2.84, 2.38, 2.76, 2.39, 1.57 px.
- Whole lines: in `corners-*.txt`.
- The lip and the walked nosing are unchanged by this story, as ruling 57 (d) expected.

## What the frames show (builder's note, for the art director to read)

**Pose 05** (`after-05` against `before-05`): the flight's outer edge now steps in and out by a few pixels on the lower treads. Below several treads, the open side shows a vertical seam where a cut tread's strip meets its neighbour's. Pixels differ by more than 12 within x 9 to 760, y 106 to 463 (303 pixels). The upper flight's outline reads much as before.

**Still 03** moved only at the stair's open side in the frame's foot. **Still 04** moved by 4 pixels.

## Seams (ruling 2)

**Cause (geometry; the light follows it).** Where tread i's open-side strip meets tread i-1's, the quad between the strips' meeting columns was a twisted sliver 0.011 to 0.018 m across, running from the outline to the sunk foot. It turned 65 to 74 degrees off the side face, more than `smooth_degrees` 50, so it kept its own darker sky samples: at junction 11, sky 0.235 against the side's 0.255 to 0.294. From pose 05 that is a hairline about 1.4 px wide. A first loft (`s_loft` over `s_tread`) left a fold, because `s_tread` carries each tread's own batter, and the two meeting columns differ in height by a riser.

**Fix (`tools/place/builder/worn_stone.gd`).**
- `Flight.s_loft(u, y)` returns the battered side `s_open(y)` plus a lofted cut that fades to none at the sunk foot.
- `_knot_cut` sets the cut at each riser's foot to the larger of the two treads' cuts. Without that, seed 1709 drew a walkable ledge under tread 0, which `proxy_fit` (b) caught.
- Rows below the top read the loft. The top row (the outline's own step) and the far end's open column keep their line.

**Test.** `test_no_open_side_face_facing_along_the_flight_runs_down_below_its_treads_top_row` (`SIDE_FOLD_DROP` 0.5) failed on the old code by 2.44, 3.08, 2.15 and 3.48 m (seeds 1, 2, 3 and 7). It passes now: below the top row the side turns at most 7.0 to 8.5 degrees along the flight, against 65 to 74 before.

**Bake.** Cold, OK, 28.6 s of steps (47.7 %). `proxy fit: stair #1: above 0.000 m, below 0.028 m, hollows to 0.054 m, face back 0.078 m; 1724 walked triangles`. Open edges 0 cracks; world measure 0 breaks of rule 25. The walk's FRAME and WALK lines are identical to story 087's.

**The frame.** In after-05 at x 460 to 590, y 130 to 340, pixels at least 4 darker than those 3 px either side fall from 54 (the refused frame) to 5. Both hairlines are gone (x 473 and x 576). What is left is the top row's own step under the outline and three dips already present before. The side keeps soft vertical banding, but no hard dark line. The refused frame is kept at /tmp/claude-0/s/486740622801/scratchpad/ta88/walk1/refused-after-05.png (not in the repo).

## Sign-off

- **Art director**: NOT SIGNED, 2026-12-14 (criterion 4, under the creative director's ruling 1 of story 088; the upper flight's distant outline is not judged here).
  - (1) Outline: after-05's lower flight reads uneven from the court, a little, its open-side corners stepping in and out on the lower treads where before-05's ran as a ruled line.
  - (2) Seams: in after-05, on the stair's open side face (x about 460 to 590, y about 130 to 340), the new vertical seams, most plainly the two at x about 470 and 490, run as thin dark hairlines from the outline nearly to the court with no lit lip beside them and no course joint closing them into stones, so they read as cracks or rain streaks down one slab and not as joints between stones (art bible Section 3, "Crude, not geometric"); still 03 shows the stair only at its foot, too small to judge them either way.
- **Art director**: SIGNED, 2026-12-14 (criterion 4, re-check after the lead's rulings 2 and 3 of story 088; the upper flight's distant outline is not judged here). The NOT SIGNED line above stays as history.
  - (1) Outline: after-05 (retaken) keeps what I signed in the refused frame. The lower flight's open-side corners still step in and out a little on the lower treads, where before-05's ran as a ruled line.
  - (2) Seams: in after-05, on the open side face (x about 460 to 590, y about 130 to 340), the hard dark hairlines the refused frame showed at x about 470, 490 and 576 are gone. The face now reads as one battered stone side with soft, uneven vertical banding, like weathering on worked stone, and no line reads as a crack, a rain streak or a break in the light. Still 03 shows the stair only at its foot and still 04 only far off; neither shows a hairline.
  - Stills 03 and 04 of this folder become story 018's references in place of story 087's (story 087 ruling 35, story 088 ruling 1 (d)); copied by the lead 2026-12-14.
