# Story 017: The player walks, turns, looks, climbs the stair and drops off the walkway of the baked gate court in first person, the picture drawn by the render bridge from Movement's view, level and steady

> **Epic**: Party movement and the party view
> **Status**: Done 2026-12-14 (re-run after the wall-slide fix and story 018; both sign-offs given)
> **Layer**: Core (`src/gameplay/movement/`), shown through Foundation (`src/render/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

The epic's aim in one run: the real game, booted, the gate court loaded behind Loading, the party placed at its arrival, keyboard and mouse driving `move` and `look`, and the render bridge writing the one camera from the keeper's shown pose in `f6_present`. ADR-0010 Guideline 8 says the first story on a real place waits for Validation 20 (P1 to P4 and P9 on a baked place: 0 blocked pieces on walkable paths); world-queries story 033 owns that validation, and this story runs it on the gate court first.

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 9, 11, 19, 24; Game Feel; AC-21 (Visual parts).
**Requirement**: `TR-movement-014` (one camera, drawn from 0.1 m), `TR-movement-001` (on a baked place), `TR-movement-005`, `TR-movement-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0017 (Decisions 2, 6: the render bridge writes the camera from the shown pose); ADR-0010 (Guideline 8, Validation 20); ADR-0008 (loading a baked place, arrival); ADR-0001 (the baked gate court)
**ADR Decision Summary**: Movement owns the view's values; the render bridge alone makes and writes the one `Camera3D`, last in `present`, `KEEP_HEIGHT`, near 0.1; the party arrives at the manifest's arrival point through `place_at`.
**ADR Version**: ADR-0017 2026-12-13; ADR-0010 2026-12-13; ADR-0008 2026-12-13; ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility renderer (period-rendering story 001); run as `.claude/docs/run-and-observe.md` says for Godot: launched and observed, frames retained. Depth precision at `view_near` 0.1 needs a real graphics card (Known Gaps): note the card the frames were taken on; llvmpipe frames are accepted for layout, not for depth fighting.

**Control Manifest Rules (Core, The party view; Combat presentation and the camera)**:
- Required: the one `Camera3D` is written once a frame, through `_write_camera` in the render bridge. (ADR-0017 D6)
- Forbidden: `Camera3D` attributes, `h_offset`/`v_offset`, or a Tween on the camera. (ADR-0017 Alternatives)

---

## Acceptance Criteria

- [x] **GIVEN** the game launched windowed at 1280 by 720 with the gate court loaded and the party at its arrival, **WHEN** a mark is placed 30 deg above the view line at the picture's middle, **THEN** it sits on the picture's top edge at the starting `view_fov` 60; a frame is retained. (AC-21, picture part)
- [x] **GIVEN** the party walking the court, climbing the stair, turning on the stair, and dropping off the walkway's edge, **THEN** frames taken while walking, mid-stair, at the landing's dip, and while riding the gate's part (if it moves) show the horizon level in every one, and no wall or floor is cut by the near plane when hugging a wall at 45 deg; frames retained. (AC-21, horizon; TR-movement-014's 0.1 m)
- [x] **GIVEN** the same run, **THEN** the stair is climbed with no jolt the observer can see (step smoothing), the walkway drop shows one dip, and no blocked piece is logged on any walkable path (Validation 20 on the gate court); the run's log is kept beside the frames.
- [ ] **GIVEN** the frames and log, **THEN** the game designer (feel) and the art director (picture) sign off in the evidence file, or name what fails.

---

## Out of Scope

- The playtest questions of Game Feel (whether 5.0 m/s and the factors are right). The return fade picture (EPIC.md producer decision 9).

---

## Files

- No new game code expected; fixes found go to the story that owns them.
- `production/qa/evidence/party-movement-story-017-gate-court-walk/` (frames, log, sign-off)

---

## QA Test Cases

