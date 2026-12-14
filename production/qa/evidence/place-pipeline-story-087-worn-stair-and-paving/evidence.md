# Story 087 evidence: the gate court's worn stair and paving

Story: `production/epics/place-pipeline/story-087-the-gate-courts-stair-and-paving-read-worn-not-geometric.md`
Story type: Visual/Feel (evidence in `production/qa/evidence/`, gate BLOCKING).
Taken: 2026-12-14, on the uncommitted working tree after lead rulings 52 to 55: the gate court's kept wear row at `lip_wear_back` 0.095, `lip_wear_depth` 0.054 (ruling 54 (b)'s search, rerun under ruling 55 (d)), `lip_wear_band` 0.4, `lip_share_min` 0.85 (0.6 in the yielding row), `floor_roll` 0.4, `floor_roll_reach` 2.0 and `tread_tilt_max_deg` 2.0 (ruling 53 (b)); the yielding row's `lip_wear_depth` 0.058 (ruling 55 (a)). `PlaceBuilderFixtures.WEAR_LARGEST` takes the larger of the two rows, so its `lip_wear_depth` is 0.058. Two code fixes, each with a test seen failing first: the drawn far end put on the walked far end (`_onto_walked_end`, ruling 54 (a)) and a chip's back facet kept clear of the riser above (`_chip_end_max`, ruling 55 (c)). Godot 4.7.2 (official Linux build). Earlier takes are kept below where they explain this one, each marked.

**Verdict at hand-back: READY FOR SIGN-OFF.** Every run passes except the picture suite's check 10 (story 018's signed stills, expected under ruling 35): the cold bake (`Result: OK`, proxy fit with no fault, open edges 0, world measure 0 breaks; 57.999 s of steps), `place`, `world`, `gate_court_walk`, `movement` and `render`, `spine_check.sh` and `render_check.sh`, and the walk (walkable_blocked 0, no timeouts, roll 0). Measured against the art director's marks, the court's are met and the stair's are not (1 of 12 treads, 3 of 10 neighbour pairs, at the lawful lip of 0.054 m). The stair's read is with the creative director (ruling 53), who is told the final lip, 0.054 m, with the frames (ruling 55 (d)). One walk figure is new and reported, not judged: wall_hug_45's bob 0.0106 m at frame 1013, 0.1 mm over 0.0105, on the frame its feet meet the wall.

## Files

- `before-NN-*.png`, `before-run-log.txt`, `before-report.txt`: the bake before the change (walk shot staged poses, its log, bake report).
- `before-picture-NN-*-960x540.png`: story 018's signed stills, copied (lead ruling 7).
- `after-NN-*.png`: the same six staged poses, same size (1280 by 720) and card, from the walk shot on 2026-12-14 after ruling 55.
- `after-run-log.txt`: that walk shot's full log (it exited 0). Its exit code is not written in the log; the log closes on its `WALK total` line and the teardown line (`live_rid_count=0`).
- `stills/01..07-*-960x540.png`, `stills/stamp.txt`: the picture suite's gate court stills on this take's bake (after ruling 55), for the art director against `before-picture-0N`.

Walk shot command (as for the before frames):

```
XDG_DATA_HOME=<empty dir> xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed \
    --resolution 1280x720 --fixed-fps 60 --audio-driver Dummy \
    res://tests/integration/app/gate_court_walk_shot.tscn -- --shot-dir=<abs dir>
```

The `pose-NN-*.png` files it writes are kept here as `after-NN-*.png`.

## Before and after pairs