Manual check (QA lens applied by the producer, 2026-12-14; QL-STORY-READY: ADEQUATE):
- Setup: `godot --path . --windowed --resolution 1280x720`, start, gate court, arrival.
- Verify: the four criteria above in order; each frame named for its criterion.
- Pass condition: every frame retained, horizon level in each (roll 0 by inspection against the court's verticals), no near-plane cut, no blocked piece in the log, both sign-offs present.

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained frames and log in `production/qa/evidence/party-movement-story-017-gate-court-walk/`, with the game designer's and art director's sign-off.
**Status**: [x] Created 2026-12-14: `production/qa/evidence/party-movement-story-017-gate-court-walk/` (`evidence.md`, 9 frames, `run-log.txt`, `stamp.txt`); game designer SIGNED and art director SIGNED (re-checked) on the re-run, 2026-12-14

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-014-same-at-any-step-rate-and-bounded-work.md`, `story-015-app-builds-movement-and-hands-the-view.md`, `story-016-the-worlds-measure-checked-on-a-built-place.md`
- Other epics: `production/epics/period-rendering/story-007-the-one-camera-written-last.md`; `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`; world-structure-and-loading (loading a baked place; arrival); world-queries-and-navigation story 033 (Validation 20, owed).
- Unlocks: Milestone 2's walk.

## Lead rulings (2026-12-14, lead programmer, before build)

1. **The gate stays shut; the walk is staged.** Nothing in the booted game opens the portcullis (no owner moves App's only `PartMover`; puzzle state is place-pipeline story 054, not built). The walk script walks the road to the shut gate and takes that frame, then stands the party inside the court with the public `Movement.place_at(point, yaw)`, found on the ground with `world_query.ground_at` from about 10 m up, and logs that step plainly (`.claude/docs/run-and-observe.md` allows reaching the state). The "riding the gate's part" frame is not applicable until a story moves the gate in the game. Opening it through App's private `_part_mover` is turned down: it moves only the body, and it reaches into App's private state.
2. **ADR-0010 Validation 20's first pass is this container run on gate court**, labelled advisory; the reference-machine pass stays owed (world-queries story 033, not yet written).
3. **Movement gains one public read, `blocked_pieces_last_step() -> int`,** returning the walker's `pieces_undone_last_step`, with a doc comment and a unit test. The walk script reads that, not the private `_walker`. Seam retries and walk events may be read the same way if needed: add a public read, not a private reach.
4. AC-4's game-designer and art-director sign-offs are the leads'; the builder leaves them marked awaiting and the story In Review.
5. **(2026-12-14, after the re-run) Done.** The game designer signed on the re-run: the wall_hug leg reaches the east wall and slides at 3.53 m/s with 0 blocked pieces (GDD rule 12, AC-14), and the stair bob's largest one-frame change is 0.0104 m, the same as flat ground, with story 018 in. The art director re-checked frames 05 and 06 and kept the sign-off. Still owed, not blocking, each to its own story: the east wall's hitches and hole (place-pipeline 085), the bob at landing and the step-off drop of formula 7 (game designer's GDD follow-up), the gate-riding frame (when a story moves the gate), a playtest, and a real-card pass for depth and lighting (ADR-0010 Validation 20).
6. **(lead, 2026-12-14, from place-pipeline story 087) The eye-rise limit on a slope.** On rolled paving the feet climb a few millimetres every frame with no step, and the old eye limit (0.0105 m a frame) counted that climb as bob. From now on the walk limits read: bob change at most 0.0105 m a frame. On a frame with no step (feet rise of 0.05 m or less), the eye rises with the feet: eye rise less feet rise is at most 0.0105 m a frame, read to the log's 1 mm. On a step's frame, eye rise is at most the leg's largest riser x (1/60) / 0.08 + 0.0105. Proposed by the game designer at story 087's sign-off. The bob at a landing, the step-off drop and stopping against the shut gate stay with the owed bob-formula follow-up.

## Builder notes (2026-12-14)

- **Game code**: one public read, `Movement.blocked_pieces_last_step() -> int` (lead ruling 3), returning the walker's `pieces_undone_last_step`, doc comment with an example; unit test `tests/unit/movement/movement_blocked_pieces_test.gd` (5 tests: 0 before any walk, 0 on open floor, 0 sliding a wall at 45 deg, 1 pressed into an inside corner as the walker counts it, a held step keeps the last walk's count). No other read was needed: landings are counted from `where()` going out of and back into the air, so no seam-retry or walk-event read was added.
- **Shot**: `tests/integration/app/gate_court_walk_shot.gd` and `.tscn` (no `uid=` in the scene; the `.uid` files from `--import` are kept), modelled on `world_structure_shot.gd`: World structure, Movement and the world query read through `services.get` and held as `Object`. The walk is driven through `Input.parse_input_event` (W, mouse motion), steered closed-loop on `Movement.facing()`.
- **Run**: windowed 1280 by 720 under xvfb, `--fixed-fps 60`, an empty `XDG_DATA_HOME`; llvmpipe, so the frames count for layout and level, not depth fighting. Exit 0, the one expected fault, `live_rid_count=0` at teardown.
- **Results**: roll 0.000000 in all 2371 frames; 0 blocked pieces on every walkable leg (17 on the shut-gate press, a contact); the stair's eye rise at most 0.073 m a frame against the feet's 0.30 m; one landing, lowest eye lift -0.035 m (formula 8 gives about 0.043 m for this 13.4 m/s landing, the bottom falling between frames).
- **Not applicable**: the "riding the gate's part" frame (lead ruling 1: nothing in the game opens the gate). The staging into the court is logged as a STAGED line.
- **For the leads**: the shut-gate frame is filled by the gate's planks (no horizon in it; level read from the plank seams). The turned-on-stair frame at pitch 0 shows the court from the stair, not the treads below. `unproject_position` answers in the world picture's 960 by 540 viewport, so AC-1's "top edge" is y 0 of that picture. `.godot/global_script_class_cache.cfg` was rewritten by the `--import` run (it lists the tree as it now stands).
- **Tests run**: `bash tests/run.sh movement` 256 passed; `render` 323 passed; `app` 243 passed; `tools/ci/spine_check.sh` and `tools/ci/render_check.sh` exit 0.

### Re-run (2026-12-14)

- **Why**: the first run's `wall_hug_45` leg never reached the east wall (the game designer's blocker), and story 018 (Done) fixed the stair bob in `src/gameplay/movement/movement.gd`. The shot script's `_slide()` replaced `_press` for that leg: a frame slides when the feet's x is within 0.15 m of 83.6, x moves under 0.002 m and z at least 0.05 m; W is held until 10 sliding frames in a row (limit 240); the shot is the 5th; SLIDE lines print. The final rule ran as written: no time-out, stopped before the east-wall hole, so the leg was not changed again.
- **Run**: same command, exit 0, the one expected fault, no `ERROR:` line, `live_rid_count=0`; 2401 frames, roll 0.000000 in all, `timeouts=[] black_shots=[]`, 0 blocked on every walkable leg, 17 on the shut-gate press.
- **Wall slide**: `SLIDE summary held_x=83.600 held_frames=10 x_low=83.6894 x_high=83.6927 mean_dz_per_frame=0.0589 blocked_while_sliding=0`; sliding frames 1013 to 1022, frame 05 taken at frame 1017, feet (83.693, 25.885), about 0.31 m from the face's x 84 in plan. The feet stop at z 25.52, before the hole past z 25.4.
- **Stair bob**: the bob (lift less step smoothing's gap, from the FRAME lines) changes by at most 0.0104 m a frame on the stair against 0.0104 to 0.0105 m on flat ground; the first run's log gives 0.0365 m on the stair.
- **Frames**: 01 to 04 byte for byte the first run's; 05 and 06 changed; 07 to 09 come 30 frames later with the same readings. All nine read with the Read tool. `evidence.md`, `run-log.txt` and `stamp.txt` are this run's; the game designer's line is "awaiting"; the art director's SIGNED line notes it was signed on the first run.
- **Probe**: a probe run with a looser rule went through the east wall past z 23.5 (x to 85.5, 0 blocked); its log is kept as `probe-wall-overrun-run-log.txt` and the fault is place-pipeline story 085.
- **Tests run**: `bash tests/run.sh app` 243 passed; `movement` 258 passed; `tools/ci/spine_check.sh` and `tools/ci/render_check.sh` exit 0.