Retaken 2026-12-14 after ruling 55 (walk shot on this take's cold bake). The "What changed" column was written on the take after rulings 47 to 51 and was not re-read on these frames; the art director's marks are measured under "Pass marks, measured", and the frames are the art director's to read.

| Pose | Before | After | What changed |
|---|---|---|---|
| 01 walking court (64.07, 30.53), yaw 271.9 | `before-01-walking-court.png` | `after-01-walking-court.png` | The court was one grey plane with only baked light on it. Now it reads as courses of slabs running toward the eye, joints staggered, each slab settled so its bevelled edges catch light, near slabs at visibly different heights. The far rampart's top line wanders in low waves and a thin ragged dark dirt line runs along its foot. |
| 02 mid stair (73.57, 44.99), yaw 269.2 | `before-02-mid-stair.png` | `after-02-mid-stair.png` | Before: four true boxes, nosings four parallel ruled lines, the open side a clean sawtooth. After: four treads of visibly different rise; each nosing is a worn lip with a lit bevel that kinks and dips along its length (the nearest and the third most clearly), so no two nosings run parallel; the treads' open-side ends (left) step out by different amounts; the rampart's top on the right rises in a long wave; coursed paving in shade at lower left. No dark specks on the nosings. |
| 03 turned on stair (74.40, 45.00), yaw 90 | `before-03-turned-on-stair.png` | `after-03-turned-on-stair.png` | Same framing. The parapet's top (left) rises and falls in a long wave along its length instead of running as one ruled line, and the walkway's lit top runs beside it; the court below is coursed paving, crossed by the rampart's shade band; the stair's open-side foot along the court shows broken stone where it meets the paving. Gatehouse framing unchanged. |
| 04 landing dip (60.12, 42.27), yaw 0 | `before-04-landing-dip.png` | `after-04-landing-dip.png` | The plane is now coursed, settled paving to the far wall: near slabs tilt and show deep lit bevels, and the course lines in the middle distance (about y 430 to 520) waver and bend gently across the frame rather than run ruled. A ragged dirt line at the far wall's foot. Walls unchanged. |
| 05 stair from court (65, 38), yaw 225, pitch -10 | `before-05-stair-from-court.png` | `after-05-stair-from-court.png` | The flight reads as one mass built against the rampart, its open side a battered face with vertical weathering. Treads step with uneven risers; in the region the art director named (about x 470 to 690, y 120 to 300) each nosing now shows a sag or a kink and a lit lip line, most plainly on the lower six treads, and the upper treads' lips run with slight bends rather than ruled; the open side still reads as a stepped edge in silhouette. The rampart's top rises in a long wave over the flight. The paving in front tilts slab by slab with deep lit bevels, and the field swells so near slabs lie at visibly different heights. |
| 06 treads from stair head (75.75, 45), yaw 90, pitch -30 | `before-06-treads-from-stair-head.png` | `after-06-treads-from-stair-head.png` | Before: nosings as parallel ruled lines. After: each nosing worn, dished and out of line with the next, treads uneven in depth and shade; the parapet's top (left) wanders; the court below shows courses and settled slabs on both sides of the shade line, with the courses on the sunlit side bending slightly rather than running straight. |

The poses are staged (`Movement.place_at`, feet from `ground_at`), so the feet stand a few centimetres off the before heights where the paving or tread moved: pose 01 y -0.163 against 0.000, 02 2.419 against 2.400, 03 2.711 against 2.700, 04 -0.137 against 0.000, 05 -0.101 against 0.000, 06 3.565 against 3.600.

## Stills (`stills/01..07` against `before-picture-0N`)

Re-rendered 2026-12-14 after ruling 55 on this take's bake, with `run_one`'s invocation from `run_picture.sh` plus `-- --stills --stills-to=res://production/qa/evidence/place-pipeline-story-087-worn-stair-and-paving/stills/` (stamp written 2026-12-14T16:16:34; the run exits 1 on check 10 alone, as the full suite does). Near-black pixels, 960 by 540, from `scan.py` (a pixel whose darkest channel is under 35): "new" is near-black in the still and not in `before-picture-0N`; "all" is every near-black pixel in the still.

| Still | 01 | 02 | 03 | 04 | 05 | 06 | 07 |
|---|---|---|---|---|---|---|---|
| Before (previous record) | 0 | 4 | 8 | 0 | 0 | 2 | 75 |
| Take after rulings 47 to 51, new | 0 | 1 | 3 | 0 | 0 | 0 | 44 |
| This take, new | 0 | 1 | 3 | 0 | 0 | 0 | 60 |
| This take, all | 1,333 | 3,836 | 3 | 0 | 5,041 | 0 | 5,425 |

Stills 01 to 06 are unchanged from the previous take. Still 02's one new pixel is at (532, 319), check 10's worst pixel there. Still 03's three are one cluster at x 147, y 470 to 472. Still 07's 60 new pixels (44 before) are in 24 clusters (23); the largest are 14 px at x 806 to 819, y 244 (9 px at x 806 to 814 before) and 9 px at x 839 to 847, y 245 (unchanged), then three of 3 px (x 877 to 879, y 247; x 857 to 859, y 163 to 164; x 840 to 842, y 156), at the west gate passage's floor where the earlier 142 px strip (x 800 to 862, y 249 to 253, true cover under ruling 45 (c)) was. Still 07's near-black in all is 5,425 (5,434). These were not traced to their corners on this take.

## Figures (cold bake after ruling 55)

### The lip search (rulings 54 (b) and 55)

`bash tests/run.sh place_builder_wear_test` and `bash tests/run.sh place_world_measure_test.gd::test_worn_stone` (seeds 1, 2, 3, 7 and the gate court's 1709, kept and largest rows), one at a time, at each step. Faults are proxy fit's, counted with "and N more" expanded; no other assertion failed at any step. The largest row is `WEAR_LARGEST` (the larger of the two rows).

| Kept lip | Yielding lip (largest) | Wear test faults | Kept row, faults by seed | Largest row, faults by seed |
|---|---|---|---|---|
| Before ruling 55's fix | | | | |
| 0.062 | 0.06 (0.062) | 8 | 1: 14 (13 (b), 1 (d)); 3: 1; 1709: 1 | 1: 7; 3: 1; 1709: 1 |
| 0.060 | 0.06 (0.060) | 3 | 1: 8 (7 (b), 1 (d)) | 1: 2; 3: 1 |
| 0.058 | 0.058 (0.058) | 0 | 1: 3 (2 (b), 1 (d)) | none |
| 0.056 | 0.058 (0.058) | 0 | 1: 2 (1 (b), 1 (d)) | none |
| 0.054 | 0.058 (0.058) | 0 | 1: 1 (the (d)) | none |
| 0.052 | 0.058 (0.058) | 0 | 1: 1 (the (d)) | none |
| After ruling 55's fix | | | | |
| 0.062 | 0.058 (0.062) | 8 | 1: 13; 3: 1; 1709: 1 | 1: 7; 3: 1; 1709: 1 |
| 0.060 | 0.058 (0.060) | 3 | 1: 7 | 1: 2; 3: 1 |
| 0.058 | 0.058 (0.058) | 0 | 1: 2 | none |
| 0.056 | 0.058 (0.058) | 0 | 1: 1 | none |
| **0.054** | **0.058 (0.058)** | **0** | **none** | **none** |

Every fault but the (d) is (b): drawn lip stone 0.055 to 0.064 m under the walked tread in a hollow 0.100 to 0.108 m across, over `proxy_hollow_width_max` 0.100. The yielding row failed at its own 0.06 (largest row, seeds 1 and 3, and the wear test's full-wander case) and passes every case at 0.058. The kept row's (d) on seed 1 (a drawn face at (23.53, 2.14, 8.13), 0.059 m in front of its walked face) stood at every lip from 0.062 down to 0.010 (scratch probe; it went at `lip_wear_band` 0.6 or 0.7 or tilt 2.5, and stayed at `lip_share_min` 0.6, `line_wander` 0.06 and `lip_wear_back` 0.09). Its face was a chip's back facet on tread 7's open edge (0.05 m deep over 0.01 m, `CHIP_END`), 0.059 m short of the walked riser above and its top 7 mm over the walked tread's back edge, inside `proxy_above_max`: it faces down the flight as the riser does, so the fit read it as the riser's drawn face. The band only moved where the chips fell (each tread's chips start behind its lip column). Fixed in `worn_stone.gd` (`_chip_end_max`): on every tread but the top, a chip ends at least `proxy_face_back_max` + `CHIP_BACK_GAP` (0.02) short of the walked riser's foot line in plan, line wander and all; the chip stream and the next chip's start are unchanged. The kept row's lip is 0.054, the deepest at which every case passes. On the gate court built at it (the scratch measure below): tilt scale 0.4437, walked tilt at most 1.072 degrees, the drawn top 0.0065 m at most under the walked tread, the drawn stair's steepest walkable face 30.31 degrees (`wear_slope_max_deg` 35), no proxy fault.

### This take's cold bake

`light_cache.bin` deleted, then `time godot --headless --path . -s res://tools/bake_all.gd`: exit 0, `Result: OK`, "bake_all: 1 of 1 places baked".

| Figure | Before | After (previous take's after, rulings 47 to 51) | Limit |
|---|---|---|---|
| Output triangles | 53,270 | 78,672: cells 78,308, parts 364 (79,110) | growth 25,402, under the story's 40,000 cap |
| Builder triangles | 25,782 | 68,587 (69,083) | |
| Collision triangles | 49,255 in 32 chunks, largest 1,736 | 52,571 in 32 chunks, largest 1,880 (52,731) | `place_collision_triangles_max` 1,000,000; `collision_chunk_max` 2,500 |
| Navigation triangles (small, medium, large, huge) | 548, 505, 498, 414 | 626, 595, 584, 486 (584, 543, 540, 452) | |
| World measure | 0 breaks of rule 25 (105,344 samples, 98,177 standing, 93,427 reached) | 0 breaks of rule 25 (105,360 samples, 98,187 standing, 93,431 reached) | 0 breaks |
| Snap | arrival moved 0.27 m | arrival moved 0.27 m | marks move at most 0.1 m between bakes: 0.00 m |
| Cold bake (light not reused) | | 57.999 s of steps; `bake_all` 59.9 s; 60.64 s wall clock (`time`, the whole Godot process) (57.586, 59.4, 60.06) | ADR-0001 Amendment (d) 60 s, read on the steps figure (ruling 54 (c)): 2.0 s spare |

Report lines:

- `proxy fit: paving #1: above 0.015 m, below 0.030 m, hollows to 0.035 m, face back 0.000 m; 13180 drawn walkable corners, 0 with no walked surface on their vertical; 11878 walked triangles`
- `proxy fit: stair #1: above 0.000 m, below 0.027 m, hollows to 0.054 m, face back 0.034 m; 999 drawn walkable corners, 0 with no walked surface on their vertical; 1724 walked triangles` (previous take: below 0.030, hollows to 0.059, 1103 corners, 1884 walked triangles; the chips kept off the risers' feet split fewer columns)
- `weld: 68587 triangles in, 68736 out; 35487 vertices; 170274 corners welded; 123 T-junction splits; 0 collapsed`
- `open edges: 0 cracks`
- `world measure: 105360 ground samples, 98187 standing, 93431 reached from 1 arrival points`; `world measure: 0 breaks of rule 25`
- `light: worked (no light cache at res://assets/baked/gate_court/light_cache.bin); inputs hash b8cc64ff90035ef99378d771adfdc44137ab0e73ca98d83332e5cf3e1f0a5ab6`; `light: sun yaw 135.0, pitch 30.0, toward (0.612372, 0.5, 0.612372); 52284 samples, 2927078 rays of 90.0 m; 16690 corners buried, 16320 took their open neighbours' light`; `walked light: 41622 walked-only corners took the drawn surface's light`.
- `Steps in all: 57.999 s; 7.3723 s per 10,000 output triangles`

Cold steps (seconds): build 1.553, proxy_fit 1.258, ids 0.001, weld 10.535, open_edges 0.206, cut 0.161, rooms 0.241, light 7.401, sun_split_walkable 2.098, collision 11.301, nav 3.901, part_shapes 0.028, snap 0.108, placement_checks 0.000, world_measure 11.488, route_reach 0.002, haze_cuts 1.408, sun_split_other 1.139, shadow_tones 1.024, haze_colour 0.506, cells 2.582, parts 1.058.

Wall clock over 60 s (60.64 s) and `bake_all`'s 59.9 s leave almost no room; story 089 is owed before further place-pipeline feature work (ruling 54 (c)). Not measured on this build: a warm bake, the worst view on the walk (ADR-0013 Decision 5), and the two-bake byte comparison.

### Ruling 52's take: the bake failed at `proxy_fit` (kept for the record)

At ruling 52 (a)'s lip of 0.066 m the cold bake failed (`Result: FAILED`, 11 stair faults, all (b): 0.063 to 0.065 m deep in hollows 0.101 to 0.103 m across; 4 at tilt 2.5).

**Why the lip does not fit.** `proxy_fit` reads a hollow's width as twice the plan distance from its deepest corner to where the stone rises back to within `proxy_below_max` 0.030 m. A lip that falls d over `lip_wear_back` b reads 2b(d - 0.030)/d across, so at b 0.095 it passes 0.100 only for d at most 0.0633 m; with the 35 degree rule (d at most b x tan 35) the deepest lip both allow is 0.065 m at b 0.093, and only where the lip's back sits on the walked tread. The drawn tread's tilt sets the back up to 6.5 mm under the walked tread (`fit_below` 0.0065 at tilt 2.0, 0.0047 at 2.5), which lowers it further. Ruling 52's "35 degrees allows 0.0665" is the slope rule alone; the art director's 0.070 m (0.10 x tan 35) takes the whole 0.10 m as the lip's run. This is a fit limit, so it is reported, not changed, and no knob was lowered.

The drawn stair's steepest walkable face also passes `wear_slope_max_deg` 35 at 0.066 m (35.87 degrees at tilt 2.0, 36.20 at 2.5): the lip's 34.8 degree bevel plus the tread's tilt and the lip's fall along the nosing. The bake does not check drawn faces' slope (proxy fit (e) reads walked faces), but `place_builder_wear_test::test_every_walkable_face_of_stair_paving_and_dirt_is_at_most_wear_slope_max` does, and fails at `WEAR_LARGEST` (35.36 degrees at (20.56, 0.55, 4.85)).

The gate court built in memory by ruling 52's scratch measure (`zz_b52_measure.gd`), the shipped kept row with one figure changed, `proxy_fit` run on it (faults counted with the "and N more" line expanded):

| Kept row variant | Tilt scale | Proxy fit faults | Steepest drawn stair walkable face, degrees |
|---|---|---|---|
| As shipped: lip 0.066, back 0.095, tilt 2.0 | 0.4437 | 11 | 35.87 |
| Tilt 2.5 (ruling 52 (a) as given) | 0.3206 | 4 | 36.20 |
| Lip 0.065 | 0.4437 | 8 | 35.43 |
| Lip 0.064 | 0.4437 | 4 | 34.99 |
| Lip 0.063 | 0.4437 | 1 | 34.55 |
| Lip 0.062 (the previous take's) | 0.4437 | 0 | 34.10 |
| Lip 0.065, back 0.093 | 0.4437 | 2 | 36.03 |
| Lip 0.063, tilt 2.5 | 0.3206 | 0 | 34.89 |

At tilt 2.5, lip 0.064 and 0.065 at back 0.093 also passed the fit (35.33 and 36.36 degrees). Every variant built with no builder error. The walked treads' steepest combined tilt is 1.072 degrees at tilt 2.0 (0.969 at 2.5): `set_walked` clamps the along and across tilts each at `proxy_tread_tilt_max_deg` 1.0, as before this take. Risers 0.281 to 0.328 m.

## Walk (movement story 017's walk shot on the current bake)

Retaken 2026-12-14 after ruling 55 on this take's cold bake, with the command above, into a scratch folder (exit 0); `pose-NN` copied over `after-NN-*.png` and the log over `after-run-log.txt`.

`WALK total walkable_blocked=0 contact_blocked=20 landings=1 most_roll=0.000000 timeouts=[] black_shots=[] frames=2536`

Against story 017 (walkable_blocked 0, no timeouts, one landing on the drop, roll 0): met. The one landing is `drop_off_walkway`. `contact_blocked` is 20, as on the previous two takes.

Bob and eye, read as story 017's evidence reads them (the scratch reader `legs.py`): bob is the lift less step smoothing's gap; a step is a feet rise over 0.05 m in one frame; the gap after a step is what was left less the rise, closing in a straight line over `step_smooth_time` 0.08 s. The log gives the feet to 1 mm, so a riser and the bob on its frame read to about 0.001 m.

Limits, story 017 ruling 6 (from story 087 ruling 46 (c)): bob change at most 0.0105 m a frame. On a frame with no step, eye rise less feet rise at most 0.0105 m, read to the log's 1 mm. On a step's frame, eye rise at most the leg's largest riser x 0.2083 + 0.0105.

| Leg | Bob's largest one-frame change | No-step frames: eye rise less feet rise (0.0105) | Step frames: eye rise (limit) | Feet's largest one-frame rise, fall |
|---|---|---|---|---|
| road | 0.0104 (frame 91) | 0.0111 (109) | | +0.005, 0.000 |
| to_shut_gate | 0.0105 (415) | 0.0112 (316) | | +0.004, 0.000 |
| press_shut_gate | **0.0189 (486)** | 0.0105 (479) | | +0.005, 0.000 |
| court | 0.0105 (564) | 0.0110 (834) | | +0.005, -0.005 |
| wall_hug_45 | **0.0106 (1013)** | 0.0107 (979) | | +0.005, -0.004 |
| to_stair_side | 0.0104 (1114) | 0.0112 (1276) | | +0.004, -0.004 |
| to_stair_foot | 0.0105 (1427) | 0.0113 (1391) | | +0.004, -0.006 |
| stair_lower, 9 risers: 0.290, 0.333, 0.318, 0.282, 0.315, 0.281, 0.309, 0.305, 0.288 m | 0.0105 (1553) | 0.0086 (1511) | 0.0736 (1544) (0.0799) | +0.333, -0.002 |
| stair_upper, 5 risers: 0.288, 0.283, 0.283, 0.311, 0.328 m | **0.0118 (1718)** | 0.0044 (1703) | 0.0742 (1733) (0.0788) | +0.328, -0.001 |
| onto_walkway | 0.0105 (1789) | 0.0108 (1789) | | +0.001, -0.002 |
| walkway_east | 0.0104 (1859) | 0.0104 (1859) | | 0.000, 0.000 |
| walkway_west | 0.0104 (2009) | 0.0104 (2009) | | 0.000, 0.000 |
| drop_off_walkway | **0.0300 (2342)** | 0.0105 (2337) | | +0.002, -0.223 |

Step frames: both stair legs are within their eye limits. No-step frames: every leg is within 0.0105 m read to the log's 1 mm (largest to_stair_foot's 0.0113 at frame 1391: eye 0.0133, feet +0.002).

Over the bob limit:
- the three accepted under ruling 46, unchanged: stair_upper 0.0118 (frame 1718, its 3rd riser's frame; 1716 on the previous take), press_shut_gate 0.0189 (486), drop_off_walkway 0.0300 (2342);
- **new: wall_hug_45 0.0106 at frame 1013**, 0.1 mm over. It is the frame the feet meet the wall: x stops at 83.691 (83.630, 83.689, 83.691 over frames 1011 to 1013) with the feet level (y -0.000), lift -0.0237 to -0.0131. It read 0.0105 (frame 961) on the previous take. Reported, not judged (ruling 52 (c)).

Ruling 52 (c), the court leg at roll 0.4: bob 0.0105 (frame 564), not over; no-step eye less feet 0.0110 at frame 834 (eye 0.0090, feet -0.002 at (73.629, 0.105, 30.213)), within the 1 mm reading; the feet now rise and fall up to 5 mm a frame (4 mm at roll 0.3 and scale 0.12).

Roll: 0.000000 in every frame. The staged poses' feet: pose 01 y -0.163, 04 -0.137, 05 -0.101 (previous take -0.123, -0.102, -0.076).

## Determinism and worst view

Measured 2026-12-14 by QA on this build, no file in the repo changed for it but this section.

**Deterministic.** Three bakes of the gate court compared file by file with `cmp`: (a) the bake on disk (this take's cold bake above, 57.999 s of steps), (b) `godot --headless --path . -s res://tools/bake_all.gd` warm (light cache reused; 46.794 s of steps, `bake_all` 48.5 s), (c) `light_cache.bin` deleted, then the same command cold (56.030 s of steps, `bake_all` 57.8 s, 58.39 s wall clock). `assets/baked/gate_court/` is left as (c).

- The same 69 files in all three. Byte for byte the same in a, b and c: `bake_mesh.res`, `manifest.res`, `map.png`, `map.png.import`, `light_cache.bin`, the collision, nav and material files, every file but the four below.
- `0_0/cell.scn` (first difference at byte 2058580), `1_0/cell.scn` (byte 1913396) and `parts/gate__main.scn` (byte 16792): same size each bake; the 7 to 16 differing bytes lie only inside each packed scene's `node_ids` array (the engine's node ids at pack time), as recorded before. No other byte differs.
- `report.txt`: with the `Step ...`, `Steps in all` and `cell N_N: ... made in N ms` lines left out, a and c are the same; b differs only in its three light lines, `light:` and both `sun split` lines reading "reused from the light cache" in place of "worked (no light cache ...)", with the same inputs hash and keys.
- Chance in the new code: `worn_stone.gd` draws only from `RandomNumberGenerator`s made by `_stream(call_name)`, whose seed is `seed_for(call_name)` (the stair, the paving and the corner dirt; chips, slabs, riser and going spreads and dirt runs take the stream passed down). `place_builder.gd` draws only through `seed_for` (`_noise(seed_for(...))`). Neither file calls the global `randi`, `randf`, `randomize`, `Time` or `OS` timing.

**Worst view on the walk** (ADR-0013 Decision 5: 300,000 primitives and 1,000 draw calls). The walk shot run from a scratch copy of the project on bake (c), with the command above, printing `RenderingServer.get_rendering_info` `RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME` and `RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME` after each `frame_post_draw` (gl_compatibility, llvmpipe, 1280 by 720). The run matched the take above: `WALK total walkable_blocked=0 contact_blocked=20 landings=1 most_roll=0.000000 timeouts=[] black_shots=[] frames=2536`, exit 0.

- Most primitives and most draw calls on the walk, one frame: **80,150 primitives, 10 draw calls**, frame 73, leg `arrival_marks`, feet (15.000, -1.265, 47.500); that frame holds the shot's two arrival marks. Without them: 80,126 primitives, 8 draw calls, first at frame 75, leg `road`, feet (15.009, -1.265, 47.493). Limits met, with 219,850 primitives and 990 draw calls spare.
- Boot frames before `exploring` (frames 1 to 72, not the walk): at most 80,360 primitives, 29 draw calls (frames 53 to 61).
- Before this story: no primitives or draw-call figure is recorded in this evidence, so there is no before figure to set against.

## Tests

Run on this take, one at a time, on the final code and this take's cold bake:

| Run | Result |
|---|---|
| `bash tests/run.sh place` | exit 0: 465 passed, 0 failed (40 suites, 465 tests) |
| `bash tests/run.sh world` | exit 0: 662 passed, 0 failed (72 suites) |
| `bash tests/run.sh gate_court_walk` | exit 0: 7 passed, 0 failed |
| `bash tests/run.sh movement` | exit 0: 258 passed, 0 failed (22 suites) |
| `bash tests/run.sh render` | exit 0: 323 passed, 0 failed (33 suites) |
| `bash tools/ci/spine_check.sh .` | exit 0, nothing listed |
| `bash tools/ci/render_check.sh .` | exit 0, nothing listed |

New tests on this take, each seen failing on the code before its fix:

- Ruling 54 (a), the far end: `place_builder_wear_test::test_the_stairs_far_end_stands_on_its_walked_far_end_at_every_row_with_the_kept_band` (seeds 1, 2, 3 and 7 at `lip_wear_band` 0.4: every drawn far-end corner at most `FRONT_SLACK` in front of the walked far end, read along the run). It failed first at 0.0053 m (seed 2). Fix: `_end_face` puts each column's lower corners on the walked far end at their own height (`_onto_walked_end`), `_walked_end_quads` shared with `_walked_flight`. Passes.
- Ruling 55 (c), the chip in front of the riser: `place_builder_wear_test::test_the_kept_rows_flight_at_the_kept_band_and_tilt_draws_no_face_in_front_on_any_seed` (the shipped kept row at band 0.4, tilt 2.0, lip 0.05 so no hollow fault hides a (d); seeds 1, 2, 3 and 7; proxy fit lists nothing). It failed first: `(d) a drawn face at (23.53, 2.14, 8.13) stands 0.059 m in front of its walked face` (seed 1). Fix: `_chip_end_max` in `worn_stone.gd` (see "The lip search"). Passes.

In `place` and `world`, all ten worn-stone world-measure cases pass (`place_world_measure_test::test_worn_stone_{kept,largest}_row_seed_{1,2,3,7,gate_court}_lists_nothing_and_fits_its_walked_surface`), as does ruling 51 (c)'s `test_the_stair_at_full_line_wander_keeps_its_hollows_narrow_and_no_face_in_front`. `WEAR_LARGEST` was checked field by field against the shipped rows by a scratch script: each of its 45 fields is the larger row's. No limit changed and no check loosened; the only knobs changed on this take are the two rows' `lip_wear_depth` (kept 0.062 to 0.054, yielding 0.06 to 0.058) and `WEAR_LARGEST`'s (0.062 to 0.058).

## Picture suite (`bash tests/picture/run_picture.sh`, exit 1)

Run in full on this take (after ruling 55). Every suite passes except `places_gate_court`: 7 of 58 checks failed, all seven check 10's signed stills (as expected, ruling 35). The run's other two failing lines follow from those seven: "PICTURE RUN FAILED: tests/picture/places_gate_court_picture.gd exited 1" and "... printed no 'PICTURE PASS' line". No reference was replaced and no tolerance changed.

**Check 7 passes.** Its three "07" lines (ruling 44 and ruling 50), as printed:

```
PICTURE info: 07 the mover's patch: a full cut over its 65 pixels (0 off any drawn up-facing triangle) would draw (86.7, 95.6, 109.2); drawn (90, 98, 111), so the engine's soft shadow leaves 2.8, 2.5, 2.1 in 255; its nearest sunlit corner's sun_keep (0.2863, 0.3412, 0.4588, 1.0) (noted, not judged)
PICTURE info: 07 the band (57.81, -0.05, 42.38): a full cut over its 78 pixels (0 off any drawn up-facing triangle) would draw (80.1, 87.7, 100.9); the band drawn (80, 88, 102); its nearest corner (noted, not judged): s 0.00, baked light (0.1373, 0.1529, 0.1765, 0.0), sun_keep (0.1725, 0.2157, 0.3216, 1.0)
PICTURE info: 07 the two full cuts (ruling 44): the mover's patch's (86.7, 95.6, 109.2) less the band's (80.1, 87.7, 100.9) is 6.6, 7.9, 8.3 in 255; the mover-against-band gap less it is 2.5, 2.4, 1.4
```

The rest of check 7's figures: the figure at the shadow's edge (58.00, -0.02, 41.12), the mover's shadow keeps 0.321 of the sun's and the baked shadow 0.199; the shade's depth is 0.531 of sunlit paving (per channel 0.492, 0.533, 0.628; wanted 0.50 to 0.62); the mover's full shadow is lighter than the rampart's baked shadow by 9.1, 10.3, 9.7 in 255 (6.4, 6.5, 6.1 on the previous take: the floor under the mover's patch rolls at 0.4).

**Check 8 passes.** The figure's dark side (77, 85, 101) over 49 pixels is -3.4, -2.8, -0.6 in 255 off the band's drawn shade (80, 88, 102); against the mover's shadow -12.5, -13.1, -10.3 (noted, not judged).

**Check 10 (7 failures, as expected).** These are story 018's signed stills, `SIGNED_MAX` 1 in 255. Each still's worst pixel as the suite prints it (960 by 540):

- 01-arrival-eye: 130 at (762, 253), drawn (212, 215, 201), signed (82, 88, 97).
- 02-gate-from-inside: 118 at (532, 319), drawn (6, 6, 9), signed (124, 120, 113).
- 03-court-from-stair-top: 103 at (28, 351), drawn (69, 76, 84), signed (172, 174, 174).
- 04-walkway: 99 at (604, 233), drawn (71, 75, 82), signed (170, 172, 173) (95 at (607, 230) on the previous take).
- 05-doorway-haze: 100 at (380, 357), drawn (130, 128, 121), signed (30, 33, 39).
- 06-figure-caster: 130 at (854, 125), drawn (82, 88, 96), signed (212, 215, 201).
- 07-figure-at-shadow-edge: 139 at (346, 108), drawn (73, 79, 87), signed (212, 215, 201).

Check 3's 1st-percentile luminance per still: 74, 48, 59, 62, 35, 75, 32.

Other suites: `place_cells_written` 3, `render_card_fade_and_cap` 44, `render_compression_steps` 42, `render_cutout_mips` 10, `render_dynamic_light` 16, `render_far_camera` 4, `render_far_forms_one_air` 33, `render_far_picture` 11, `render_fight_cards_order_and_haze` 38, `render_grounded_surface` 30, `render_grounded_variants` 47, `render_light_through_doorway` 18, `render_plain_surfaces` 84, `render_screen_and_haze` 68, `render_see_through_card_lit` 12, `render_shade_patch_and_skirt` 44, `render_shadow_look` 6, `render_shadow_tone_bound` 80, `render_texture_import` 40, `render_warm_up_own_shaders` 4, the kept-view run (2 of 2), `picture_runner_selfcheck` 11: all pass.

## Pass marks, measured (ruling 52 (b))

Measured on 2026-12-14 after ruling 55 by a scratch GDScript (`zz_b54_measure.gd`, ruling 52's script with only its output path changed, copied into `tools/` for the run and deleted after). It builds the gate court from its sources with the shipped kept row (lip 0.054; the same geometry the cold bake built: stair hollows to 0.054 m, 1724 walked triangles, no proxy fault), and projects lines through each view's own camera, as a pinhole at the view's vertical fov:

- pose 05 and pose 04: `gate_court_walk_shot.gd`'s `_POSES` (05 feet (65, 38), yaw 225, pitch -10; 04 feet (60.118, 42.265), yaw 0, pitch 0), the eye 1.6 m over the feet found on the walked surface, fov 60 at 1280 by 720;
- still 06: `places_gate_court_picture.gd`'s figure still (the figure at 0.55, 0.45 of the court, eye at `FIGURE_CAMERA` 6 m to the side and 1.5 m back from the sun, 1.6 m up, looking at the figure 0.6 m up and 1.2 m sunward), fov 75 at 960 by 540, the sun toward (0.612372, 0.5, 0.612372) from the bake report; the figure's ground height read from the drawn paving, not the baked cells.

Lines: each tread's drawn nosing (the vertices both its top and its riser share, in order across the flight) and each paving course joint (z constant, along x; the far slab's lit edge, 5 mm past the joint's half width, every 0.05 m, read from the drawn paving's top). Each line is cut every 0.05 m; a point counts when it falls inside the art director's frame region and a ray from the eye to 5 mm over it meets no drawn face. "Off chord" is the largest pixel distance of a line's counted points from the straight line through its first and last. For neighbour nosings, over their shared screen-x span, the vertical gap between them: its change end to end, and its largest change. "Roll alone" is the same course line on the walked floor (the roll with no slab settle or tilt). The figure, the mover and the bake's light are not in the measure.

**After-05, nosings (region x 470 to 690, y 120 to 300), treads from the bottom.** Mark: at least 4 px on the lower six, at least 3 px above them. Off chord in the region (the whole line in frame in brackets); ruling 53's figures at lip 0.066 for comparison.

| Tread | Eye, m | In region: span, off chord, px | Whole line in frame: span, off chord, px | Mark | Met | At lip 0.066 (ruling 52's take), px |
|---|---|---|---|---|---|---|
| 1 | 8.7 | not in region | 90, 3.69 | 4 | not in region | 4.51 (frame) |
| 2 | 8.8 | not in region | 104, 5.01 | 4 | not in region | 6.14 (frame) |
| 3 | 9.1 | 44, 1.10 | 86, 3.58 | 4 | no | 0.94 |
| 4 | 9.6 | 66, 2.60 | 82, 3.26 | 4 | no | 3.34 |
| 5 | 9.9 | 99, 3.13 | 99, 3.13 | 4 | no | 3.83 |
| 6 | 10.1 | 98, 2.73 | 98, 2.73 | 4 | no | 3.38 |
| 7 | 10.6 | 84, 3.01 | 84, 3.01 | 3 | yes | 2.91 |
| 8 | 11.0 | 94, 1.82 | 94, 1.82 | 3 | no | 2.30 |
| 9 | 11.5 | 81, 2.90 | 81, 2.90 | 3 | no | 3.55 |
| 10 | 11.9 | 91, 2.43 | 91, 2.43 | 3 | no | 2.35 |
| 11 | 12.3 | 92, 2.94 | 92, 2.94 | 3 | no | 3.34 |
| 12 | 12.9 | 83, 2.40 | 83, 2.40 | 3 | no | 2.90 |
| 13 | 13.2 | 66, 1.57 | 82, 2.85 | 3 | no | 1.94 |
| 14 | 13.6 | hidden (6 of 6 points) | 80, 5.37 | 3 | not seen in region | hidden |

Neighbours (mark: not parallel within 2 px end to end), end-to-end gap change (largest change) px: 3-4 0.97 (2.99) no; 4-5 1.53 (3.56) no; 5-6 0.50 (3.29) no; 6-7 1.13 (3.09) no; 7-8 0.54 (2.62) no; 8-9 2.15 (4.13) yes; 9-10 0.18 (2.73) no; 10-11 2.28 (4.49) yes; 11-12 3.86 (5.10) yes; 12-13 0.47 (1.96) no. Pairs 1-2, 2-3 and 13-14 share no span in the region.

**The stair's mark is not met**: 1 of 12 treads in the region (tread 7, 3.01 px), and 3 of 10 neighbour pairs (ruling 53 (d) at lip 0.066 on the unbaked build: treads 9 and 11, 4 pairs). The lawful lip, 0.054 m, is shallower than ruling 52's 0.066 m and the art director's last look (0.062 m). By ruling 52 (d) and ruling 53, the stair's read is with the creative director.

**After-04 (band y 430 to 520) and still 06 (band y 250 to 330), course lines.** Mark: one middle-distance course line at least 6 px off straight in each. The paving is unchanged by rulings 54 and 55, and every figure is the same as ruling 52's take.

| View | Course z | Eye, m | Span px | Off chord px | Roll alone px |
|---|---|---|---|---|---|
| after-04 | 29.592 | 13.1 | 1106 | 9.39 | 9.13 |
| after-04 | 30.422 | 12.0 | 1253 | 14.12 | 13.95 |
| after-04 | 30.925 | 11.5 | 1279 | 14.54 | 14.40 |
| after-04 | 31.628 | 10.8 | 1278 | 15.29 | 14.73 |
| after-04 | 32.150 | 10.3 | 1279 | 14.83 | 14.56 |
| after-04 | 32.895 | 9.5 | 1275 | 13.77 | 13.40 |
| after-04 | 33.892 | 8.5 | 1277 | 10.02 | 10.13 |
| still 06 | 25.971 | 8.5 | 547 | 3.95 | 3.53 |
| still 06 | 26.884 | 8.3 | 515 | 6.67 | 6.34 |
| still 06 | 27.401 | 8.2 | 461 | 8.25 | 7.82 |
| still 06 | 28.108 | 8.4 | 372 | 8.75 | 8.87 |
| still 06 | 29.003 | 8.9 | 268 | 5.61 | 6.42 |
| still 06 | 30.925 | 11.0 | 143 | 6.04 | 5.39 |

The rest: after-04 at 14.5 m 4.34 and at 5.8 to 7.8 m 4.81 to 19.54; still 06 under 5.0 px everywhere else (0.44 to 5.00 at 9.6 to 21 m). **The court's mark is met** in both views: in after-04 every course from 8.5 to 13.1 m bends 9.4 to 15.3 px, nearly all of it the roll; in still 06 three courses at 8.2 to 8.4 m bend 6.7 to 8.8 px, and one at 11.0 m 6.0 px. Measured on the built geometry through each pose's camera; the frames and stills of this take are the bake of that geometry.

## Rulings applied

- 36: after the art director's NOT SIGNED, fix the artefacts first (cause named, a check added), roll the court, and raise the stair's wear until it reads from the court.
- 37: the dark specks are corners the light bake calls buried; dirt laid in front of the warped wall face, and buried-but-open corners told apart.
- 38: still 03's black pixels are a T-junction crack on the rampart's top edge (shared column split, open-edge check), and `is_buried` takes a back-face share (`PlaceLightCache.FORMAT` 4).
- 39: the roll is held at the contact height within `contact_fade` and grows over `floor_roll_reach`; `tread_short_max` stays 0; dirt laid after the walls it meets; new tests seen failing first.
- 40: the rampart takes the `WALK_STEP` split on all six faces; a crack is an open edge with an unshared vertex beside it; the stair's 45 cracks must be closed in `worn_stone.gd`.
- 41: the hole-rim count replaced by a coverage check, the dirt test seen red, the stair's cracks fixed (0 now), and `unfilled_faults` on `wall #5` left to the technical artist.
- 42: a ray counts as from behind when it crosses more faces from behind than from the front (`_crossings`); the sunk-foot assertion must be seen failing on the old rule.
- 43: check 7's shadow edge reads the place's own reach, and its patch reads only the triangles that overlap it in plan; the near-black scan of the stills recorded.
- 44: check 7 judges each shadow against the full cut of its own ground; limits unchanged.
- 46: the walk's bob at sign-off: `stair_upper`'s 0.0118 m (frame 1716) accepted, no fix; the 1 to 2 mm of extra eye rise on the rolled paving accepted (0.0102 to 0.0103 m with the feet's rise taken out); story 017's ruling 6 slope wording (no-step eye rise less feet rise at most 0.0105 m); press_shut_gate 0.0189 and drop_off_walkway 0.0300 unchanged and left with the owed bob-formula follow-up.
- 47: the art director's points 2 and 3 taken as given in the gate court's kept wear row only (`line_wander` 0.10, `lip_wear_depth` 0.09, `floor_roll_scale` 0.12); the bake's checks must pass unchanged; the walk read under story 017's ruling 6; a failing check reported with figures before any value is lowered.
- 48: 0.09 m breaks the wear slope rule (at most 0.063 m at `lip_wear_back` 0.09 and 35 degrees); `lip_wear_depth` is 0.062, and `PlaceBuilderFixtures.WEAR_LARGEST` takes the kept row's three new figures.
- 49: ruling 48 as run, two faults found, not loosened: (a) the wander moved the drawn nosing off the walked one (hollows 0.100 to 0.105 m wide at `WEAR_LARGEST`, a drawn face 0.006 m in front on the kept row's seeds 1 and 3), to be kept to ADR-0001 (e) in `worn_stone.gd` with no knob lowered and no fit limit changed; (b) check 7's band corner 3.8 to 5.5 in 255 lighter than its full cut, the cause to be found before any change.
- 50: ruling 49 (b) as found: the bake was right; the picture test judged one corner against a 0.5 m square's mean on the 0.12 roll. Each patch's full cut is now read over its own pixels as the shader interpolates them (`_full_cut_mean`), every pixel on a drawn up-facing triangle; limits unchanged.
- 51: ruling 49 (a) as built: the dish's back column placed by its plan distance from the drawn nosing (`_lip_column`); `_clip_back` puts each tread's back corner, the top tread's back edge and `_end_face` on the walked chord; a new test (seeds 1, 2, 3 and 7, lip backs 0.09 and 0.095) seen failing on the old code and passing now.
- 52: the art director's third NOT SIGNED: the nosing mark revised (at least 4 px on the lower six treads, at least 3 px above with a visibly broken lit lip, neighbours not parallel within 2 px); the court's mark stays. (a) In the kept row only, inside the fixed limits: `lip_wear_back` 0.095, `lip_wear_depth` 0.066, the lip share's floor made the knob `lip_share_min` (0.85), `lip_wear_band` 0.4, `tread_tilt_max_deg` 2.5 with 2.0 kept if the fit loop shrinks the tilt scale, `floor_roll` 0.4 and `floor_roll_reach` 2.0. (b) The marks measured per line through each view's camera, not judged by eye. (c) The walk read under story 017's ruling 6, the roll not lowered. (d) If the take does not meet the marks, the look question goes to the creative director.
- 53: ruling 52 as run: the court is met, the stair goes to the creative director. (a) `proxy_fit` reads a hollow 2b(d - 0.03)/d across, so at back 0.095 the lip is at most 0.0633 m before the tilt; the kept lip set to 0.062 on the gate court's seed. (b) At tilt 2.5 the fit loop shrank the tilt scale (0.4437 to 0.3206), so the drawn tilt stays 2.0. (c) `lip_share_min` a knob (0.85 kept, 0.6 yielding). (d) Measured: the court's mark met, the stair's not; two answers open to the creative director (close 087 with the stair as worn as the limits allow, story 088's unequal tread lengths carrying the outline; or reopen a limit, the technical director's).
- 54: ruling 53 as run. (a) The far end at band 0.4 stood 0.0055 m in front of the walked far end (seed 2); fixed at its cause (`_onto_walked_end`), the new test seen failing first (0.0053 m). (b) 0.062 is not lawful on the fixtures' seeds; the lip set by a search in 0.002 m steps, every wear test and world-measure fixture, every seed and both rows; `WEAR_LARGEST` follows; no limit changes. (c) Criterion 6 read on the steps figure; story 089 before further place-pipeline feature work.
- 55: ruling 54 (b)'s search as run. (a) The yielding row's lip is 0.058. (b) The kept row's hollow faults clear at 0.054. (c) A (d) fault on kept seed 1, which the lip does not move, is a code fault in `worn_stone.gd`, fixed at its cause with a test seen failing first, not hidden by a knob (found to be a chip's back facet read as the riser above's face; `_chip_end_max`). (d) The kept row's search reruns; the deepest lawful lip is the kept row's value (0.054), `WEAR_LARGEST` follows the larger row (0.058), and the creative director is told the final lip with the frames.

## Sign-off

- **Art director**: NOT SIGNED, 2026-12-14, on this build (six pairs and seven stills looked at whole, by eye, llvmpipe read for shape and layout only). (1) Answered: near-black counts are at or under story 018's signed stills in 01 to 06 (02 1, 03 3, 06 0), after-02's second nosing is clean, and still 07's passage strip (x 800 to 862, y 249 to 253) is accepted as true cover under ruling 45. (2) Not answered: in after-05 the lowest four treads show the dished lip, but from the fifth tread up (about x 470 to 690, y 120 to 300) the nosings still run as parallel ruled lines and the open side as an even sawtooth, because `line_wander` 0.05 m and `lip_wear_depth` 0.055 m come to about 3 px at 10 to 15 m; ask: in the kept row raise `line_wander` to 0.10 and `lip_wear_depth` to 0.09 (`lip_wear_back` stays 0.09, under `proxy_hollow_width_max` 0.1), so that in after-05 every nosing in that region sits at least 4 px off the straight line between its ends and no two neighbours run parallel within 3 px (unequal tread lengths stay with story 088, ruling 39 (b)). (3) Not answered: slabs tilt one by one but the field does not swell, since in after-04 the middle-distance courses (y 430 to 520) and in still 06 the courses behind the figure (y 250 to 330) run straight from frame edge to frame edge, because `floor_roll_scale` 0.05 (a 20 m wave) is longer than the court's free middle once `floor_roll_reach` 3.0 m holds the edges level (the court leg's feet rise at most 0.001 m a frame); ask: `floor_roll_scale` 0.05 to 0.12 with `floor_roll` kept at 0.3 (about an 8 m wave, slopes near 13 degrees, under `wear_slope_max_deg` 35), so that one middle-distance course line in after-04 and one in still 06 each depart at least 6 px from straight, with the game designer judging the court leg's eye rise against it (already 0.0113 m over 0.0105 m). Story 018's signed stills are not replaced.
  History: NOT SIGNED (2026-12-14) on the earlier build, with three points:
  1. "Artefacts that check 10 at 1 in 255 would lock in: near-black pixels, darker than the gate passage's interior, in still 02 (22, 21, 19 at 303, 325, the gatehouse's left foot) and still 03 (13, 13, 15 at 42, 329, the walkway edge over the flight), dark notches along the flight's open-side arris in still 03, and specks on the second nosing in after-02." Answered by rulings 37 and 38 (dirt laid in front of the warped face, buried corners told apart, the rampart's T-junction crack closed, the open-edge and unfilled-corner checks) and 40 to 42; near-black counts above; no specks on after-02's second nosing.
  2. "From the court (after-05, still 03) the flight still reads as a ruled sawtooth with parallel nosings, because the wear sits below reading distance." Answered by rulings 36 and 39 (deeper lip, nosings dished at the middle, more wander; unequal tread lengths deferred to a follow-up story, ruling 39 (b)).
  3. "The court does not roll: slabs tilt one by one, but the field stays level from wall to wall in ruled, straight courses (after-04, still 04)." Answered by rulings 36 and 39 (a) (`floor_roll` raised, held at the contact height within `contact_fade` and grown over `floor_roll_reach`).
  On SIGNED, story 018's signed stills are replaced by `stills/01..07` in the art director's name (ruling 35).
  Re-check after rulings 47 to 51 (the current verdict): NOT SIGNED, 2026-12-14, on the retake (line_wander 0.10, lip_wear_depth 0.062, floor_roll_scale 0.12). Six pairs and seven stills looked at whole against their befores, at full size, by eye: no pixel trace tool was used, so the pixel figures below are read by eye and worked from the walk shot's fov 60 (about 624 px focal at 1280 by 720). Gains kept: after-02's nosings kink and dip with no specks; after-06's nosings run out of line; after-01, after-03 and stills 02 to 05 and 07 read as coursed, settled paving with no new artefact. (2) Not met: in after-05 (x 470 to 690, y 120 to 300) the lowest treads bend, but from about y 260 up each nosing runs straight to within about 2 px and neighbours run parallel within 3 px. Cause: from the court a nosing's bend is its lip (`lip_at`: the tread's lip share 0.6 to 1.0 x `lip_wear_depth`), 0.037 to 0.062 m, 1.8 to 3.2 px at 12 m; `line_wander` moves the nosing in plan, near the view line from here, under 1 px on screen. Inside the fixed limits the deepest lip is 0.10 x tan 35 = 0.070 m, 3.6 px at 12 m, so my 4 px mark cannot be met above about 10 m from the eye. I set it without working the projection and revise it (the mark is mine): the lower six treads each at least 4 px off straight; above them each nosing at least 3 px off straight with its lit lip line visibly broken at the walking line; no two neighbours parallel within 2 px end to end. Asks, kept row, after-05's region: (a) `lip_wear_back` 0.09 to 0.095 (ruling 51 (c)'s test already passes there, under `proxy_hollow_width_max` 0.10) and `lip_wear_depth` 0.062 to 0.066 (0.095 x tan 35 = 0.0665, inside 35 degrees); (b) the tread's lip share (`worn_stone.gd`, `f.lip`, randf_range(0.6, 1.0), not yet a knob) floor 0.6 to 0.85, so no upper nosing draws a shallow lip (the deepest lip is unchanged by it); (c) `lip_wear_band` 0.6 to 0.4, so the wear gathers at the walking line and reads as a kink, not a long sag (its fall along the nosing stays near 10 degrees); (d) `tread_tilt_max_deg` 2.0 to 2.5 for unparallel neighbours, the walked tilt still clamped at `proxy_tread_tilt_max_deg` 1.0 and the drawn top inside `proxy_above_max` and `proxy_below_max`; if the fit loop shrinks the flight's tilt scale below today's, keep 2.0 and report the scale. (3) Not met, at lower confidence: in after-04 (y 430 to 520) and still 06 (y 250 to 330) courses step slab by slab by 1 to 3 px, but no course line bends as a whole by 6 px that I can see. At 6 to 13 m a 6 px bend needs 0.06 to 0.13 m of roll along the line, and the poses' feet (-0.123 to -0.076 m) put the court's roll near 0.1 m, so it sits at the edge. Asks: (e) `floor_roll_reach` 3.0 to 2.0 (the free middle grows; `contact_fade` 0.6 still holds contacts level) and `floor_roll` 0.3 to 0.4 at `floor_roll_scale` 0.12 (slopes near 17 degrees, under `wear_slope_max_deg` 35; the paving's walked floor is the roll, not a tread, so the 1 degree tread tilt is untouched), the game designer reading the court leg under story 017's ruling 6. (f) Evidence: the next take traces each named line (edge position every 10 px) and records, in px, each nosing's largest departure from its chord in after-05's region, each neighbour pair's end-to-end slope difference, and the chosen course line's departure in after-04 and still 06, so the marks are measured, not read by eye (mine included). Unequal tread lengths stay with story 088. Story 018's signed stills are not replaced.
  Sign-off under creative director ruling 57 (the current verdict): SIGNED, 2026-12-14, on the take after ruling 55 (kept lip 0.054 m), on ruling 57 (c)'s two grounds only, looked at whole, at full size, by eye against their befores (llvmpipe, read for shape and layout only). (1) The court's roll: met. Before-04 and before-pictures 03 and 06 are one plane. After-04's middle-distance courses (y 430 to 520) and still 06's courses behind the figure (y 250 to 330) bend as whole lines across the frame, and still 03 shows the field swelling from the stair foot to the gatehouse. Measured: after-04 9.39 to 15.29 px on every course from 8.5 to 13.1 m, still 06 6.04 to 8.75 px on four courses (z 26.884, 27.401, 28.108, 30.925), against 6. (2) The stair's close-up wear (art bible Section 3): met. After-02: risers of visibly different rise, every nosing kinked or dipped at the walking line, no two parallel, the open ends stepping out by different amounts, the flight built up against its wall with the rampart's wave over it, where before-02 was four ruled boxes. After-03: the parapet's top waves and the stair's open-side foot is broken where it meets the paving. After-06: every nosing wavers out of line with the next and the treads differ in depth and shade, against before-06's parallel ruled lines. No tread reads level, no nosing ruled straight. After-05's nosing figures (1 of 12 treads, 3 of 10 pairs) stay as figures, not a mark; the flight's outline from the court is story 088's. Not grounds, noted: new near-black counts 0, 1, 3, 0, 0, 0, 60 (stills 01 to 07). Still 07's 60 lie at the west gate passage's floor, largest 14 px at x 806 to 819, y 244, in the arch's dark foot where ruling 45 (c)'s strip was, and read as that passage's cover, not a crack; they are untraced, so check 10 locks them in at 1 in 255, and a later story that lights the passage floor traces them first. Stills 01, 02, 04, 05 and 07 show the same coursed, settled paving with no new artefact by eye. Story 088's thresholds stand as written (4 px on the lower six corners, 3 px above, 2 px between steps): at pose 05 a cut along the tread moves its corner about 0.7 x 624 / d px per metre, so the marks need about 0.09 m of cut at 9.5 m and at 12.5 m, to be read against the largest `tread_short_max` its limits allow. Story 018's signed stills are to be replaced by `stills/01..07` in my name (ruling 35); the file names match one for one (01 to 07, `*-960x540.png`). Copied 2026-12-14 by the lead on this sign-off: story 018's seven stills replaced by `stills/01..07`, and story 018's evidence.md carries the line.
- **Game designer**: SIGNED (2026-12-14), on the bob figures, with a new slope wording below for the lead to rule on. (1) stair_upper's bob change of 0.0118 m at frame 1716 is accepted, no fix asked: it is 0.0013 m over, about the reading's own precision (feet and riser read to 1 mm, and frame 1715 is the frame the previous gap closed); the next changes (0.0096, 0.0080, 0.0053, 0.0019) follow formula 7's curve; the eye rises only 0.0113 m on that frame; and 1.3 mm is about a third of a picture line at 2 m (Visual/Audio note on `bob_height`), so the player cannot see it. (2) The 1 to 2 mm of extra eye rise on court, wall_hug_45, to_stair_side and onto_walkway is accepted: it is the feet climbing the rolled paving this story was asked to make, and the view must climb with the ground or it would sink toward it. Less the feet's rise, court, wall_hug_45 and to_stair_side read 0.0102 to 0.0103 m, inside the bob limit; onto_walkway's 0.0108 is within the 1 mm reading. The limit is what is wrong on a slope, not the walk. Proposed wording for story 017's walk limits: "Bob change at most 0.0105 m a frame. On a frame with no step (feet rise of 0.05 m or less), the eye rises with the feet: eye rise less feet rise at most 0.0105 m a frame, read to the log's 1 mm. On a step's frame, eye rise at most the leg's largest riser x (1/60) / 0.08 + 0.0105." Under it road and press_shut_gate pass as well, and to_shut_gate (0.0142 less 0.003 = 0.0112) is within the 1 mm reading. (3) press_shut_gate's bob 0.0189 and drop_off_walkway's 0.0300 are unchanged by this story and not judged as its faults: they stay with formula 7's follow-up owed from story 017 (the bob at landing and the step-off drop), with the stop against a shut gate added to it.
- **Lead**: PENDING.
